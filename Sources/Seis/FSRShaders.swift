import Metal
import simd

/// Pure Metal compute kernels for:
/// - AMD FSR 1 (EASU + RCAS) spatial upscaling (BT.709 luma, direct integer texel reads)
/// - Qualcomm SGSR v1 single-pass edge-directed spatial upscaling + adaptive sharpening
/// - NVIDIA NIS (hoisted 4x4 Lanczos2 + output-resolution directional adaptive sharpening)
/// - AMD FSR 3-style temporal super resolution (EASU + 5-tap Catmull-Rom reprojection + reactive mask + RCAS)
/// - Bidirectional optical-flow frame interpolation (disocclusion-aware one-sided fill + scene-cut guard + dilated HUD Lock)
/// - Refined Optical Flow: block-space median + forward-backward consistency + 3x3 photometric refinement +
///   iterative border/hole flow propagation + silhouette-snapped bilateral expansion + pre-FG motion-vector HUD zeroing
/// - 2D reactive/disocclusion/HUD mask + motion-magnitude pseudo-depth generator
/// - Zero-copy GPU YUY2 / NV12 -> BGRA conversion kernels
private let fsrMetalSource = """
#include <metal_stdlib>
using namespace metal;

constexpr sampler linearClamp(filter::linear, address::clamp_to_edge);
constexpr sampler pointClamp(filter::nearest, address::clamp_to_edge);

struct EASUParams {
    float4 con0; // (inW/outW, inH/outH, 0.5*inW/outW - 0.5, 0.5*inH/outH - 0.5)
    float4 con1; // (1/inW, 1/inH, 0, 0)
    uint2 outSize;
    uint2 inSize;
};

struct RCASParams {
    float sharpness; // 0.0 (soft) .. 1.0 (max sharp)
    uint pad;
    uint2 outSize;
};

struct SGSRParams {
    float2 inSize;
    float2 outSize;
    float2 invInSize;
    float sharpness;
    float pad;
};

struct TemporalParams {
    float blendFactor;     // base history weight, e.g. 0.82
    float motionScaleX;    // motion texture units -> input pixels
    float motionScaleY;
    uint reset;
    uint hasReactive;
    uint zeroMotion;
    uint2 outSize;
    uint2 inSize;
};

struct FlowInterpParams {
    float t;               // interpolation phase in (0, 1)
    float gain;            // flow scale (1.0 for pixel flow)
    float consistency;     // round-trip tolerance in pixels
    uint hasFlow;
    uint hudLock;          // 1 = protect static high-contrast HUD edges & bar interiors
    uint isSceneCut;       // 1 = scene cut detected, output clean nearest frame
};

struct DepthParams {
    float value;
};

struct RefineMotionParams {
    float2 coverage;
    float2 vectorScale;
    uint2 blockSize;
    uint2 frameSize;
    uint hasOpposite;
    uint hasFrames;
};

struct FillMotionParams {
    float2 coverage;
    uint2 blockSize;
    uint hasGuide;
    uint stride;
};

struct ExpandMotionParams {
    float2 coverage;
    float2 vectorScale;
    uint2 outSize;
    uint2 blockSize;
    uint hasGuide;
    uint hasDstFrame;
    uint hudLock;
    uint alreadyScaled;
};

struct ReactiveParams {
    uint2 size;
    uint hasPseudoDepth;
    uint pad;
};

struct NISParams {
    float sharpness;
    float pad;
    uint2 inSize;
    uint2 outSize;
};

struct FXAAParams {
    uint2 size;
};

struct YUVConvertParams {
    float4 r;
    float4 g;
    float4 b;
    float4 o;
    uint2 outSize;
    uint isYUYV;
    uint packed422Sampler;
};

// MARK: - Helpers

// BT.709 luma (matches Renderer.swift itur_709 colorspace).
static inline float luma(float3 c) {
    return dot(c, float3(0.2126f, 0.7152f, 0.0722f));
}

static inline float3 rgbToYCoCg(float3 c) {
    float co = c.r - c.b;
    float t  = c.b + co * 0.5f;
    float cg = c.g - t;
    float y  = t + cg * 0.5f;
    return float3(y, co, cg);
}

static inline float3 yCoCgToRGB(float3 ycc) {
    float t = ycc.x - ycc.z * 0.5f;
    float g = ycc.z + t;
    float b = t - ycc.y * 0.5f;
    float r = b + ycc.y;
    return saturate(float3(r, g, b));
}

// Fast Lanczos2-like directional tap weight (AMD FSR 1 EASU approximation).
static inline float easuWeight(float d2, float lob, float clp) {
    float w = min(d2, clp);
    float wB = 0.4f * w - 1.0f;
    float wA = lob * w - 1.0f;
    wB *= wB;
    wA *= wA;
    wB = (25.0f / 16.0f) * wB - (25.0f / 16.0f - 1.0f);
    return wB * wA;
}

// 5-tap Catmull-Rom bicubic history lookup (eliminates bilinear blur in temporal reprojection).
static inline float3 sampleCatmullRom5(texture2d<float, access::sample> tex, float2 uv, float2 texSize) {
    float2 pos = uv * texSize;
    float2 tc1 = floor(pos - 0.5f) + 0.5f;
    float2 f = pos - tc1;
    float2 f2 = f * f;
    float2 f3 = f2 * f;

    float2 w0 = f2 - 0.5f * (f3 + f);
    float2 w1 = 1.5f * f3 - 2.5f * f2 + 1.0f;
    float2 w3 = 0.5f * (f3 - f2);
    float2 w2 = 1.0f - w0 - w1 - w3;

    float2 w12 = w1 + w2;
    float2 invSize = 1.0f / texSize;
    float2 tc0 = clamp((tc1 - 1.0f) * invSize, float2(0.0f), float2(1.0f));
    float2 tc3 = clamp((tc1 + 2.0f) * invSize, float2(0.0f), float2(1.0f));
    float2 tc12 = clamp((tc1 + w2 / max(w12, float2(1e-5f))) * invSize, float2(0.0f), float2(1.0f));

    float3 result =
        tex.sample(linearClamp, float2(tc12.x, tc0.y)).rgb  * (w12.x * w0.y) +
        tex.sample(linearClamp, float2(tc0.x,  tc12.y)).rgb * (w0.x  * w12.y) +
        tex.sample(linearClamp, float2(tc12.x, tc12.y)).rgb * (w12.x * w12.y) +
        tex.sample(linearClamp, float2(tc3.x,  tc12.y)).rgb * (w3.x  * w12.y) +
        tex.sample(linearClamp, float2(tc12.x, tc3.y)).rgb  * (w12.x * w3.y);
    float wSum = w12.x * w0.y + w0.x * w12.y + w12.x * w12.y + w3.x * w12.y + w12.x * w3.y;
    return saturate(result / max(wSum, 1e-5f));
}

// MARK: - FSR 1 EASU (12-tap Edge-Adaptive Spatial Upsampling, direct integer reads)

kernel void fsr1EASU(
    texture2d<float, access::read>  src [[texture(0)]],
    texture2d<float, access::write> dst [[texture(1)]],
    constant EASUParams& p              [[buffer(0)]],
    uint2 gid                           [[thread_position_in_grid]])
{
    if (gid.x >= p.outSize.x || gid.y >= p.outSize.y) return;

    float2 pp = float2(gid) * p.con0.xy + p.con0.zw;
    float2 fp = floor(pp);
    float2 f  = pp - fp;
    int2 base = int2(fp);
    int2 maxIn = int2(p.inSize) - int2(1);

    auto tap = [&](int dx, int dy) -> float3 {
        return src.read(uint2(clamp(base + int2(dx, dy), int2(0), maxIn))).rgb;
    };

    float3 b = tap( 0, -1), c = tap( 1, -1);
    float3 e = tap(-1,  0), f0 = tap( 0,  0), g = tap( 1,  0), h = tap( 2,  0);
    float3 i = tap(-1,  1), j = tap( 0,  1), k = tap( 1,  1), l = tap( 2,  1);
    float3 n = tap( 0,  2), o = tap( 1,  2);

    float lb = luma(b), lc = luma(c);
    float le = luma(e), lf = luma(f0), lg = luma(g), lh = luma(h);
    float li = luma(i), lj = luma(j),  lk = luma(k), ll = luma(l);
    float ln = luma(n), lo = luma(o);

    // Accumulate gradient direction & edge length across the 4 inner quads.
    float2 dir = float2(0.0f);
    float len = 0.0f;

    auto accum = [&](float s, float lA, float lB, float lC, float lD, float lE) {
        float dc = lD - lC;
        float cb = lC - lB;
        float lenX = max(abs(dc), abs(cb));
        lenX = lenX > 1e-5f ? (1.0f / lenX) : 0.0f;
        float dirX = lD - lB;
        dir.x += dirX * s;
        lenX = saturate(abs(dirX) * lenX);
        lenX *= lenX;
        len += lenX * s;

        float ec = lE - lC;
        float ca = lC - lA;
        float lenY = max(abs(ec), abs(ca));
        lenY = lenY > 1e-5f ? (1.0f / lenY) : 0.0f;
        float dirY = lE - lA;
        dir.y += dirY * s;
        lenY = saturate(abs(dirY) * lenY);
        lenY *= lenY;
        len += lenY * s;
    };

    accum((1.0f - f.x) * (1.0f - f.y), lb, le, lf, lg, lj);
    accum(        f.x  * (1.0f - f.y), lc, lf, lg, lh, lk);
    accum((1.0f - f.x) *         f.y , lf, li, lj, lk, ln);
    accum(        f.x  *         f.y , lg, lj, lk, ll, lo);

    float dirLen2 = dot(dir, dir);
    bool zro = dirLen2 < (1.0f / 32768.0f);
    dir = zro ? float2(1.0f, 0.0f) : dir * rsqrt(dirLen2);

    len = len * 0.5f;
    len *= len;

    float stretch = (dir.x * dir.x + dir.y * dir.y) / max(abs(dir.x), abs(dir.y));
    float2 len2 = float2(1.0f + (stretch - 1.0f) * len, 1.0f - 0.5f * len);
    float lob = 0.5f + ((1.0f / 4.0f - 0.04f) - 0.5f) * len;
    float clp = 1.0f / lob;

    float3 min4 = min(min(f0, g), min(j, k));
    float3 max4 = max(max(f0, g), max(j, k));

    float3 aC = float3(0.0f);
    float aW = 0.0f;

    auto filterTap = [&](float2 off, float3 col) {
        float2 v = off - f;
        float2 rot = float2(v.x * dir.x + v.y * dir.y, v.x * (-dir.y) + v.y * dir.x);
        rot *= len2;
        float d2 = dot(rot, rot);
        float w = easuWeight(d2, lob, clp);
        aC += col * w;
        aW += w;
    };

    filterTap(float2( 0, -1), b);  filterTap(float2( 1, -1), c);
    filterTap(float2(-1,  0), e);  filterTap(float2( 0,  0), f0);
    filterTap(float2( 1,  0), g);  filterTap(float2( 2,  0), h);
    filterTap(float2(-1,  1), i);  filterTap(float2( 0,  1), j);
    filterTap(float2( 1,  1), k);  filterTap(float2( 2,  1), l);
    filterTap(float2( 0,  2), n);  filterTap(float2( 1,  2), o);

    float3 res = clamp(aC / max(aW, 1e-5f), min4, max4);
    dst.write(float4(saturate(res), 1.0f), gid);
}

// MARK: - Qualcomm SGSR v1 (Single-Pass Edge-Directed Spatial Upscaler + Sharpening)

static inline float sgsrFastLanczos(float base) {
    float y = base - 1.0f;
    float y2 = y * y;
    float yTemp = 0.75f * y + y2;
    return yTemp * y2;
}

static inline float sgsrEdgeDirection(float4 left, float4 right) {
    float w = 0.0f;
    float h = 0.0f;
    float dl0 = abs(left.x - left.y);
    float dl1 = abs(left.z - left.w);
    float dr0 = abs(right.x - right.y);
    float dr1 = abs(right.z - right.w);
    h = dl0 + dl1 + dr0 + dr1;
    w = abs(left.x - left.w) + abs(left.y - left.z) + abs(right.x - right.w) + abs(right.y - right.z);
    return clamp((h - w) / max(h + w, 1e-4f), -1.0f, 1.0f);
}

kernel void sgsrScale(
    texture2d<float, access::read>  src [[texture(0)]],
    texture2d<float, access::write> dst [[texture(1)]],
    constant SGSRParams& p              [[buffer(0)]],
    uint2 gid                           [[thread_position_in_grid]])
{
    if (gid.x >= uint(p.outSize.x) || gid.y >= uint(p.outSize.y)) return;

    float2 pos = (float2(gid) + 0.5f) * (p.inSize / p.outSize) - 0.5f;
    float2 fp = floor(pos);
    float2 f = pos - fp;
    int2 base = int2(fp);
    int2 maxIn = int2(p.inSize) - int2(1);

    auto rd = [&](int dx, int dy) -> float3 {
        return src.read(uint2(clamp(base + int2(dx, dy), int2(0), maxIn))).rgb;
    };

    // 12-tap SGSR v1 footprint:
    //      b  c
    //   e  f0 g  h
    //   i  j  k  l
    //      n  o
    float3 b = rd( 0, -1), c = rd( 1, -1);
    float3 e = rd(-1,  0), f0 = rd( 0,  0), g = rd( 1,  0), h = rd( 2,  0);
    float3 i = rd(-1,  1), j = rd( 0,  1), k = rd( 1,  1), l = rd( 2,  1);
    float3 n = rd( 0,  2), o = rd( 1,  2);

    float lb = luma(b), lc = luma(c);
    float le = luma(e), lf = luma(f0), lg = luma(g), lh = luma(h);
    float li = luma(i), lj = luma(j),  lk = luma(k), ll = luma(l);
    float ln = luma(n), lo = luma(o);

    // Local directional gradient & edge strength (SGSR v1 edge-directed lobe).
    float4 leftQuad  = float4(le, lf, lj, li);
    float4 rightQuad = float4(lg, lh, ll, lk);
    float edgeDir = sgsrEdgeDirection(leftQuad, rightQuad);

    float2 grad = float2(
        ((lg - lf) + (lk - lj)) * 0.5f,
        ((lj - lf) + (lk - lg)) * 0.5f
    );
    float gradMag2 = dot(grad, grad);
    float2 dir = gradMag2 > 1e-5f ? (grad * rsqrt(gradMag2)) : float2(1.0f, 0.0f);
    // Anisotropic stretch along edge tangent (perpendicular to gradient).
    float2 tangent = float2(-dir.y, dir.x);
    float edgeStrength = saturate(sqrt(gradMag2) * 3.5f + abs(edgeDir) * 0.25f);
    float stretchAlong = 1.0f + 0.55f * edgeStrength;
    float compressAcross = 1.0f - 0.35f * edgeStrength;

    // Edge-directed fast Lanczos reconstruction on luminance + crisp chroma.
    float3 min4 = min(min(f0, g), min(j, k));
    float3 max4 = max(max(f0, g), max(j, k));

    // Bilinear base color for rock-solid chroma & fallback.
    float3 bil = mix(mix(f0, g, f.x), mix(j, k, f.x), f.y);
    float lBil = luma(bil);

    float lAccum = 0.0f;
    float wSum = 0.0f;
    float3 cAccum = float3(0.0f);

    auto addTap = [&](float2 off, float3 col, float lum) {
        float2 v = off - f;
        float along = dot(v, tangent) * compressAcross;
        float across = dot(v, dir) * stretchAlong;
        float d2 = along * along + across * across;
        if (d2 < 4.0f) {
            float w = sgsrFastLanczos(d2 * 0.25f);
            lAccum += lum * w;
            cAccum += col * w;
            wSum += w;
        }
    };

    addTap(float2( 0, -1), b,  lb); addTap(float2( 1, -1), c,  lc);
    addTap(float2(-1,  0), e,  le); addTap(float2( 0,  0), f0, lf);
    addTap(float2( 1,  0), g,  lg); addTap(float2( 2,  0), h,  lh);
    addTap(float2(-1,  1), i,  li); addTap(float2( 0,  1), j,  lj);
    addTap(float2( 1,  1), k,  lk); addTap(float2( 2,  1), l,  ll);
    addTap(float2( 0,  2), n,  ln); addTap(float2( 1,  2), o,  lo);

    float invW = 1.0f / max(wSum, 1e-5f);
    float3 recon = clamp(cAccum * invW, min4, max4);

    // Optional single-pass contrast-adaptive sharpening (edge-guided, zero-ringing).
    float lRecon = clamp(lAccum * invW, min(min(lf, lg), min(lj, lk)), max(max(lf, lg), max(lj, lk)));
    float localRange = max(max(lf, lg), max(lj, lk)) - min(min(lf, lg), min(lj, lk));
    float sharpBoost = saturate(p.sharpness) * 0.45f * smoothstep(0.02f, 0.16f, localRange);
    float lDelta = clamp((lRecon - lBil) * sharpBoost, -0.09f, 0.09f);
    float3 outRGB = saturate(recon + float3(lDelta));

    dst.write(float4(outRGB, 1.0f), gid);
}

// MARK: - FSR 1 RCAS (Robust Contrast-Adaptive Sharpening)

kernel void fsr1RCAS(
    texture2d<float, access::read>  src [[texture(0)]],
    texture2d<float, access::write> dst [[texture(1)]],
    constant RCASParams& p              [[buffer(0)]],
    uint2 gid                           [[thread_position_in_grid]])
{
    if (gid.x >= p.outSize.x || gid.y >= p.outSize.y) return;

    int2 pos = int2(gid);
    int2 maxP = int2(p.outSize) - int2(1);
    auto rd = [&](int dx, int dy) -> float3 {
        return src.read(uint2(clamp(pos + int2(dx, dy), int2(0), maxP))).rgb;
    };

    float3 b = rd( 0, -1);
    float3 d = rd(-1,  0);
    float3 e = rd( 0,  0);
    float3 f = rd( 1,  0);
    float3 h = rd( 0,  1);

    float bL = luma(b), dL = luma(d), eL = luma(e), fL = luma(f), hL = luma(h);

    // Noise detection to avoid amplifying capture compression grain.
    float nz = 0.25f * (bL + dL + fL + hL) - eL;
    float range = max(max(max(bL, dL), max(fL, hL)), eL) - min(min(min(bL, dL), min(fL, hL)), eL);
    nz = saturate(abs(nz) / max(range, 1e-4f));
    nz = -0.5f * nz + 1.0f;

    float3 mn4 = min(min(b, d), min(f, h));
    float3 mx4 = max(max(b, d), max(f, h));

    float3 hitMin = min(mn4, e) / max(4.0f * mx4, float3(1e-4f));
    float3 hitMax = (1.0f - max(mx4, e)) / max(4.0f * mn4 - 4.0f, float3(-1e-4f));
    float3 lobeRGB = max(-hitMin, hitMax);
    float lobe = max(-0.1875f, min(max(lobeRGB.r, max(lobeRGB.g, lobeRGB.b)), 0.0f));

    // Scale sharpening by user sharpness [0..1] and noise suppression.
    float w = lobe * saturate(p.sharpness) * nz;
    float rcpW = 1.0f / (4.0f * w + 1.0f);
    float3 col = saturate((w * (b + d + f + h) + e) * rcpW);
    dst.write(float4(col, 1.0f), gid);
}

// MARK: - FSR 3 Temporal Accumulation (5-tap Catmull-Rom + Reactive Mask + YCoCg Clamping)

kernel void fsr3TemporalAccumulate(
    texture2d<float, access::sample> upscaledCurrent [[texture(0)]],
    texture2d<float, access::sample> prevHistory     [[texture(1)]],
    texture2d<float, access::sample> motion          [[texture(2)]],
    texture2d<float, access::write>  outHistory      [[texture(3)]],
    texture2d<float, access::sample> reactiveMask    [[texture(4)]],
    constant TemporalParams& p                       [[buffer(0)]],
    uint2 gid                                        [[thread_position_in_grid]])
{
    if (gid.x >= p.outSize.x || gid.y >= p.outSize.y) return;

    float2 outSz = float2(p.outSize);
    float2 invOut = 1.0f / outSz;
    float2 uv = (float2(gid) + 0.5f) * invOut;
    float3 cur = upscaledCurrent.sample(pointClamp, uv).rgb;

    if (p.reset != 0u) {
        outHistory.write(float4(cur, 1.0f), gid);
        return;
    }

    // Motion texture stores (prev - cur) in input-pixel units (after motionScale).
    float2 mv = motion.sample(linearClamp, uv).rg * float2(p.motionScaleX, p.motionScaleY);
    float2 prevUV = uv + mv / float2(p.inSize);

    if (any(prevUV < float2(0.0f)) || any(prevUV > float2(1.0f))) {
        outHistory.write(float4(cur, 1.0f), gid);
        return;
    }

    // 3x3 YCoCg neighborhood variance box for tight disocclusion/ghosting rejection.
    float3 m1 = float3(0.0f);
    float3 m2 = float3(0.0f);
    for (int dy = -1; dy <= 1; ++dy) {
        for (int dx = -1; dx <= 1; ++dx) {
            float3 s = rgbToYCoCg(upscaledCurrent.sample(pointClamp, uv + float2(dx, dy) * invOut).rgb);
            m1 += s;
            m2 += s * s;
        }
    }
    float3 mean = m1 / 9.0f;
    float3 sigma = sqrt(max(m2 / 9.0f - mean * mean, float3(0.0f)));
    float gamma = (p.zeroMotion != 0u) ? 0.90f : 1.15f;
    float3 boxMin = mean - gamma * sigma;
    float3 boxMax = mean + gamma * sigma;

    // 5-tap Catmull-Rom bicubic history lookup prevents progressive temporal blur.
    float3 histRGB = sampleCatmullRom5(prevHistory, prevUV, outSz);
    float3 hist = rgbToYCoCg(histRGB);
    float3 clampedHist = clamp(hist, boxMin, boxMax);

    float speed = length(mv);
    float motionAtten = 1.0f / (1.0f + speed * 0.08f);
    float baseBlend = p.blendFactor;

    // Under zero-motion mode (or tiny MV with real pixel change), suppress stale-history ghosting.
    float lumaDiff = abs(luma(cur) - luma(histRGB));
    if (p.zeroMotion != 0u) {
        baseBlend = min(baseBlend, 0.50f);
        motionAtten *= 1.0f / (1.0f + lumaDiff * 24.0f);
    } else if (speed < 0.05f && lumaDiff > 0.03f) {
        motionAtten *= 1.0f / (1.0f + (lumaDiff - 0.03f) * 16.0f);
    }

    float reactive = (p.hasReactive != 0u) ? saturate(reactiveMask.sample(linearClamp, uv).r) : 0.0f;
    float alpha = saturate(baseBlend * motionAtten * (1.0f - reactive));

    float3 blended = yCoCgToRGB(mix(rgbToYCoCg(cur), clampedHist, alpha));
    outHistory.write(float4(blended, 1.0f), gid);
}

// MARK: - Dilated Static-HUD Neighborhood Helper

// Evaluates 3x3 static consistency + radius-2 edge presence so both 1px HUD borders AND
// solid HUD bar interiors stay crisp while moving world edges remain free.
static inline float computeDilatedHUDLock(
    texture2d<float, access::sample> prevFrame,
    texture2d<float, access::sample> nextFrame,
    float2 uv,
    float2 inv,
    float3 cPrev0,
    float3 cNext0)
{
    float diff0 = length(cPrev0 - cNext0);
    float staticCenter = 1.0f - smoothstep(0.012f, 0.032f, diff0);
    if (staticCenter <= 0.01f) return 0.0f;

    float lC = luma(cNext0);
    float maxEdge = 0.0f;
    float staticCount = 1.0f;

    // 8 surrounding neighbors at radius 1 for static consistency & immediate edges.
    for (int dy = -1; dy <= 1; ++dy) {
        for (int dx = -1; dx <= 1; ++dx) {
            if (dx == 0 && dy == 0) continue;
            float2 nuv = clamp(uv + float2(float(dx), float(dy)) * inv, float2(0.0f), float2(1.0f));
            float3 pN = prevFrame.sample(linearClamp, nuv).rgb;
            float3 nN = nextFrame.sample(linearClamp, nuv).rgb;
            float dN = length(pN - nN);
            staticCount += 1.0f - smoothstep(0.015f, 0.040f, dN);
            maxEdge = max(maxEdge, abs(lC - luma(nN)));
        }
    }

    // Dilated radius-2 cardinal check locks thin HUD bar interiors right inside sharp borders.
    float lL2 = luma(nextFrame.sample(linearClamp, clamp(uv + float2(-2.0f * inv.x, 0.0f), float2(0.0f), float2(1.0f))).rgb);
    float lR2 = luma(nextFrame.sample(linearClamp, clamp(uv + float2( 2.0f * inv.x, 0.0f), float2(0.0f), float2(1.0f))).rgb);
    float lU2 = luma(nextFrame.sample(linearClamp, clamp(uv + float2(0.0f, -2.0f * inv.y), float2(0.0f), float2(1.0f))).rgb);
    float lD2 = luma(nextFrame.sample(linearClamp, clamp(uv + float2(0.0f,  2.0f * inv.y), float2(0.0f), float2(1.0f))).rgb);
    float dilatedEdge = max(max(abs(lC - lL2), abs(lC - lR2)), max(abs(lC - lU2), abs(lC - lD2)));
    float edge = max(maxEdge, dilatedEdge * 0.85f);

    // Require local neighborhood consistency (>= ~5.5 / 9 static) to avoid false locks on moving silhouettes.
    float neighStatic = smoothstep(4.5f, 7.0f, staticCount);
    float edgeMask = smoothstep(0.035f, 0.13f, edge);
    // Fully uniform static HUD fill (e.g. solid health bar interior where all 9/9 pixels are identical) gets gentle lock.
    float solidInterior = smoothstep(8.2f, 8.9f, staticCount) * 0.65f;
    return staticCenter * max(neighStatic * edgeMask, solidInterior);
}

// MARK: - Bidirectional Optical-Flow Frame Interpolation (Disocclusion-Aware + Scene-Cut Guard)

kernel void flowInterpolate(
    texture2d<float, access::sample> prevFrame    [[texture(0)]],
    texture2d<float, access::sample> nextFrame    [[texture(1)]],
    texture2d<float, access::sample> forwardFlow  [[texture(2)]],
    texture2d<float, access::sample> backwardFlow [[texture(3)]],
    texture2d<float, access::write>  output       [[texture(4)]],
    constant FlowInterpParams& p                  [[buffer(0)]],
    uint2 gid                                     [[thread_position_in_grid]])
{
    uint w = output.get_width(), h = output.get_height();
    if (gid.x >= w || gid.y >= h) return;

    float2 inv = 1.0f / float2(w, h);
    float2 uv = (float2(gid) + 0.5f) * inv;
    float t = p.t;
    float4 cPrev0 = prevFrame.sample(linearClamp, uv);
    float4 cNext0 = nextFrame.sample(linearClamp, uv);

    // Scene-cut guard: never smear across hard cuts; snap cleanly to the nearest real frame.
    if (p.isSceneCut != 0u) {
        output.write(t < 0.5f ? cPrev0 : cNext0, gid);
        return;
    }

    float4 blended = mix(cPrev0, cNext0, t);
    if (p.hasFlow == 0u) {
        output.write(blended, gid);
        return;
    }

    float2 flowSize = float2(forwardFlow.get_width(), forwardFlow.get_height());
    // forwardFlow = cur - prev; backwardFlow = prev - cur (in pixels).
    float2 f = forwardFlow.sample(linearClamp, uv).rg * p.gain;
    float2 b = backwardFlow.sample(linearClamp, uv).rg * p.gain;

    // Clamp extreme vectors to avoid wild smearing on scene cuts or HUD transitions.
    float maxJump = min(flowSize.x, flowSize.y) * 0.12f;
    if (length(f) > maxJump || length(b) > maxJump || !all(isfinite(f)) || !all(isfinite(b))) {
        output.write(blended, gid);
        return;
    }

    float2 uvA = clamp(uv - f * t / flowSize, 0.0f, 1.0f);
    float2 uvB = clamp(uv - b * (1.0f - t) / flowSize, 0.0f, 1.0f);

    // Forward-backward round-trip consistency check.
    float2 fA = forwardFlow.sample(linearClamp, uvA).rg * p.gain;
    float2 bA = backwardFlow.sample(linearClamp, clamp(uvA + fA / flowSize, 0.0f, 1.0f)).rg * p.gain;
    float2 bB = backwardFlow.sample(linearClamp, uvB).rg * p.gain;
    float2 fB = forwardFlow.sample(linearClamp, clamp(uvB + bB / flowSize, 0.0f, 1.0f)).rg * p.gain;

    float tolA = p.consistency + 0.08f * length(fA);
    float tolB = p.consistency + 0.08f * length(bB);
    float confA = 1.0f - smoothstep(tolA, tolA * 3.0f, length(fA + bA));
    float confB = 1.0f - smoothstep(tolB, tolB * 3.0f, length(bB + fB));

    float4 cA = prevFrame.sample(linearClamp, uvA);
    float4 cB = nextFrame.sample(linearClamp, uvB);

    // Disocclusion-aware photometric guard:
    // Only penalize color mismatch when BOTH sides claim visibility (`bothVis`).
    // When one side is occluded (`confA` high & `confB` low, or vice versa), trust the valid unoccluded side
    // instead of collapsing to a ghosty 50/50 crossfade.
    float bothVis = min(confA, confB);
    float colorDiff = length(cA.rgb - cB.rgb);
    float photoConf = mix(1.0f, 1.0f - smoothstep(0.12f, 0.35f, colorDiff), bothVis);

    float wA = (1.0f - t) * confA;
    float wB = t * confB;
    float wSum = wA + wB;
    float4 warped = wSum > 1e-4f ? (cA * wA + cB * wB) / wSum : mix(cA, cB, t);
    float reliability = max(confA, confB) * photoConf;
    float4 result = mix(blended, warped, reliability);

    if (p.hudLock != 0u) {
        float lockW = computeDilatedHUDLock(prevFrame, nextFrame, uv, inv, cPrev0.rgb, cNext0.rgb);
        if (lockW > 0.01f) {
            result = mix(result, cNext0, lockW);
        }
    }

    output.write(result, gid);
}

// Standalone Auto HUD Lock post-pass for RIFE / MetalFX generated frames (dilated 3x3 static consistency).
kernel void hudLockRestore(
    texture2d<float, access::sample>     prevFrame [[texture(0)]],
    texture2d<float, access::sample>     nextFrame [[texture(1)]],
    texture2d<float, access::read_write> generated [[texture(2)]],
    uint2 gid                                      [[thread_position_in_grid]])
{
    uint w = generated.get_width(), h = generated.get_height();
    if (gid.x >= w || gid.y >= h) return;

    float2 inv = 1.0f / float2(w, h);
    float2 uv = (float2(gid) + 0.5f) * inv;
    float4 cPrev = prevFrame.sample(linearClamp, uv);
    float4 cNext = nextFrame.sample(linearClamp, uv);

    float lockW = computeDilatedHUDLock(prevFrame, nextFrame, uv, inv, cPrev.rgb, cNext.rgb);
    if (lockW <= 0.01f) return;

    float4 gen = generated.read(gid);
    generated.write(mix(gen, cNext, lockW), gid);
}

// MARK: - Utility: Constant Depth, Zero Motion, Block-Space Median + Edge-Aware Bilateral Expansion

kernel void fillDepth(
    texture2d<float, access::write> depth [[texture(0)]],
    constant DepthParams& p               [[buffer(0)]],
    uint2 gid                             [[thread_position_in_grid]])
{
    if (gid.x < depth.get_width() && gid.y < depth.get_height()) {
        depth.write(float4(p.value, 0.0f, 0.0f, 1.0f), gid);
    }
}

kernel void zeroMotion(
    texture2d<float, access::write> motion [[texture(0)]],
    uint2 gid                              [[thread_position_in_grid]])
{
    if (gid.x < motion.get_width() && gid.y < motion.get_height()) {
        motion.write(float4(0.0f), gid);
    }
}

static inline float median9(thread float v[9]) {
    for (int i = 1; i < 9; ++i) {
        float key = v[i];
        int j = i - 1;
        while (j >= 0 && v[j] > key) { v[j + 1] = v[j]; --j; }
        v[j + 1] = key;
    }
    return v[4];
}

// MARK: - Refined Optical Flow (Block-Space FB Consistency + Photometric Candidate Selection + Border/Hole Fill + Motion HUD Zeroing)

static inline float3 sampleFrameSafe(texture2d<float, access::sample> tex, float2 uv) {
    return tex.sample(linearClamp, clamp(uv, float2(0.0f), float2(1.0f))).rgb;
}

static inline float blockPhotoError(
    texture2d<float, access::sample> srcFrame,
    texture2d<float, access::sample> dstFrame,
    float2 srcUV,
    float2 dstUV,
    float2 invFrame)
{
    // 3-tap cross (center + horizontal/vertical offset) avoids single-pixel aliasing while staying fast.
    float2 offX = float2(2.0f * invFrame.x, 0.0f);
    float2 offY = float2(0.0f, 2.0f * invFrame.y);
    float e0 = length(sampleFrameSafe(srcFrame, srcUV)        - sampleFrameSafe(dstFrame, dstUV));
    float e1 = length(sampleFrameSafe(srcFrame, srcUV + offX) - sampleFrameSafe(dstFrame, dstUV + offX));
    float e2 = length(sampleFrameSafe(srcFrame, srcUV + offY) - sampleFrameSafe(dstFrame, dstUV + offY));
    return (e0 + e1 + e2) * (1.0f / 3.0f);
}

// Pass 1 (block resolution, e.g. 120x68):
// 3x3 median outlier clamp, screen-border OOB detection, forward-backward consistency check,
// and 3x3 photometric candidate selection. Outputs scaled pixel flow + validity confidence mask.
kernel void refineMotionBlocks(
    texture2d<float, access::sample> primaryBlocks  [[texture(0)]],
    texture2d<float, access::sample> oppositeBlocks [[texture(1)]],
    texture2d<float, access::sample> srcFrame       [[texture(2)]],
    texture2d<float, access::sample> dstFrame       [[texture(3)]],
    texture2d<float, access::write>  outFlow        [[texture(4)]],
    texture2d<float, access::write>  outConf        [[texture(5)]],
    constant RefineMotionParams& p                  [[buffer(0)]],
    uint2 gid                                       [[thread_position_in_grid]])
{
    if (gid.x >= p.blockSize.x || gid.y >= p.blockSize.y) return;

    float2 bSize = float2(max(p.blockSize, uint2(1)));
    float2 invB = 1.0f / bSize;
    float2 bUV = (float2(gid) + 0.5f) * invB;

    // Blocks in the padded right/bottom strip outside active coverage are marked invalid so Pass 2 fills them from edge blocks.
    if (bUV.x > p.coverage.x || bUV.y > p.coverage.y) {
        outFlow.write(float4(0.0f), gid);
        outConf.write(float4(0.0f), gid);
        return;
    }

    int2 pos = int2(gid);
    int2 maxB = int2(p.blockSize) - int2(1);
    float2 invFrame = 1.0f / float2(max(p.frameSize, uint2(1)));
    float2 srcUV = clamp(bUV / max(p.coverage, float2(1e-4f)), float2(0.0f), float2(1.0f));

    auto readPrimary = [&](int dx, int dy) -> float2 {
        uint2 c = uint2(clamp(pos + int2(dx, dy), int2(0), maxB));
        float2 uv = (float2(c) + 0.5f) * invB;
        float2 mv = primaryBlocks.sample(pointClamp, uv).rg * p.vectorScale;
        return all(isfinite(mv)) ? mv : float2(0.0f);
    };

    float xs[9], ys[9];
    float2 center = float2(0.0f);
    float2 nL = float2(0.0f), nR = float2(0.0f), nU = float2(0.0f), nD = float2(0.0f);
    int idx = 0;
    for (int dy = -1; dy <= 1; ++dy) {
        for (int dx = -1; dx <= 1; ++dx) {
            float2 s = readPrimary(dx, dy);
            if (dx == 0 && dy == 0) center = s;
            if (dx == -1 && dy == 0) nL = s;
            if (dx ==  1 && dy == 0) nR = s;
            if (dx ==  0 && dy == -1) nU = s;
            if (dx ==  0 && dy ==  1) nD = s;
            xs[idx] = s.x;
            ys[idx] = s.y;
            ++idx;
        }
    }

    float2 med = float2(median9(xs), median9(ys));
    float limit = max(16.0f, 1.8f * length(med));
    float2 mv = (length(center - med) > limit) ? med : center;
    if (length(mv) < 0.25f) mv = float2(0.0f);

    if (p.hasFrames == 0u && p.hasOpposite == 0u) {
        outFlow.write(float4(mv, 0.0f, 0.0f), gid);
        outConf.write(float4(1.0f, 0.0f, 0.0f, 1.0f), gid);
        return;
    }

    // Evaluate candidate vector for OOB, forward-backward consistency, and photometric error.
    float2 candidates[7] = { mv, med, nL, nR, nU, nD, float2(0.0f) };
    int numCandidates = (p.hasFrames != 0u) ? 7 : 2;

    float bestScore = 1e9f;
    float2 bestMV = mv;
    bool bestValid = false;

    for (int i = 0; i < numCandidates; ++i) {
        float2 c = candidates[i];
        if (length(c) < 0.25f) c = float2(0.0f);
        float2 dstUV = srcUV + c * invFrame;
        bool oob = any(dstUV < invFrame * 0.5f) || any(dstUV > float2(1.0f) - invFrame * 0.5f);
        if (oob) continue;

        float fbErr = 0.0f;
        bool fbOK = true;
        if (p.hasOpposite != 0u) {
            float2 oppUV = clamp(dstUV * p.coverage, float2(0.0f), p.coverage);
            float2 opp = oppositeBlocks.sample(linearClamp, oppUV).rg * p.vectorScale;
            if (!all(isfinite(opp))) opp = float2(0.0f);
            fbErr = length(c + opp);
            float fbTol = max(2.25f, 0.14f * length(c));
            fbOK = (fbErr <= fbTol);
        }

        float photoErr = 0.0f;
        bool photoOK = true;
        if (p.hasFrames != 0u) {
            photoErr = blockPhotoError(srcFrame, dstFrame, srcUV, dstUV, invFrame);
            photoOK = (photoErr <= 0.11f);
        }

        // Prefer center/median slightly to avoid jitter when candidates tie.
        float tieBias = (i == 0) ? 0.0f : (i == 1 ? 0.004f : 0.010f);
        float score = photoErr + fbErr * 0.025f + tieBias;
        bool valid = fbOK && photoOK;

        if ((valid && !bestValid) || (valid == bestValid && score < bestScore)) {
            bestScore = score;
            bestMV = c;
            bestValid = valid;
        }
    }

    // If the best valid vector is zero at a screen border while neighbors show strong pan moving off-screen,
    // mark invalid so Pass 2 extrapolates the true pan velocity cleanly across the border band.
    if (bestValid && length(bestMV) < 0.5f && length(med) > 2.5f) {
        float2 medDst = srcUV + med * invFrame;
        if (any(medDst < float2(0.0f)) || any(medDst > float2(1.0f))) {
            bestValid = false;
        }
    }

    outFlow.write(float4(bestMV, 0.0f, 0.0f), gid);
    outConf.write(float4(bestValid ? 1.0f : 0.0f, 0.0f, 0.0f, 1.0f), gid);
}

// Pass 2 (block resolution, 2 ping-pong iterations):
// Propagates trusted motion vectors into occluded holes and screen borders using appearance-guided 5x5 search.
// Trusted blocks pass through untouched (zero blurring of valid motion).
kernel void fillMotionBlocks(
    texture2d<float, access::read>   inFlow   [[texture(0)]],
    texture2d<float, access::read>   inConf   [[texture(1)]],
    texture2d<float, access::sample> srcFrame [[texture(2)]],
    texture2d<float, access::write>  outFlow  [[texture(3)]],
    texture2d<float, access::write>  outConf  [[texture(4)]],
    constant FillMotionParams& p              [[buffer(0)]],
    uint2 gid                                 [[thread_position_in_grid]])
{
    if (gid.x >= p.blockSize.x || gid.y >= p.blockSize.y) return;

    float c0 = inConf.read(gid).r;
    float2 mv0 = inFlow.read(gid).rg;
    if (c0 >= 0.5f) {
        outFlow.write(float4(mv0, 0.0f, 0.0f), gid);
        outConf.write(float4(c0, 0.0f, 0.0f, 1.0f), gid);
        return;
    }

    int2 pos = int2(gid);
    int2 maxB = int2(p.blockSize) - int2(1);
    float2 invB = 1.0f / float2(max(p.blockSize, uint2(1)));
    float2 invCov = 1.0f / max(p.coverage, float2(1e-4f));
    float2 srcUV = clamp((float2(gid) + 0.5f) * invB * invCov, float2(0.0f), float2(1.0f));
    float lCenter = (p.hasGuide != 0u) ? luma(sampleFrameSafe(srcFrame, srcUV)) : 0.0f;

    int step = max(int(p.stride), 1);
    float2 mvSum = float2(0.0f);
    float wSum = 0.0f;

    for (int dy = -2; dy <= 2; ++dy) {
        for (int dx = -2; dx <= 2; ++dx) {
            if (dx == 0 && dy == 0) continue;
            int2 nPos = pos + int2(dx * step, dy * step);
            if (nPos.x < 0 || nPos.y < 0 || nPos.x > maxB.x || nPos.y > maxB.y) continue;
            uint2 nCoord = uint2(nPos);
            float nConf = inConf.read(nCoord).r;
            if (nConf < 0.5f) continue;

            float2 nMV = inFlow.read(nCoord).rg;
            if (!all(isfinite(nMV))) continue;

            float dist2 = float(dx * dx + dy * dy);
            float w = nConf / (1.0f + dist2);
            if (p.hasGuide != 0u) {
                float2 nUV = clamp((float2(nCoord) + 0.5f) * invB * invCov, float2(0.0f), float2(1.0f));
                float lN = luma(sampleFrameSafe(srcFrame, nUV));
                w *= exp(-abs(lCenter - lN) * 10.0f) + 0.02f;
            }
            mvSum += nMV * w;
            wSum += w;
        }
    }

    if (wSum > 1e-4f) {
        outFlow.write(float4(mvSum / wSum, 0.0f, 0.0f), gid);
        outConf.write(float4(0.85f, 0.0f, 0.0f, 1.0f), gid);
    } else {
        outFlow.write(float4(mv0, 0.0f, 0.0f), gid);
        outConf.write(float4(c0, 0.0f, 0.0f, 1.0f), gid);
    }
}

// Pass 3 (full resolution):
// Silhouette-snapped bilateral + photometric motion expansion with pre-interpolation Motion-Vector HUD Zeroing.
// Zeroing MVs on static HUD elements BEFORE MetalFX / FSR 3 / Temporal SR stops background motion from dragging HUDs.
kernel void expandMotion(
    texture2d<float, access::sample> blocks   [[texture(0)]],
    texture2d<float, access::write>  motion   [[texture(1)]],
    texture2d<float, access::sample> srcFrame [[texture(2)]],
    texture2d<float, access::sample> dstFrame [[texture(3)]],
    constant ExpandMotionParams& p            [[buffer(0)]],
    uint2 gid                                 [[thread_position_in_grid]])
{
    if (gid.x >= p.outSize.x || gid.y >= p.outSize.y) return;

    float2 invOut = 1.0f / float2(max(p.outSize, uint2(1)));
    float2 fullUV = (float2(gid) + 0.5f) * invOut;
    float2 uv = fullUV * p.coverage;
    float2 mvScale = (p.alreadyScaled != 0u) ? float2(1.0f) : p.vectorScale;

    if (p.hasGuide == 0u) {
        float2 mv = blocks.sample(linearClamp, uv).rg * mvScale;
        if (!all(isfinite(mv))) mv = float2(0.0f);
        motion.write(float4(mv, 0.0f, 0.0f), gid);
        return;
    }

    float3 cSrc0 = srcFrame.sample(linearClamp, fullUV).rgb;
    float hudW = 0.0f;
    if (p.hudLock != 0u && p.hasDstFrame != 0u) {
        float3 cDst0 = dstFrame.sample(linearClamp, fullUV).rgb;
        hudW = computeDilatedHUDLock(dstFrame, srcFrame, fullUV, invOut, cDst0, cSrc0);
        if (hudW >= 0.98f) {
            motion.write(float4(0.0f), gid);
            return;
        }
    }

    // Photometrically-refined joint-bilateral 2x2 block upsample: snaps sharp silhouettes to the true vector.
    float2 bSize = float2(max(p.blockSize, uint2(1)));
    float2 invBSize = 1.0f / bSize;
    float2 bCoord = uv * bSize - 0.5f;
    float2 bBase = floor(bCoord);
    float2 bf = saturate(bCoord - bBase);

    float lCenter = luma(cSrc0);
    float2 mvSum = float2(0.0f);
    float wSum = 0.0f;

    for (int dy = 0; dy <= 1; ++dy) {
        float wy = (dy == 0) ? (1.0f - bf.y) : bf.y;
        for (int dx = 0; dx <= 1; ++dx) {
            float wx = (dx == 0) ? (1.0f - bf.x) : bf.x;
            float2 bCenterUV = clamp((bBase + float2(float(dx) + 0.5f, float(dy) + 0.5f)) * invBSize,
                                     float2(0.0f), p.coverage);
            float2 mvTap = blocks.sample(pointClamp, bCenterUV).rg * mvScale;
            if (!all(isfinite(mvTap))) mvTap = float2(0.0f);

            float2 guideUV = clamp(bCenterUV / max(p.coverage, float2(1e-4f)), float2(0.0f), float2(1.0f));
            float lTap = luma(srcFrame.sample(linearClamp, guideUV).rgb);
            float rangeW = exp(-abs(lCenter - lTap) * 14.0f);

            float photoW = 1.0f;
            if (p.hasDstFrame != 0u) {
                float2 warpUV = fullUV + mvTap * invOut;
                if (all(warpUV >= float2(0.0f)) && all(warpUV <= float2(1.0f))) {
                    float3 cDstWarp = dstFrame.sample(linearClamp, warpUV).rgb;
                    photoW = exp(-length(cSrc0 - cDstWarp) * 10.0f) + 0.05f;
                }
            }

            float w = (wx * wy) * rangeW * photoW + 1e-4f;
            mvSum += mvTap * w;
            wSum += w;
        }
    }

    float2 mv = mvSum / max(wSum, 1e-5f);
    if (hudW > 0.01f) {
        mv *= (1.0f - hudW);
    }
    motion.write(float4(mv, 0.0f, 0.0f), gid);
}

// MARK: - 2D Reactive / Disocclusion / HUD Mask + Motion-Magnitude Pseudo-Depth

kernel void buildReactiveMask(
    texture2d<float, access::sample> prevFrame   [[texture(0)]],
    texture2d<float, access::sample> curFrame    [[texture(1)]],
    texture2d<float, access::sample> motion      [[texture(2)]],
    texture2d<float, access::write>  reactiveOut [[texture(3)]],
    texture2d<float, access::write>  pseudoDepth [[texture(4)]],
    constant ReactiveParams& p                   [[buffer(0)]],
    uint2 gid                                    [[thread_position_in_grid]])
{
    if (gid.x >= p.size.x || gid.y >= p.size.y) return;

    float2 sz = float2(p.size);
    float2 inv = 1.0f / sz;
    float2 uv = (float2(gid) + 0.5f) * inv;

    float3 cur = curFrame.sample(linearClamp, uv).rgb;
    float3 prevSame = prevFrame.sample(linearClamp, uv).rgb;
    float2 mv = motion.sample(linearClamp, uv).rg;
    if (!all(isfinite(mv))) mv = float2(0.0f);

    float2 prevUV = uv + mv * inv;
    float oob = (any(prevUV < float2(0.0f)) || any(prevUV > float2(1.0f))) ? 1.0f : 0.0f;

    float3 prevWarped = prevFrame.sample(linearClamp, clamp(prevUV, float2(0.0f), float2(1.0f))).rgb;
    float photoErr = length(cur - prevWarped);
    float photoReactive = smoothstep(0.06f, 0.22f, photoErr);

    // Motion discontinuity flags moving silhouettes / disocclusions.
    float2 mvL = motion.sample(linearClamp, clamp(uv + float2(-2.0f * inv.x, 0.0f), float2(0.0f), float2(1.0f))).rg;
    float2 mvR = motion.sample(linearClamp, clamp(uv + float2( 2.0f * inv.x, 0.0f), float2(0.0f), float2(1.0f))).rg;
    float2 mvU = motion.sample(linearClamp, clamp(uv + float2(0.0f, -2.0f * inv.y), float2(0.0f), float2(1.0f))).rg;
    float2 mvD = motion.sample(linearClamp, clamp(uv + float2(0.0f,  2.0f * inv.y), float2(0.0f), float2(1.0f))).rg;
    float mvGrad = max(max(length(mv - mvL), length(mv - mvR)), max(length(mv - mvU), length(mv - mvD)));
    float disoccReactive = smoothstep(2.0f, 8.0f, mvGrad);

    // Static high-contrast HUD edge protection.
    float staticMask = 1.0f - smoothstep(0.012f, 0.032f, length(cur - prevSame));
    float lC = luma(cur);
    float lL = luma(curFrame.sample(linearClamp, clamp(uv + float2(-inv.x, 0.0f), float2(0.0f), float2(1.0f))).rgb);
    float lR = luma(curFrame.sample(linearClamp, clamp(uv + float2( inv.x, 0.0f), float2(0.0f), float2(1.0f))).rgb);
    float lU = luma(curFrame.sample(linearClamp, clamp(uv + float2(0.0f, -inv.y), float2(0.0f), float2(1.0f))).rgb);
    float lD = luma(curFrame.sample(linearClamp, clamp(uv + float2(0.0f,  inv.y), float2(0.0f), float2(1.0f))).rgb);
    float edge = max(max(abs(lC - lL), abs(lC - lR)), max(abs(lC - lU), abs(lC - lD)));
    float hudReactive = staticMask * smoothstep(0.04f, 0.14f, edge);

    float reactive = saturate(max(max(oob, photoReactive), max(disoccReactive, hudReactive)));
    reactiveOut.write(float4(reactive, 0.0f, 0.0f, 1.0f), gid);

    if (p.hasPseudoDepth != 0u) {
        // Motion-magnitude reversed-Z pseudo-depth: fast-moving foreground gets higher depth (closer)
        // so FSR 4 / Netal 3x3 foreground-depth MV dilation expands cleanly onto silhouettes.
        float pDepth = saturate(length(mv) / 32.0f);
        pseudoDepth.write(float4(pDepth, 0.0f, 0.0f, 1.0f), gid);
    }
}

// MARK: - NVIDIA NIS (Hoisted 4x4 Lanczos2 + Output-Resolution Directional Adaptive Sharpening)

static inline float lanczos2(float x) {
    x = fabs(x);
    if (x < 1e-4f) return 1.0f;
    if (x >= 2.0f) return 0.0f;
    float px = 3.14159265f * x;
    return (sin(px) * sin(px * 0.5f)) / (px * px * 0.5f);
}

kernel void nisScaleAndSharpen(
    texture2d<float, access::sample> src [[texture(0)]],
    texture2d<float, access::write>  dst [[texture(1)]],
    constant NISParams& p                [[buffer(0)]],
    uint2 gid                            [[thread_position_in_grid]])
{
    if (gid.x >= p.outSize.x || gid.y >= p.outSize.y) return;

    float2 inSz = float2(p.inSize);
    float2 outSz = float2(p.outSize);
    float2 invIn = 1.0f / inSz;
    float2 invOut = 1.0f / outSz;
    float2 pos = (float2(gid) + 0.5f) * (inSz / outSz) - 0.5f;
    float2 base = floor(pos);
    float2 frac = pos - base;
    int2 baseI = int2(base);
    int2 maxIn = int2(p.inSize) - int2(1);

    // Precompute separable Lanczos2 weights ONCE (8 calls instead of 40 sin() calls per pixel).
    float wx[4];
    float wy[4];
    for (int k = 0; k < 4; ++k) {
        wx[k] = lanczos2(float(k - 1) - frac.x);
        wy[k] = lanczos2(float(k - 1) - frac.y);
    }

    float3 accum = float3(0.0f);
    float wSum = 0.0f;
    float3 cMin = float3(1.0f);
    float3 cMax = float3(0.0f);

    for (int dy = 0; dy < 4; ++dy) {
        float yw = wy[dy];
        int sy = clamp(baseI.y + dy - 1, 0, maxIn.y);
        for (int dx = 0; dx < 4; ++dx) {
            float w = wx[dx] * yw;
            int sx = clamp(baseI.x + dx - 1, 0, maxIn.x);
            float3 s = src.read(uint2(sx, sy)).rgb;
            accum += s * w;
            wSum += w;
            if (dx >= 1 && dx <= 2 && dy >= 1 && dy <= 2) {
                cMin = min(cMin, s);
                cMax = max(cMax, s);
            }
        }
    }

    // Clamp ringing strictly inside local 2x2 neighborhood.
    float3 scaled = clamp(accum / max(wSum, 1e-5f), cMin, cMax);

    // Output-resolution directional adaptive sharpening (avoids thick input-pixel halos on 1080p->4K).
    float2 uvOut = (float2(gid) + 0.5f) * invOut;
    float3 cL = src.sample(linearClamp, clamp(uvOut + float2(-invOut.x, 0.0f), float2(0.0f), float2(1.0f))).rgb;
    float3 cR = src.sample(linearClamp, clamp(uvOut + float2( invOut.x, 0.0f), float2(0.0f), float2(1.0f))).rgb;
    float3 cU = src.sample(linearClamp, clamp(uvOut + float2(0.0f, -invOut.y), float2(0.0f), float2(1.0f))).rgb;
    float3 cD = src.sample(linearClamp, clamp(uvOut + float2(0.0f,  invOut.y), float2(0.0f), float2(1.0f))).rgb;

    float gH = fabs(luma(cL) - luma(cR));
    float gV = fabs(luma(cU) - luma(cD));
    float3 blur = (cL + cR + cU + cD) * 0.25f;
    float3 highpass = scaled - blur;

    // Suppress sharpening on noisy flat regions & clip overshoot tightly.
    float edgeMag = max(gH, gV);
    float edgeMask = smoothstep(0.015f, 0.14f, edgeMag);
    float strength = saturate(p.sharpness) * 0.55f * edgeMask;
    float3 sharpened = saturate(scaled + clamp(highpass * strength, float3(-0.08f), float3(0.08f)));

    dst.write(float4(sharpened, 1.0f), gid);
}

// MARK: - Pre-SR Anti-Aliasing (FXAA 3.11 Fast — smooths capture jaggies BEFORE upscaling)

kernel void fxaaPrePass(
    texture2d<float, access::sample> src [[texture(0)]],
    texture2d<float, access::write>  dst [[texture(1)]],
    constant FXAAParams& p               [[buffer(0)]],
    uint2 gid                            [[thread_position_in_grid]])
{
    if (gid.x >= p.size.x || gid.y >= p.size.y) return;

    float2 inv = 1.0f / float2(p.size);
    float2 uv = (float2(gid) + 0.5f) * inv;

    float3 rgbNW = src.sample(linearClamp, uv + float2(-1.0f, -1.0f) * inv).rgb;
    float3 rgbNE = src.sample(linearClamp, uv + float2( 1.0f, -1.0f) * inv).rgb;
    float3 rgbSW = src.sample(linearClamp, uv + float2(-1.0f,  1.0f) * inv).rgb;
    float3 rgbSE = src.sample(linearClamp, uv + float2( 1.0f,  1.0f) * inv).rgb;
    float3 rgbM  = src.sample(linearClamp, uv).rgb;

    float lNW = luma(rgbNW), lNE = luma(rgbNE), lSW = luma(rgbSW), lSE = luma(rgbSE), lM = luma(rgbM);
    float lMin = min(lM, min(min(lNW, lNE), min(lSW, lSE)));
    float lMax = max(lM, max(max(lNW, lNE), max(lSW, lSE)));
    float range = lMax - lMin;

    if (range < max(0.0416f, lMax * 0.125f)) {
        dst.write(float4(rgbM, 1.0f), gid);
        return;
    }

    float2 dir;
    dir.x = -((lNW + lNE) - (lSW + lSE));
    dir.y =  ((lNW + lSW) - (lNE + lSE));
    float dirReduce = max((lNW + lNE + lSW + lSE) * 0.03125f, 1.0f / 128.0f);
    float rcpDirMin = 1.0f / (min(fabs(dir.x), fabs(dir.y)) + dirReduce);
    dir = clamp(dir * rcpDirMin, float2(-8.0f), float2(8.0f)) * inv;

    float3 rgbA = 0.5f * (
        src.sample(linearClamp, clamp(uv + dir * (1.0f / 3.0f - 0.5f), 0.0f, 1.0f)).rgb +
        src.sample(linearClamp, clamp(uv + dir * (2.0f / 3.0f - 0.5f), 0.0f, 1.0f)).rgb);
    float3 rgbB = rgbA * 0.5f + 0.25f * (
        src.sample(linearClamp, clamp(uv + dir * -0.5f, 0.0f, 1.0f)).rgb +
        src.sample(linearClamp, clamp(uv + dir *  0.5f, 0.0f, 1.0f)).rgb);

    float lB = luma(rgbB);
    float3 outRGB = (lB < lMin || lB > lMax) ? rgbA : rgbB;
    dst.write(float4(saturate(outRGB), 1.0f), gid);
}

// MARK: - Zero-Copy GPU YUV (YUY2 / NV12) -> BGRA Conversion

kernel void convertYUY2ToBGRA(
    texture2d<float, access::sample> yuy2   [[texture(0)]],
    texture2d<float, access::write>  output [[texture(1)]],
    constant YUVConvertParams& p            [[buffer(0)]],
    uint2 gid                               [[thread_position_in_grid]])
{
    if (gid.x >= p.outSize.x || gid.y >= p.outSize.y) return;

    float y, cb, cr;
    if (p.packed422Sampler != 0u) {
        // Hardware gbgr422 / bgrg422 texture returns G = Y, B = Cb, R = Cr per pixel.
        float2 uv = (float2(gid) + 0.5f) / float2(p.outSize);
        float3 t = yuy2.sample(linearClamp, uv).rgb;
        y  = (t.g - p.o.x) * p.o.y;
        cb = t.b - 0.50196f;
        cr = t.r - 0.50196f;
    } else {
        // Raw rg8Unorm packed 4:2:2 layout: pairs at (x & ~1) and (x | 1).
        uint xEven = gid.x & ~1u;
        uint xOdd  = min(xEven + 1u, p.outSize.x - 1u);
        float2 pair0 = yuy2.read(uint2(xEven, gid.y)).rg;
        float2 pair1 = yuy2.read(uint2(xOdd,  gid.y)).rg;
        if (p.isYUYV != 0u) {
            y  = (((gid.x & 1u) == 0u ? pair0.r : pair1.r) - p.o.x) * p.o.y;
            cb = pair0.g - 0.50196f;
            cr = pair1.g - 0.50196f;
        } else {
            y  = (((gid.x & 1u) == 0u ? pair0.g : pair1.g) - p.o.x) * p.o.y;
            cb = pair0.r - 0.50196f;
            cr = pair1.r - 0.50196f;
        }
    }

    float3 v = float3(y, cb, cr);
    float3 rgb = saturate(float3(dot(p.r.xyz, v), dot(p.g.xyz, v), dot(p.b.xyz, v)));
    output.write(float4(rgb, 1.0f), gid);
}

kernel void convertNV12ToBGRA(
    texture2d<float, access::sample> yPlane    [[texture(0)]],
    texture2d<float, access::sample> cbcrPlane [[texture(1)]],
    texture2d<float, access::write>  output    [[texture(2)]],
    constant YUVConvertParams& p               [[buffer(0)]],
    uint2 gid                                  [[thread_position_in_grid]])
{
    if (gid.x >= p.outSize.x || gid.y >= p.outSize.y) return;

    float2 uv = (float2(gid) + 0.5f) / float2(p.outSize);
    float y = (yPlane.sample(linearClamp, uv).r - p.o.x) * p.o.y;
    float2 c = cbcrPlane.sample(linearClamp, uv).rg - 0.50196f;
    float3 v = float3(y, c.x, c.y);
    float3 rgb = saturate(float3(dot(p.r.xyz, v), dot(p.g.xyz, v), dot(p.b.xyz, v)));
    output.write(float4(rgb, 1.0f), gid);
}
"""

