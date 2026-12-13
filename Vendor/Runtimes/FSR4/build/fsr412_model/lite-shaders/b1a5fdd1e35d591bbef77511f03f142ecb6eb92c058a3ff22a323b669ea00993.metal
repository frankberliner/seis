#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

template<typename T>
inline T spvQuadSwap(T value, uint dir)
{
    return quad_shuffle_xor(value, dir + 1);
}

template<>
inline bool spvQuadSwap(bool value, uint dir)
{
    return !!quad_shuffle_xor((ushort)value, dir + 1);
}

template<uint N>
inline vec<bool, N> spvQuadSwap(vec<bool, N> value, uint dir)
{
    return (vec<bool, N>)quad_shuffle_xor((vec<ushort, N>)value, dir + 1);
}

struct type_RWByteAddressBuffer
{
    uint _m0[1];
};

struct type_ByteAddressBuffer
{
    uint _m0[1];
};

struct type_MLSR_Optimized_Constants
{
    float2 inv_size;
    float2 scale;
    float2 inv_scale;
    float2 jitter;
    float2 mv_scale;
    float2 tex_size;
    float2 max_renderSize;
    float2 fMotionVectorJitterCancellation;
    uint width;
    uint height;
    uint reset;
    uint width_lr;
    uint height_lr;
    float preExposure;
    float previous_preExposure;
    uint rcas_enabled;
    float rcas_sharpness;
    float pad;
};