private struct EASUParams {
    var con0: SIMD4<Float>
    var con1: SIMD4<Float>
    var outSize: SIMD2<UInt32>
    var inSize: SIMD2<UInt32>
}

private struct RCASParams {
    var sharpness: Float
    var pad: UInt32 = 0
    var outSize: SIMD2<UInt32>
}

private struct SGSRParams {
    var inSize: SIMD2<Float>
    var outSize: SIMD2<Float>
    var invInSize: SIMD2<Float>
    var sharpness: Float
    var pad: Float = 0
}

private struct TemporalParams {
    var blendFactor: Float
    var motionScaleX: Float
    var motionScaleY: Float
    var reset: UInt32
    var hasReactive: UInt32
    var zeroMotion: UInt32
    var outSize: SIMD2<UInt32>
    var inSize: SIMD2<UInt32>
}

private struct FlowInterpParams {
    var t: Float
    var gain: Float
    var consistency: Float
    var hasFlow: UInt32
    var hudLock: UInt32
    var isSceneCut: UInt32
}

private struct DepthParams {
    var value: Float
}

private struct RefineMotionParams {
    var coverage: SIMD2<Float>
    var vectorScale: SIMD2<Float>
    var blockSize: SIMD2<UInt32>
    var frameSize: SIMD2<UInt32>
    var hasOpposite: UInt32
    var hasFrames: UInt32
}

private struct FillMotionParams {
    var coverage: SIMD2<Float>
    var blockSize: SIMD2<UInt32>
    var hasGuide: UInt32
    var stride: UInt32
}

private struct ExpandMotionParams {
    var coverage: SIMD2<Float>
    var vectorScale: SIMD2<Float>
    var outSize: SIMD2<UInt32>
    var blockSize: SIMD2<UInt32>
    var hasGuide: UInt32
    var hasDstFrame: UInt32
    var hudLock: UInt32
    var alreadyScaled: UInt32
}

private struct ReactiveParams {
    var size: SIMD2<UInt32>
    var hasPseudoDepth: UInt32
    var pad: UInt32 = 0
}

private struct NISParams {
    var sharpness: Float
    var pad: Float = 0
    var inSize: SIMD2<UInt32>
    var outSize: SIMD2<UInt32>
}

private struct FXAAParams {
    var size: SIMD2<UInt32>
}

private struct YUVConvertParams {
    var r: SIMD4<Float>
    var g: SIMD4<Float>
    var b: SIMD4<Float>
    var o: SIMD4<Float>
    var outSize: SIMD2<UInt32>
    var isYUYV: UInt32
    var packed422Sampler: UInt32
}

/// Manages compiled Metal compute pipelines and ping-pong scratch/history textures
/// for AMD FSR 1 (EASU + RCAS), Qualcomm SGSR v1, NVIDIA NIS, FXAA pre-pass,
/// FSR 3 Temporal SR, reactive mask generation, optical-flow FG, and GPU YUV->BGRA conversion.
final class FSRMetalEngine {
    let device: MTLDevice
    private let easuPipeline: MTLComputePipelineState
    private let sgsrPipeline: MTLComputePipelineState
    private let rcasPipeline: MTLComputePipelineState
    private let temporalPipeline: MTLComputePipelineState
    private let flowInterpPipeline: MTLComputePipelineState
    private let fillDepthPipeline: MTLComputePipelineState
    private let zeroMotionPipeline: MTLComputePipelineState
    private let refineMotionPipeline: MTLComputePipelineState
    private let fillMotionPipeline: MTLComputePipelineState
    private let expandMotionPipeline: MTLComputePipelineState
    private let reactivePipeline: MTLComputePipelineState
    private let nisPipeline: MTLComputePipelineState
    private let fxaaPipeline: MTLComputePipelineState
    private let hudLockPipeline: MTLComputePipelineState
    private let yuy2Pipeline: MTLComputePipelineState
    private let nv12Pipeline: MTLComputePipelineState