kernel void fsr4_model_v07_fp8_no_scale_prepass(device type_RWByteAddressBuffer& ScratchBuffer [[buffer(0)]], device type_ByteAddressBuffer& InitializerBuffer [[buffer(1)]], constant type_MLSR_Optimized_Constants& MLSR_Optimized_Constants [[buffer(2)]], texture2d<half> r_history_color [[texture(0)]], texture2d<float> r_velocity [[texture(1)]], texture2d<float> r_input_color [[texture(2)]], texture2d<half> r_recurrent_0 [[texture(3)]], texture2d<half, access::write> rw_reprojected_color [[texture(4)]], sampler g_history_sampler [[sampler(0)]], uint3 gl_WorkGroupID [[threadgroup_position_in_grid]], uint3 gl_LocalInvocationID [[thread_position_in_threadgroup]])
{
    do
    {
        uint _156 = gl_LocalInvocationID.x >> 2u;
        uint2 _166 = uint2(((_156 % 8u) << 1u) | (gl_LocalInvocationID.x & 1u), ((_156 / 8u) << 1u) | ((gl_LocalInvocationID.x & 3u) >> 1u));
        uint2 _174 = _166 + uint2(gl_WorkGroupID.x * 16u, gl_WorkGroupID.y * 16u);
        bool _185;
        if (_174.x < MLSR_Optimized_Constants.width)
        {
            _185 = _174.y >= MLSR_Optimized_Constants.height;
        }
        else
        {
            _185 = true;
        }
        if (_185)
        {
            break;
        }
        float2 _192 = float2(_174);
        float2 _197 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + (_192 * MLSR_Optimized_Constants.inv_scale)) + MLSR_Optimized_Constants.jitter;
        int2 _199 = int2(floor(_197));
        int _200 = _199.x;
        int _201 = _200 + 1;
        int _202 = _199.y;
        int _203 = _202 + 1;
        uint _204 = uint(_200);
        uint _205 = uint(_202);
        int2 _216 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
        uint _223 = uint(_201);
        uint _232 = uint(_203);
        float _250 = _197.x;
        float _255 = MLSR_Optimized_Constants.scale.x * abs(float(_200) - _250);
        float _258 = exp((_255 * _255) * (-2.2634675502777099609375));
        float _262 = MLSR_Optimized_Constants.scale.x * abs(float(_201) - _250);
        float _265 = exp((_262 * _262) * (-2.2634675502777099609375));
        float _267 = _197.y;
        float _272 = MLSR_Optimized_Constants.scale.y * abs(float(_202) - _267);
        float _275 = exp((_272 * _272) * (-2.2634675502777099609375));
        float _279 = MLSR_Optimized_Constants.scale.y * abs(float(_203) - _267);
        float _282 = exp((_279 * _279) * (-2.2634675502777099609375));
        float _283 = _258 * _275;
        float _284 = _265 * _275;
        float _285 = _258 * _282;
        float _286 = _265 * _282;
        float _292 = precise::max(precise::max(precise::max(_283, _284), _285), _286);
        float3 _301 = (((((r_input_color.read(uint2(uint2(clamp(int2(uint2(_204, _205)), int2(0), _216))), 0u).xyz * 1.0) * _283) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_223, _205)), int2(0), _216))), 0u).xyz * 1.0) * _284)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_204, _232)), int2(0), _216))), 0u).xyz * 1.0) * _285)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_223, _232)), int2(0), _216))), 0u).xyz * 1.0) * _286)) / float3(((_283 + _284) + _285) + _286);
        float _302 = _301.x;
        float _304 = _301.z;
        float4 _305 = float4(_302, _301.y, _304, _292);
        float _306 = _292 * 0.100000001490116119384765625;
        float2 _315 = (r_velocity.read(uint2(_174), 0u).xy * MLSR_Optimized_Constants.mv_scale) - MLSR_Optimized_Constants.fMotionVectorJitterCancellation;
        float2 _334;
        bool _335;
        do
        {
            bool _325;
            if (!any(isnan(_315)))
            {
                _325 = any(isinf(_315));
            }
            else
            {
                _325 = true;
            }
            bool _331;
            if (!_325)
            {
                _331 = any(_315 > float2(1000000.0));
            }
            else
            {
                _331 = true;
            }
            if (_331)
            {
                _334 = float2(0.0);
                _335 = true;
                break;
            }
            _334 = _315;
            _335 = false;
            break;
        } while(false);
        float3 _358;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _358 = _305.xyz;
        }
        else
        {
            _358 = float3(0.0);
        }
        bool _368;
        if (!_335)
        {
            _368 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _368 = false;
        }
        float4 _538;
        float3 _539;
        if (_368)
        {
            float2 _372 = _192 + (float2((abs(_334.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _334.x, (abs(_334.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _334.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _373 = _372 + float2(0.5);
            float _377 = _372.x;
            bool _384;
            if (0.0 <= _377)
            {
                _384 = _377 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _384 = false;
            }
            bool _389;
            if (_384)
            {
                _389 = 0.0 <= _372.y;
            }
            else
            {
                _389 = false;
            }
            bool _396;
            if (_389)
            {
                _396 = _372.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _396 = false;
            }
            float4 _529;
            float3 _530;
            if (_396)
            {
                float2 _399 = floor(_372);
                float2 _400 = _399 + float2(0.5);
                float2 _401 = _373 - _400;
                float2 _402 = _401 * 0.5;
                float2 _406 = _401 * (float2(-0.5) + (_401 * (float2(1.0) - _402)));
                float2 _407 = _401 * _401;
                float2 _408 = _401 * 1.5;
                float2 _415 = _401 * (float2(0.5) + (_401 * (float2(2.0) - _408)));
                float2 _417 = _407 * (float2(-0.5) + _402);
                float2 _418 = (float2(1.0) + (_407 * (float2(-2.5) + _408))) + _415;
                float2 _423 = (_399 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _424 = (_399 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _425 = (_400 + (_415 / _418)) / MLSR_Optimized_Constants.tex_size;
                float _428 = _423.x;
                float _429 = _423.y;
                float _434 = _406.x;
                float _436 = _406.y;
                float _446 = _418.x;
                float _452 = _424.x;
                float _458 = _417.x;
                float _471 = _418.y;
                float _495 = _424.y;
                float _502 = _417.y;
                float3 _523 = (((((((((float3(r_history_color.sample(g_history_sampler, _423, level(0.0)).xyz) * _434) * _436) + ((float3(r_history_color.sample(g_history_sampler, float2(_425.x, _429), level(0.0)).xyz) * _446) * _436)) + ((float3(r_history_color.sample(g_history_sampler, float2(_452, _429), level(0.0)).xyz) * _458) * _436)) + ((float3(r_history_color.sample(g_history_sampler, float2(_428, _425.y), level(0.0)).xyz) * _434) * _471)) + ((float3(r_history_color.sample(g_history_sampler, _425, level(0.0)).xyz) * _446) * _471)) + ((float3(r_history_color.sample(g_history_sampler, float2(_452, _425.y), level(0.0)).xyz) * _458) * _471)) + ((float3(r_history_color.sample(g_history_sampler, float2(_428, _495), level(0.0)).xyz) * _434) * _502)) + ((float3(r_history_color.sample(g_history_sampler, float2(_425.x, _495), level(0.0)).xyz) * _446) * _502)) + ((float3(r_history_color.sample(g_history_sampler, _424, level(0.0)).xyz) * _458) * _502);
                _529 = float4(r_recurrent_0.sample(g_history_sampler, (_373 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _530 = _523;
            }
            else
            {
                _529 = float4(0.0);
                _530 = _358;
            }
            _538 = _529;
            _539 = (_305.xyz * _306) + ((precise::max(_530, float3(0.0)) * 1.0) * (1.0 - _306));
        }
        else
        {
            _538 = float4(0.0);
            _539 = _358;
        }
        rw_reprojected_color.write(half3(_539).xyzz, uint2(_174));
        float _546 = ((_302 * 0.2125999927520751953125) + (_301.y * 0.715200006961822509765625)) + (_304 * 0.072200000286102294921875);
        float _556 = ((_539.x * 0.2125999927520751953125) + (_539.y * 0.715200006961822509765625)) + (_539.z * 0.072200000286102294921875);
        half4 _579 = half4((half(2.0) * half(_546)) - half(1.0), (half(2.0) * half(_556)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_304 - _546) - (_539.z - _556)), 2.0) + powr(0.635001242160797119140625 * ((_302 - _546) - (_539.x - _556)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_538.x)) - half(1.0));
        half4 _592 = half4((half(2.0) * half(_538.y)) - half(1.0), (half(2.0) * half(_538.z)) - half(1.0), (half(2.0) * half(_538.w)) - half(1.0), half(0.0));
        uint2 _593 = _166 % uint2(2u);
        uint _598 = (16u * _593.x) + (512u * _593.y);
        uint _599 = _598 >> 2u;
        uint _602 = _599 + 1u;
        uint _605 = _599 + 2u;
        uint _608 = _599 + 3u;
        half4 _631 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_599] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_599] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_602] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_602] >> 16u)).x)));
        half2 _633 = _579.xy;
        float2 _635 = float2(_631.xy * _633);
        half2 _640 = _579.zw;
        float2 _642 = float2(_631.zw * _640);
        half4 _667 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_605] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_605] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_608] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_608] >> 16u)).x)));
        half2 _669 = _592.xy;
        float2 _671 = float2(_667.xy * _669);
        half2 _677 = _592.zw;
        float2 _679 = float2(_667.zw * _677);
        float _683 = (_679.x + _679.y) + ((_671.x + _671.y) + ((_642.x + _642.y) + (_635.x + _635.y)));
        float _684 = spvQuadSwap(_683, 0u);
        float _685 = _683 + _684;
        float _686 = spvQuadSwap(_685, 1u);
        uint _689 = (_598 + 32u) >> 2u;
        uint _692 = _689 + 1u;
        uint _695 = _689 + 2u;
        uint _698 = _689 + 3u;
        half4 _721 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_689] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_689] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_692] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_692] >> 16u)).x)));
        float2 _724 = float2(_721.xy * _633);
        float2 _730 = float2(_721.zw * _640);
        half4 _755 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_695] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_695] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_698] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_698] >> 16u)).x)));
        float2 _758 = float2(_755.xy * _669);
        float2 _765 = float2(_755.zw * _677);
        float _769 = (_765.x + _765.y) + ((_758.x + _758.y) + ((_730.x + _730.y) + (_724.x + _724.y)));
        float _770 = spvQuadSwap(_769, 0u);
        float _771 = _769 + _770;
        float _772 = spvQuadSwap(_771, 1u);
        uint _775 = (_598 + 64u) >> 2u;
        uint _778 = _775 + 1u;
        uint _781 = _775 + 2u;
        uint _784 = _775 + 3u;
        half4 _807 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_775] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_775] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_778] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_778] >> 16u)).x)));
        float2 _810 = float2(_807.xy * _633);
        float2 _816 = float2(_807.zw * _640);
        half4 _841 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_781] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_781] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_784] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_784] >> 16u)).x)));
        float2 _844 = float2(_841.xy * _669);
        float2 _851 = float2(_841.zw * _677);
        float _855 = (_851.x + _851.y) + ((_844.x + _844.y) + ((_816.x + _816.y) + (_810.x + _810.y)));
        float _856 = spvQuadSwap(_855, 0u);
        float _857 = _855 + _856;
        float _858 = spvQuadSwap(_857, 1u);
        uint _861 = (_598 + 96u) >> 2u;
        uint _864 = _861 + 1u;
        uint _867 = _861 + 2u;
        uint _870 = _861 + 3u;
        half4 _893 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_861] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_861] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_864] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_864] >> 16u)).x)));
        float2 _896 = float2(_893.xy * _633);
        float2 _902 = float2(_893.zw * _640);
        half4 _927 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_867] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_867] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_870] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_870] >> 16u)).x)));
        float2 _930 = float2(_927.xy * _669);
        float2 _937 = float2(_927.zw * _677);
        float _941 = (_937.x + _937.y) + ((_930.x + _930.y) + ((_902.x + _902.y) + (_896.x + _896.y)));
        float _942 = spvQuadSwap(_941, 0u);
        float _943 = _941 + _942;
        float _944 = spvQuadSwap(_943, 1u);
        uint _947 = (_598 + 128u) >> 2u;
        uint _950 = _947 + 1u;
        uint _953 = _947 + 2u;
        uint _956 = _947 + 3u;
        half4 _979 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_947] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_947] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_950] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_950] >> 16u)).x)));
        float2 _982 = float2(_979.xy * _633);
        float2 _988 = float2(_979.zw * _640);
        half4 _1013 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_953] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_953] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_956] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_956] >> 16u)).x)));
        float2 _1016 = float2(_1013.xy * _669);
        float2 _1023 = float2(_1013.zw * _677);
        float _1027 = (_1023.x + _1023.y) + ((_1016.x + _1016.y) + ((_988.x + _988.y) + (_982.x + _982.y)));
        float _1028 = spvQuadSwap(_1027, 0u);
        float _1029 = _1027 + _1028;
        float _1030 = spvQuadSwap(_1029, 1u);
        uint _1033 = (_598 + 160u) >> 2u;
        uint _1036 = _1033 + 1u;
        uint _1039 = _1033 + 2u;
        uint _1042 = _1033 + 3u;
        half4 _1065 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1033] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1033] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1036] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1036] >> 16u)).x)));
        float2 _1068 = float2(_1065.xy * _633);
        float2 _1074 = float2(_1065.zw * _640);
        half4 _1099 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1039] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1039] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1042] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1042] >> 16u)).x)));
        float2 _1102 = float2(_1099.xy * _669);
        float2 _1109 = float2(_1099.zw * _677);
        float _1113 = (_1109.x + _1109.y) + ((_1102.x + _1102.y) + ((_1074.x + _1074.y) + (_1068.x + _1068.y)));
        float _1114 = spvQuadSwap(_1113, 0u);
        float _1115 = _1113 + _1114;
        float _1116 = spvQuadSwap(_1115, 1u);
        uint _1119 = (_598 + 192u) >> 2u;
        uint _1122 = _1119 + 1u;
        uint _1125 = _1119 + 2u;
        uint _1128 = _1119 + 3u;
        half4 _1151 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1119] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1119] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1122] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1122] >> 16u)).x)));
        float2 _1154 = float2(_1151.xy * _633);
        float2 _1160 = float2(_1151.zw * _640);
        half4 _1185 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1125] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1125] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1128] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1128] >> 16u)).x)));
        float2 _1188 = float2(_1185.xy * _669);
        float2 _1195 = float2(_1185.zw * _677);
        float _1199 = (_1195.x + _1195.y) + ((_1188.x + _1188.y) + ((_1160.x + _1160.y) + (_1154.x + _1154.y)));
        float _1200 = spvQuadSwap(_1199, 0u);
        float _1201 = _1199 + _1200;
        float _1202 = spvQuadSwap(_1201, 1u);
        uint _1205 = (_598 + 224u) >> 2u;
        uint _1208 = _1205 + 1u;
        uint _1211 = _1205 + 2u;
        uint _1214 = _1205 + 3u;
        half4 _1237 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1205] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1205] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1208] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1208] >> 16u)).x)));
        float2 _1240 = float2(_1237.xy * _633);
        float2 _1246 = float2(_1237.zw * _640);
        half4 _1271 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1211] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1211] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1214] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1214] >> 16u)).x)));
        float2 _1274 = float2(_1271.xy * _669);
        float2 _1281 = float2(_1271.zw * _677);
        float _1285 = (_1281.x + _1281.y) + ((_1274.x + _1274.y) + ((_1246.x + _1246.y) + (_1240.x + _1240.y)));
        float _1286 = spvQuadSwap(_1285, 0u);
        float _1287 = _1285 + _1286;
        float _1288 = spvQuadSwap(_1287, 1u);
        uint _1291 = (_598 + 256u) >> 2u;
        uint _1294 = _1291 + 1u;
        uint _1297 = _1291 + 2u;
        uint _1300 = _1291 + 3u;
        half4 _1323 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1291] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1291] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1294] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1294] >> 16u)).x)));
        float2 _1326 = float2(_1323.xy * _633);
        float2 _1332 = float2(_1323.zw * _640);
        half4 _1357 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1297] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1297] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1300] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1300] >> 16u)).x)));
        float2 _1360 = float2(_1357.xy * _669);
        float2 _1367 = float2(_1357.zw * _677);
        float _1371 = (_1367.x + _1367.y) + ((_1360.x + _1360.y) + ((_1332.x + _1332.y) + (_1326.x + _1326.y)));
        float _1372 = spvQuadSwap(_1371, 0u);
        float _1373 = _1371 + _1372;
        float _1374 = spvQuadSwap(_1373, 1u);
        uint _1377 = (_598 + 288u) >> 2u;
        uint _1380 = _1377 + 1u;
        uint _1383 = _1377 + 2u;
        uint _1386 = _1377 + 3u;
        half4 _1409 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1377] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1377] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1380] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1380] >> 16u)).x)));
        float2 _1412 = float2(_1409.xy * _633);
        float2 _1418 = float2(_1409.zw * _640);
        half4 _1443 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1383] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1383] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1386] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1386] >> 16u)).x)));
        float2 _1446 = float2(_1443.xy * _669);
        float2 _1453 = float2(_1443.zw * _677);
        float _1457 = (_1453.x + _1453.y) + ((_1446.x + _1446.y) + ((_1418.x + _1418.y) + (_1412.x + _1412.y)));
        float _1458 = spvQuadSwap(_1457, 0u);
        float _1459 = _1457 + _1458;
        float _1460 = spvQuadSwap(_1459, 1u);
        uint _1463 = (_598 + 320u) >> 2u;
        uint _1466 = _1463 + 1u;
        uint _1469 = _1463 + 2u;
        uint _1472 = _1463 + 3u;
        half4 _1495 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1463] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1463] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1466] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1466] >> 16u)).x)));
        float2 _1498 = float2(_1495.xy * _633);
        float2 _1504 = float2(_1495.zw * _640);
        half4 _1529 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1469] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1469] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1472] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1472] >> 16u)).x)));
        float2 _1532 = float2(_1529.xy * _669);
        float2 _1539 = float2(_1529.zw * _677);
        float _1543 = (_1539.x + _1539.y) + ((_1532.x + _1532.y) + ((_1504.x + _1504.y) + (_1498.x + _1498.y)));
        float _1544 = spvQuadSwap(_1543, 0u);
        float _1545 = _1543 + _1544;
        float _1546 = spvQuadSwap(_1545, 1u);
        uint _1549 = (_598 + 352u) >> 2u;
        uint _1552 = _1549 + 1u;
        uint _1555 = _1549 + 2u;
        uint _1558 = _1549 + 3u;
        half4 _1581 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1549] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1549] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1552] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1552] >> 16u)).x)));
        float2 _1584 = float2(_1581.xy * _633);
        float2 _1590 = float2(_1581.zw * _640);
        half4 _1615 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1555] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1555] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1558] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1558] >> 16u)).x)));
        float2 _1618 = float2(_1615.xy * _669);
        float2 _1625 = float2(_1615.zw * _677);
        float _1629 = (_1625.x + _1625.y) + ((_1618.x + _1618.y) + ((_1590.x + _1590.y) + (_1584.x + _1584.y)));
        float _1630 = spvQuadSwap(_1629, 0u);
        float _1631 = _1629 + _1630;
        float _1632 = spvQuadSwap(_1631, 1u);
        uint _1635 = (_598 + 384u) >> 2u;
        uint _1638 = _1635 + 1u;
        uint _1641 = _1635 + 2u;
        uint _1644 = _1635 + 3u;
        half4 _1667 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1635] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1635] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1638] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1638] >> 16u)).x)));
        float2 _1670 = float2(_1667.xy * _633);
        float2 _1676 = float2(_1667.zw * _640);
        half4 _1701 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1641] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1641] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1644] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1644] >> 16u)).x)));
        float2 _1704 = float2(_1701.xy * _669);
        float2 _1711 = float2(_1701.zw * _677);
        float _1715 = (_1711.x + _1711.y) + ((_1704.x + _1704.y) + ((_1676.x + _1676.y) + (_1670.x + _1670.y)));
        float _1716 = spvQuadSwap(_1715, 0u);
        float _1717 = _1715 + _1716;
        float _1718 = spvQuadSwap(_1717, 1u);
        uint _1721 = (_598 + 416u) >> 2u;
        uint _1724 = _1721 + 1u;
        uint _1727 = _1721 + 2u;
        uint _1730 = _1721 + 3u;
        half4 _1753 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1721] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1721] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1724] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1724] >> 16u)).x)));
        float2 _1756 = float2(_1753.xy * _633);
        float2 _1762 = float2(_1753.zw * _640);
        half4 _1787 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1727] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1727] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1730] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1730] >> 16u)).x)));
        float2 _1790 = float2(_1787.xy * _669);
        float2 _1797 = float2(_1787.zw * _677);
        float _1801 = (_1797.x + _1797.y) + ((_1790.x + _1790.y) + ((_1762.x + _1762.y) + (_1756.x + _1756.y)));
        float _1802 = spvQuadSwap(_1801, 0u);
        float _1803 = _1801 + _1802;
        float _1804 = spvQuadSwap(_1803, 1u);
        uint _1807 = (_598 + 448u) >> 2u;
        uint _1810 = _1807 + 1u;
        uint _1813 = _1807 + 2u;
        uint _1816 = _1807 + 3u;
        half4 _1839 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1807] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1807] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1810] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1810] >> 16u)).x)));
        float2 _1842 = float2(_1839.xy * _633);
        float2 _1848 = float2(_1839.zw * _640);
        half4 _1873 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1813] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1813] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1816] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1816] >> 16u)).x)));
        float2 _1876 = float2(_1873.xy * _669);
        float2 _1883 = float2(_1873.zw * _677);
        float _1887 = (_1883.x + _1883.y) + ((_1876.x + _1876.y) + ((_1848.x + _1848.y) + (_1842.x + _1842.y)));
        float _1888 = spvQuadSwap(_1887, 0u);
        float _1889 = _1887 + _1888;
        float _1890 = spvQuadSwap(_1889, 1u);
        uint _1893 = (_598 + 480u) >> 2u;
        uint _1896 = _1893 + 1u;
        uint _1899 = _1893 + 2u;
        uint _1902 = _1893 + 3u;
        half4 _1925 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1893] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1893] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1896] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1896] >> 16u)).x)));
        float2 _1928 = float2(_1925.xy * _633);
        float2 _1934 = float2(_1925.zw * _640);
        half4 _1959 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1899] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1899] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1902] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1902] >> 16u)).x)));
        float2 _1962 = float2(_1959.xy * _669);
        float2 _1969 = float2(_1959.zw * _677);
        float _1973 = (_1969.x + _1969.y) + ((_1962.x + _1962.y) + ((_1934.x + _1934.y) + (_1928.x + _1928.y)));
        float _1974 = spvQuadSwap(_1973, 0u);
        float _1975 = _1973 + _1974;
        float _1976 = spvQuadSwap(_1975, 1u);
        if (all(_593 == uint2(0u)))
        {
            int4 _2023 = int4(rint((float4(_685 + _686, _771 + _772, _857 + _858, _943 + _944) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2051 = int4(rint((float4(_1029 + _1030, _1115 + _1116, _1201 + _1202, _1287 + _1288) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2079 = int4(rint((float4(_1373 + _1374, _1459 + _1460, _1545 + _1546, _1631 + _1632) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2107 = int4(rint((float4(_1717 + _1718, _1803 + _1804, _1889 + _1890, _1975 + _1976) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2135 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_166 / uint2(2u));
            uint4 _2141 = uint4(uint(_2135.x), uint(_2135.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2152 = ((((16u * _2141.x) + (61472u * _2141.y)) + _2141.z) + (132902464u * _2141.w)) >> 2u;
            ScratchBuffer._m0[_2152] = (((uint(clamp(_2023.x, -128, 127)) & 255u) | ((uint(clamp(_2023.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2023.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2023.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2152 + 1u] = (((uint(clamp(_2051.x, -128, 127)) & 255u) | ((uint(clamp(_2051.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2051.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2051.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2152 + 2u] = (((uint(clamp(_2079.x, -128, 127)) & 255u) | ((uint(clamp(_2079.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2079.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2079.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2152 + 3u] = (((uint(clamp(_2107.x, -128, 127)) & 255u) | ((uint(clamp(_2107.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2107.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2107.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