    // Scratch & temporal history textures (owning thread only).
    private var sizeKey = ""
    private var easuScratch: MTLTexture?
    private var historyA: MTLTexture?
    private var historyB: MTLTexture?
    private var historyFlip = false
    private var historyValid = false

    // Double-buffered block-resolution ping-pong scratch textures for race-free Refined Flow (2 in-flight GPU slots).
    private struct BlockScratchSlot {
        let flowA: MTLTexture
        let flowB: MTLTexture
        let confA: MTLTexture
        let confB: MTLTexture
    }
    private var blockScratchKey = ""
    private var blockScratchSlots: [BlockScratchSlot] = []

    init?(device: MTLDevice) {
        self.device = device
        guard let lib = try? device.makeLibrary(source: fsrMetalSource, options: nil) else { return nil }
        func pipe(_ name: String) -> MTLComputePipelineState? {
            guard let fn = lib.makeFunction(name: name) else { return nil }
            return try? device.makeComputePipelineState(function: fn)
        }
        guard let easu = pipe("fsr1EASU"),
              let sgsr = pipe("sgsrScale"),
              let rcas = pipe("fsr1RCAS"),
              let temp = pipe("fsr3TemporalAccumulate"),
              let flow = pipe("flowInterpolate"),
              let depth = pipe("fillDepth"),
              let zero = pipe("zeroMotion"),
              let refineMV = pipe("refineMotionBlocks"),
              let fillMV = pipe("fillMotionBlocks"),
              let expand = pipe("expandMotion"),
              let reactive = pipe("buildReactiveMask"),
              let nis = pipe("nisScaleAndSharpen"),
              let fxaa = pipe("fxaaPrePass"),
              let hudLock = pipe("hudLockRestore"),
              let yuy2 = pipe("convertYUY2ToBGRA"),
              let nv12 = pipe("convertNV12ToBGRA")
        else { return nil }
        self.easuPipeline = easu
        self.sgsrPipeline = sgsr
        self.rcasPipeline = rcas
        self.temporalPipeline = temp
        self.flowInterpPipeline = flow
        self.fillDepthPipeline = depth
        self.zeroMotionPipeline = zero
        self.refineMotionPipeline = refineMV
        self.fillMotionPipeline = fillMV
        self.expandMotionPipeline = expand
        self.reactivePipeline = reactive
        self.nisPipeline = nis
        self.fxaaPipeline = fxaa
        self.hudLockPipeline = hudLock
        self.yuy2Pipeline = yuy2
        self.nv12Pipeline = nv12
    }

    func resetHistory() {
        historyValid = false
    }

    /// Releases intermediate GPU scratch and history textures when a session stops.
    func releaseScratch() {
        sizeKey = ""
        easuScratch = nil
        historyA = nil
        historyB = nil
        historyValid = false
        blockScratchKey = ""
        blockScratchSlots.removeAll()
    }

    /// Encodes AMD FSR 1 (EASU + RCAS) from `source` to `output`.
    func encodeFSR1(commandBuffer cb: MTLCommandBuffer, source: MTLTexture, output: MTLTexture, sharpness: Float) {
        ensureBuffers(outW: output.width, outH: output.height)
        guard let scratch = easuScratch, let enc = cb.makeComputeCommandEncoder() else { return }
        enc.label = "FSR 1 (EASU + RCAS)"
        dispatchEASU(enc, source: source, dst: scratch)
        enc.memoryBarrier(scope: .textures)
        dispatchRCAS(enc, source: scratch, dst: output, sharpness: sharpness)
        enc.endEncoding()
    }

    /// Encodes Qualcomm SGSR v1 single-pass edge-directed spatial upscale + optional adaptive sharpening.
    func encodeSGSR(commandBuffer cb: MTLCommandBuffer, source: MTLTexture, output: MTLTexture, sharpness: Float = 0.5) {
        guard let enc = cb.makeComputeCommandEncoder() else { return }
        enc.label = "Qualcomm SGSR v1"
        var sp = SGSRParams(
            inSize: SIMD2(Float(source.width), Float(source.height)),
            outSize: SIMD2(Float(output.width), Float(output.height)),
            invInSize: SIMD2(1.0 / Float(max(source.width, 1)), 1.0 / Float(max(source.height, 1))),
            sharpness: sharpness
        )
        enc.setComputePipelineState(sgsrPipeline)
        enc.setTexture(source, index: 0)
        enc.setTexture(output, index: 1)
        enc.setBytes(&sp, length: MemoryLayout<SGSRParams>.stride, index: 0)
        dispatch2D(enc, width: output.width, height: output.height)
        enc.endEncoding()
    }

    /// Encodes standalone AMD RCAS contrast-adaptive sharpening (e.g. post-pass for MetalFX Spatial).
    func encodeRCAS(commandBuffer cb: MTLCommandBuffer, source: MTLTexture, output: MTLTexture, sharpness: Float) {
        guard let enc = cb.makeComputeCommandEncoder() else { return }
        enc.label = "FSR RCAS Sharpen"
        dispatchRCAS(enc, source: source, dst: output, sharpness: sharpness)
        enc.endEncoding()
    }

    /// Encodes NVIDIA NIS (hoisted 4x4 Lanczos2 + output-resolution directional adaptive sharpening).
    func encodeNIS(commandBuffer cb: MTLCommandBuffer, source: MTLTexture, output: MTLTexture, sharpness: Float) {
        guard let enc = cb.makeComputeCommandEncoder() else { return }
        enc.label = "NVIDIA NIS"
        var np = NISParams(
            sharpness: sharpness,
            inSize: SIMD2(UInt32(source.width), UInt32(source.height)),
            outSize: SIMD2(UInt32(output.width), UInt32(output.height))
        )
        enc.setComputePipelineState(nisPipeline)
        enc.setTexture(source, index: 0)
        enc.setTexture(output, index: 1)
        enc.setBytes(&np, length: MemoryLayout<NISParams>.stride, index: 0)
        dispatch2D(enc, width: output.width, height: output.height)
        enc.endEncoding()
    }

    /// Encodes pre-upscale FXAA anti-aliasing at source resolution (smooths capture jaggies before SR).
    func encodeFXAA(commandBuffer cb: MTLCommandBuffer, source: MTLTexture, output: MTLTexture) {
        guard let enc = cb.makeComputeCommandEncoder() else { return }
        enc.label = "FXAA Pre-Pass"
        var fp = FXAAParams(size: SIMD2(UInt32(output.width), UInt32(output.height)))
        enc.setComputePipelineState(fxaaPipeline)
        enc.setTexture(source, index: 0)
        enc.setTexture(output, index: 1)
        enc.setBytes(&fp, length: MemoryLayout<FXAAParams>.stride, index: 0)
        dispatch2D(enc, width: output.width, height: output.height)
        enc.endEncoding()
    }

    /// Encodes AMD FSR 3-style Temporal Super Resolution:
    /// EASU spatial reconstruction → 5-tap Catmull-Rom history reprojection with reactive mask & YCoCg clamping → RCAS.
    func encodeFSR3Temporal(commandBuffer cb: MTLCommandBuffer, source: MTLTexture, motion: MTLTexture,
                            output: MTLTexture, sharpness: Float, motionScaleX: Float = 1.0, motionScaleY: Float = 1.0,
                            reset: Bool = false, reactiveMask: MTLTexture? = nil, zeroMotion: Bool = false) {
        ensureBuffers(outW: output.width, outH: output.height)
        guard let scratch = easuScratch, let hA = historyA, let hB = historyB,
              let enc = cb.makeComputeCommandEncoder()
        else { return }
        enc.label = "FSR 3 Temporal (EASU + Catmull-Rom TAA + RCAS)"

        // Pass 1: EASU spatial upscale into scratch.
        dispatchEASU(enc, source: source, dst: scratch)
        enc.memoryBarrier(scope: .textures)

        // Pass 2: Temporal accumulation using ping-pong history buffers.
        let prevHist = historyFlip ? hB : hA
        let currHist = historyFlip ? hA : hB
        var tp = TemporalParams(
            blendFactor: 0.82,
            motionScaleX: motionScaleX,
            motionScaleY: motionScaleY,
            reset: (reset || !historyValid) ? 1 : 0,
            hasReactive: reactiveMask != nil ? 1 : 0,
            zeroMotion: zeroMotion ? 1 : 0,
            outSize: SIMD2(UInt32(output.width), UInt32(output.height)),
            inSize: SIMD2(UInt32(source.width), UInt32(source.height))
        )
        enc.setComputePipelineState(temporalPipeline)
        enc.setTexture(scratch, index: 0)
        enc.setTexture(prevHist, index: 1)
        enc.setTexture(motion, index: 2)
        enc.setTexture(currHist, index: 3)
        enc.setTexture(reactiveMask ?? scratch, index: 4)
        enc.setBytes(&tp, length: MemoryLayout<TemporalParams>.stride, index: 0)
        dispatch2D(enc, width: output.width, height: output.height)
        enc.memoryBarrier(scope: .textures)

        // Pass 3: RCAS sharpening into final output.
        dispatchRCAS(enc, source: currHist, dst: output, sharpness: sharpness)
        enc.endEncoding()

        historyFlip.toggle()
        historyValid = true
    }

    /// Encodes bidirectional optical-flow frame interpolation between `prev` and `next` at phase `t`.
    func encodeFlowInterpolate(commandBuffer cb: MTLCommandBuffer, prev: MTLTexture, next: MTLTexture,
                               forwardFlow: MTLTexture, backwardFlow: MTLTexture, output: MTLTexture,
                               phase t: Float, hasFlow: Bool, hudLock: Bool = false, isSceneCut: Bool = false) {
        guard let enc = cb.makeComputeCommandEncoder() else { return }
        enc.label = "FSR 3 Optical-Flow Interpolate"
        var fp = FlowInterpParams(
            t: t,
            gain: 1.0,
            consistency: 2.0,
            hasFlow: hasFlow ? 1 : 0,
            hudLock: hudLock ? 1 : 0,
            isSceneCut: isSceneCut ? 1 : 0
        )
        enc.setComputePipelineState(flowInterpPipeline)
        enc.setTexture(prev, index: 0)
        enc.setTexture(next, index: 1)
        enc.setTexture(forwardFlow, index: 2)
        enc.setTexture(backwardFlow, index: 3)
        enc.setTexture(output, index: 4)
        enc.setBytes(&fp, length: MemoryLayout<FlowInterpParams>.stride, index: 0)
        dispatch2D(enc, width: output.width, height: output.height)
        enc.endEncoding()
    }

    /// Restores crisp static HUD edges and bar interiors from `next` onto an in-place generated frame.
    func encodeHUDLock(commandBuffer cb: MTLCommandBuffer, prev: MTLTexture, next: MTLTexture, generated: MTLTexture) {
        guard let enc = cb.makeComputeCommandEncoder() else { return }
        enc.label = "Auto HUD Lock"
        enc.setComputePipelineState(hudLockPipeline)
        enc.setTexture(prev, index: 0)
        enc.setTexture(next, index: 1)
        enc.setTexture(generated, index: 2)
        dispatch2D(enc, width: generated.width, height: generated.height)
        enc.endEncoding()
    }

    func encodeFillDepth(commandBuffer cb: MTLCommandBuffer, depth: MTLTexture, value: Float) {
        guard let enc = cb.makeComputeCommandEncoder() else { return }
        var dp = DepthParams(value: value)
        enc.setComputePipelineState(fillDepthPipeline)
        enc.setTexture(depth, index: 0)
        enc.setBytes(&dp, length: MemoryLayout<DepthParams>.stride, index: 0)
        dispatch2D(enc, width: depth.width, height: depth.height)
        enc.endEncoding()
    }

    func encodeZeroMotion(commandBuffer cb: MTLCommandBuffer, motion: MTLTexture) {
        guard let enc = cb.makeComputeCommandEncoder() else { return }
        enc.setComputePipelineState(zeroMotionPipeline)
        enc.setTexture(motion, index: 0)
        dispatch2D(enc, width: motion.width, height: motion.height)
        enc.endEncoding()
    }

    /// Refined Optical Flow pipeline:
    /// 1. Block-space median + OOB + forward-backward consistency + 3x3 photometric candidate refinement
    /// 2. Iterative 2-pass appearance-guided border/hole motion propagation (eliminates panning edge flicker)
    /// 3. Silhouette-snapped bilateral/photometric expansion + pre-interpolation Motion-Vector HUD Zeroing
    /// All stages run inside one compute encoder with double-buffered block scratch textures (`slotIndex`).
    func encodeExpandMotion(commandBuffer cb: MTLCommandBuffer, blocks: MTLTexture, denseMotion: MTLTexture,
                            coverage: SIMD2<Float>, vectorScale: SIMD2<Float>,
                            lumaGuide: MTLTexture? = nil,
                            dstFrame: MTLTexture? = nil,
                            oppositeBlocks: MTLTexture? = nil,
                            hudLock: Bool = false,
                            slotIndex: Int = 0) {
        ensureBlockScratch(w: blocks.width, h: blocks.height)
        guard !blockScratchSlots.isEmpty, let enc = cb.makeComputeCommandEncoder() else { return }
        let slot = blockScratchSlots[slotIndex % blockScratchSlots.count]
        enc.label = "Refined Optical Flow + HUD Motion Protection"

        let bw = blocks.width, bh = blocks.height
        let hasFrames = (lumaGuide != nil && dstFrame != nil)

        // Pass 1: Block-space median + FB consistency + 3x3 photometric candidate refinement -> (flowA, confA).
        var rp = RefineMotionParams(
            coverage: coverage,
            vectorScale: vectorScale,
            blockSize: SIMD2(UInt32(bw), UInt32(bh)),
            frameSize: SIMD2(UInt32(denseMotion.width), UInt32(denseMotion.height)),
            hasOpposite: oppositeBlocks != nil ? 1 : 0,
            hasFrames: hasFrames ? 1 : 0
        )
        enc.setComputePipelineState(refineMotionPipeline)
        enc.setTexture(blocks, index: 0)
        enc.setTexture(oppositeBlocks ?? blocks, index: 1)
        enc.setTexture(lumaGuide ?? blocks, index: 2)
        enc.setTexture(dstFrame ?? lumaGuide ?? blocks, index: 3)
        enc.setTexture(slot.flowA, index: 4)
        enc.setTexture(slot.confA, index: 5)
        enc.setBytes(&rp, length: MemoryLayout<RefineMotionParams>.stride, index: 0)
        dispatch2D(enc, width: bw, height: bh)
        enc.memoryBarrier(scope: .textures)

        // Pass 2a (stride 1): Fill immediate occluded holes & borders (flowA/confA -> flowB/confB).
        var fp1 = FillMotionParams(
            coverage: coverage,
            blockSize: SIMD2(UInt32(bw), UInt32(bh)),
            hasGuide: lumaGuide != nil ? 1 : 0,
            stride: 1
        )
        enc.setComputePipelineState(fillMotionPipeline)
        enc.setTexture(slot.flowA, index: 0)
        enc.setTexture(slot.confA, index: 1)
        enc.setTexture(lumaGuide ?? blocks, index: 2)
        enc.setTexture(slot.flowB, index: 3)
        enc.setTexture(slot.confB, index: 4)
        enc.setBytes(&fp1, length: MemoryLayout<FillMotionParams>.stride, index: 0)
        dispatch2D(enc, width: bw, height: bh)
        enc.memoryBarrier(scope: .textures)

        // Pass 2b (stride 2): Extend trusted camera pan vectors across wider border bands (flowB/confB -> flowA/confA).
        var fp2 = FillMotionParams(
            coverage: coverage,
            blockSize: SIMD2(UInt32(bw), UInt32(bh)),
            hasGuide: lumaGuide != nil ? 1 : 0,
            stride: 2
        )
        enc.setComputePipelineState(fillMotionPipeline)
        enc.setTexture(slot.flowB, index: 0)
        enc.setTexture(slot.confB, index: 1)
        enc.setTexture(lumaGuide ?? blocks, index: 2)
        enc.setTexture(slot.flowA, index: 3)
        enc.setTexture(slot.confA, index: 4)
        enc.setBytes(&fp2, length: MemoryLayout<FillMotionParams>.stride, index: 0)
        dispatch2D(enc, width: bw, height: bh)
        enc.memoryBarrier(scope: .textures)

        // Pass 3: Photometric joint-bilateral full-res expansion + Motion-Vector HUD Zeroing.
        var ep = ExpandMotionParams(
            coverage: coverage,
            vectorScale: vectorScale,
            outSize: SIMD2(UInt32(denseMotion.width), UInt32(denseMotion.height)),
            blockSize: SIMD2(UInt32(bw), UInt32(bh)),
            hasGuide: lumaGuide != nil ? 1 : 0,
            hasDstFrame: hasFrames ? 1 : 0,
            hudLock: (hudLock && hasFrames) ? 1 : 0,
            alreadyScaled: 1
        )
        enc.setComputePipelineState(expandMotionPipeline)
        enc.setTexture(slot.flowA, index: 0)
        enc.setTexture(denseMotion, index: 1)
        enc.setTexture(lumaGuide ?? slot.flowA, index: 2)
        enc.setTexture(dstFrame ?? lumaGuide ?? slot.flowA, index: 3)
        enc.setBytes(&ep, length: MemoryLayout<ExpandMotionParams>.stride, index: 0)
        dispatch2D(enc, width: denseMotion.width, height: denseMotion.height)
        enc.endEncoding()
    }

    /// Builds a 2D reactive/disocclusion/HUD mask (`r8Unorm`) and optional motion-magnitude pseudo-depth (`r32Float`).
    func encodeBuildReactiveMask(commandBuffer cb: MTLCommandBuffer, prev: MTLTexture, cur: MTLTexture,
                                 motion: MTLTexture, reactiveOut: MTLTexture, pseudoDepthOut: MTLTexture? = nil) {
        guard let enc = cb.makeComputeCommandEncoder() else { return }
        enc.label = "Build 2D Reactive Mask"
        var rp = ReactiveParams(
            size: SIMD2(UInt32(reactiveOut.width), UInt32(reactiveOut.height)),
            hasPseudoDepth: pseudoDepthOut != nil ? 1 : 0
        )
        enc.setComputePipelineState(reactivePipeline)
        enc.setTexture(prev, index: 0)
        enc.setTexture(cur, index: 1)
        enc.setTexture(motion, index: 2)
        enc.setTexture(reactiveOut, index: 3)
        enc.setTexture(pseudoDepthOut ?? reactiveOut, index: 4)
        enc.setBytes(&rp, length: MemoryLayout<ReactiveParams>.stride, index: 0)
        dispatch2D(enc, width: reactiveOut.width, height: reactiveOut.height)
        enc.endEncoding()
    }

    /// Zero-copy GPU conversion of packed 4:2:2 (YUY2/UYVY via gbgr422/bgrg422 or rg8Unorm) into BGRA output.
    func encodeConvertYUY2ToBGRA(commandBuffer cb: MTLCommandBuffer, yuy2: MTLTexture, output: MTLTexture,
                                 isYUYV: Bool = true, isFullRange: Bool = false, isBT601: Bool = false) {
        guard let enc = cb.makeComputeCommandEncoder() else { return }
        enc.label = "GPU YUY2 -> BGRA"
        let isPacked422 = (yuy2.pixelFormat == .gbgr422 || yuy2.pixelFormat == .bgrg422)
        var yp = Self.makeYUVParams(outW: output.width, outH: output.height,
                                    isYUYV: isYUYV, packed422: isPacked422,
                                    isFullRange: isFullRange, isBT601: isBT601)
        enc.setComputePipelineState(yuy2Pipeline)
        enc.setTexture(yuy2, index: 0)
        enc.setTexture(output, index: 1)
        enc.setBytes(&yp, length: MemoryLayout<YUVConvertParams>.stride, index: 0)
        dispatch2D(enc, width: output.width, height: output.height)
        enc.endEncoding()
    }

    /// Zero-copy GPU conversion of bi-planar NV12/P010 (`yPlane` + `cbcrPlane`) into BGRA output.
    func encodeConvertNV12ToBGRA(commandBuffer cb: MTLCommandBuffer, yPlane: MTLTexture, cbcrPlane: MTLTexture,
                                 output: MTLTexture, isFullRange: Bool = false, isBT601: Bool = false) {
        guard let enc = cb.makeComputeCommandEncoder() else { return }
        enc.label = "GPU NV12 -> BGRA"
        var yp = Self.makeYUVParams(outW: output.width, outH: output.height,
                                    isYUYV: true, packed422: false,
                                    isFullRange: isFullRange, isBT601: isBT601)
        enc.setComputePipelineState(nv12Pipeline)
        enc.setTexture(yPlane, index: 0)
        enc.setTexture(cbcrPlane, index: 1)
        enc.setTexture(output, index: 2)
        enc.setBytes(&yp, length: MemoryLayout<YUVConvertParams>.stride, index: 0)
        dispatch2D(enc, width: output.width, height: output.height)
        enc.endEncoding()
    }

    // MARK: - Private

    private static func makeYUVParams(outW: Int, outH: Int, isYUYV: Bool, packed422: Bool,
                                      isFullRange: Bool, isBT601: Bool) -> YUVConvertParams {
        let (crR, cbG, crG, cbB): (Float, Float, Float, Float) = switch (isBT601, isFullRange) {
        case (false, false): (1.7927, -0.2132, -0.5329, 2.1124)
        case (true, false):  (1.5960, -0.3918, -0.8130, 2.0172)
        case (false, true):  (1.5748, -0.1873, -0.4681, 1.8556)
        case (true, true):   (1.4020, -0.3441, -0.7141, 1.7720)
        }
        return YUVConvertParams(
            r: SIMD4(1, 0, crR, 0),
            g: SIMD4(1, cbG, crG, 0),
            b: SIMD4(1, cbB, 0, 0),
            o: isFullRange ? SIMD4(0, 1, 0, 0) : SIMD4(16.0 / 255.0, 255.0 / 219.0, 0, 0),
            outSize: SIMD2(UInt32(outW), UInt32(outH)),
            isYUYV: isYUYV ? 1 : 0,
            packed422Sampler: packed422 ? 1 : 0
        )
    }

    private func dispatchEASU(_ enc: MTLComputeCommandEncoder, source: MTLTexture, dst: MTLTexture) {
        let inW = Float(source.width), inH = Float(source.height)
        let outW = Float(dst.width), outH = Float(dst.height)
        let sx = inW / outW, sy = inH / outH
        var ep = EASUParams(
            con0: SIMD4(sx, sy, 0.5 * sx - 0.5, 0.5 * sy - 0.5),
            con1: SIMD4(1.0 / inW, 1.0 / inH, 0, 0),
            outSize: SIMD2(UInt32(dst.width), UInt32(dst.height)),
            inSize: SIMD2(UInt32(source.width), UInt32(source.height))
        )
        enc.setComputePipelineState(easuPipeline)
        enc.setTexture(source, index: 0)
        enc.setTexture(dst, index: 1)
        enc.setBytes(&ep, length: MemoryLayout<EASUParams>.stride, index: 0)
        dispatch2D(enc, width: dst.width, height: dst.height)
    }

    private func dispatchRCAS(_ enc: MTLComputeCommandEncoder, source: MTLTexture, dst: MTLTexture, sharpness: Float) {
        var rp = RCASParams(sharpness: sharpness, outSize: SIMD2(UInt32(dst.width), UInt32(dst.height)))
        enc.setComputePipelineState(rcasPipeline)
        enc.setTexture(source, index: 0)
        enc.setTexture(dst, index: 1)
        enc.setBytes(&rp, length: MemoryLayout<RCASParams>.stride, index: 0)
        dispatch2D(enc, width: dst.width, height: dst.height)
    }

    private func dispatch2D(_ enc: MTLComputeCommandEncoder, width: Int, height: Int) {
        let tg = MTLSize(width: 16, height: 8, depth: 1)
        let grid = MTLSize(width: width, height: height, depth: 1)
        enc.dispatchThreads(grid, threadsPerThreadgroup: tg)
    }

    private func ensureBuffers(outW: Int, outH: Int) {
        let key = "\(outW)x\(outH)"
        if key == sizeKey, easuScratch != nil, historyA != nil, historyB != nil { return }
        sizeKey = key
        historyValid = false
        let desc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba16Float, width: outW, height: outH, mipmapped: false)
        desc.usage = [.shaderRead, .shaderWrite]
        desc.storageMode = .private
        easuScratch = device.makeTexture(descriptor: desc)
        historyA = device.makeTexture(descriptor: desc)
        historyB = device.makeTexture(descriptor: desc)
    }

    private func ensureBlockScratch(w: Int, h: Int) {
        let key = "\(w)x\(h)"
        if key == blockScratchKey, blockScratchSlots.count == 2 { return }
        blockScratchKey = key
        blockScratchSlots.removeAll()
        let flowDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rg16Float, width: max(w, 1), height: max(h, 1), mipmapped: false)
        flowDesc.usage = [.shaderRead, .shaderWrite]
        flowDesc.storageMode = .private
        let confDesc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .r8Unorm, width: max(w, 1), height: max(h, 1), mipmapped: false)
        confDesc.usage = [.shaderRead, .shaderWrite]
        confDesc.storageMode = .private
        for _ in 0..<2 {
            guard let fA = device.makeTexture(descriptor: flowDesc),
                  let fB = device.makeTexture(descriptor: flowDesc),
                  let cA = device.makeTexture(descriptor: confDesc),
                  let cB = device.makeTexture(descriptor: confDesc)
            else { return }
            blockScratchSlots.append(BlockScratchSlot(flowA: fA, flowB: fB, confA: cA, confB: cB))
        }
    }
}
