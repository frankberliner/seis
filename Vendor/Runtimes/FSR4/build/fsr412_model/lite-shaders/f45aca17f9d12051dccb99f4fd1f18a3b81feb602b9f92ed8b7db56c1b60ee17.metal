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

kernel void fsr4_model_v07_fp8_no_scale_prepass(device type_RWByteAddressBuffer& ScratchBuffer [[buffer(0)]], device type_ByteAddressBuffer& InitializerBuffer [[buffer(1)]], constant type_MLSR_Optimized_Constants& MLSR_Optimized_Constants [[buffer(2)]], texture2d<half> r_history_color [[texture(0)]], texture2d<float> r_velocity [[texture(1)]], texture2d<float> r_input_color [[texture(2)]], texture2d<half> r_recurrent_0 [[texture(3)]], texture2d<float> r_auto_exposure_texture [[texture(4)]], texture2d<half, access::write> rw_reprojected_color [[texture(5)]], sampler g_history_sampler [[sampler(0)]], uint3 gl_WorkGroupID [[threadgroup_position_in_grid]], uint3 gl_LocalInvocationID [[thread_position_in_threadgroup]])
{
    do
    {
        uint _165 = gl_LocalInvocationID.x >> 2u;
        uint2 _175 = uint2(((_165 % 8u) << 1u) | (gl_LocalInvocationID.x & 1u), ((_165 / 8u) << 1u) | ((gl_LocalInvocationID.x & 3u) >> 1u));
        uint2 _183 = _175 + uint2(gl_WorkGroupID.x * 16u, gl_WorkGroupID.y * 16u);
        bool _194;
        if (_183.x < MLSR_Optimized_Constants.width)
        {
            _194 = _183.y >= MLSR_Optimized_Constants.height;
        }
        else
        {
            _194 = true;
        }
        if (_194)
        {
            break;
        }
        float _202 = r_auto_exposure_texture.read(uint2(uint2(0u)), 0u).x / MLSR_Optimized_Constants.preExposure;
        float2 _207 = float2(_183);
        float2 _212 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + (_207 * MLSR_Optimized_Constants.inv_scale)) + MLSR_Optimized_Constants.jitter;
        int2 _214 = int2(floor(_212));
        int _215 = _214.x;
        int _216 = _215 + 1;
        int _217 = _214.y;
        int _218 = _217 + 1;
        uint _219 = uint(_215);
        uint _220 = uint(_217);
        int2 _231 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
        uint _243 = uint(_216);
        uint _257 = uint(_218);
        float _285 = _212.x;
        float _290 = MLSR_Optimized_Constants.scale.x * abs(float(_215) - _285);
        float _293 = exp((_290 * _290) * (-2.2634675502777099609375));
        float _297 = MLSR_Optimized_Constants.scale.x * abs(float(_216) - _285);
        float _300 = exp((_297 * _297) * (-2.2634675502777099609375));
        float _302 = _212.y;
        float _307 = MLSR_Optimized_Constants.scale.y * abs(float(_217) - _302);
        float _310 = exp((_307 * _307) * (-2.2634675502777099609375));
        float _314 = MLSR_Optimized_Constants.scale.y * abs(float(_218) - _302);
        float _317 = exp((_314 * _314) * (-2.2634675502777099609375));
        float _318 = _293 * _310;
        float _319 = _300 * _310;
        float _320 = _293 * _317;
        float _321 = _300 * _317;
        float _327 = precise::max(precise::max(precise::max(_318, _319), _320), _321);
        float3 _336 = ((((precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_219, _220)), int2(0), _231))), 0u).xyz * _202) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _318) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_243, _220)), int2(0), _231))), 0u).xyz * _202) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _319)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_219, _257)), int2(0), _231))), 0u).xyz * _202) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _320)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_243, _257)), int2(0), _231))), 0u).xyz * _202) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _321)) / float3(((_318 + _319) + _320) + _321);
        float4 _340 = float4(_336, _327);
        float _341 = _327 * 0.100000001490116119384765625;
        float2 _347 = r_velocity.read(uint2(_183), 0u).xy * MLSR_Optimized_Constants.mv_scale;
        float2 _366;
        bool _367;
        do
        {
            bool _357;
            if (!any(isnan(_347)))
            {
                _357 = any(isinf(_347));
            }
            else
            {
                _357 = true;
            }
            bool _363;
            if (!_357)
            {
                _363 = any(_347 > float2(1000000.0));
            }
            else
            {
                _363 = true;
            }
            if (_363)
            {
                _366 = float2(0.0);
                _367 = true;
                break;
            }
            _366 = _347;
            _367 = false;
            break;
        } while(false);
        float3 _390;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _390 = _340.xyz;
        }
        else
        {
            _390 = float3(0.0);
        }
        bool _400;
        if (!_367)
        {
            _400 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _400 = false;
        }
        float4 _588;
        float3 _589;
        if (_400)
        {
            float2 _404 = _207 + (float2((abs(_366.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _366.x, (abs(_366.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _366.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _405 = _404 + float2(0.5);
            float _409 = _404.x;
            bool _416;
            if (0.0 <= _409)
            {
                _416 = _409 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _416 = false;
            }
            bool _421;
            if (_416)
            {
                _421 = 0.0 <= _404.y;
            }
            else
            {
                _421 = false;
            }
            bool _428;
            if (_421)
            {
                _428 = _404.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _428 = false;
            }
            float4 _561;
            float3 _562;
            if (_428)
            {
                float2 _431 = floor(_404);
                float2 _432 = _431 + float2(0.5);
                float2 _433 = _405 - _432;
                float2 _434 = _433 * 0.5;
                float2 _438 = _433 * (float2(-0.5) + (_433 * (float2(1.0) - _434)));
                float2 _439 = _433 * _433;
                float2 _440 = _433 * 1.5;
                float2 _447 = _433 * (float2(0.5) + (_433 * (float2(2.0) - _440)));
                float2 _449 = _439 * (float2(-0.5) + _434);
                float2 _450 = (float2(1.0) + (_439 * (float2(-2.5) + _440))) + _447;
                float2 _455 = (_431 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _456 = (_431 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _457 = (_432 + (_447 / _450)) / MLSR_Optimized_Constants.tex_size;
                float _460 = _455.x;
                float _461 = _455.y;
                float _466 = _438.x;
                float _468 = _438.y;
                float _478 = _450.x;
                float _484 = _456.x;
                float _490 = _449.x;
                float _503 = _450.y;
                float _527 = _456.y;
                float _534 = _449.y;
                float3 _555 = (((((((((float3(r_history_color.sample(g_history_sampler, _455, level(0.0)).xyz) * _466) * _468) + ((float3(r_history_color.sample(g_history_sampler, float2(_457.x, _461), level(0.0)).xyz) * _478) * _468)) + ((float3(r_history_color.sample(g_history_sampler, float2(_484, _461), level(0.0)).xyz) * _490) * _468)) + ((float3(r_history_color.sample(g_history_sampler, float2(_460, _457.y), level(0.0)).xyz) * _466) * _503)) + ((float3(r_history_color.sample(g_history_sampler, _457, level(0.0)).xyz) * _478) * _503)) + ((float3(r_history_color.sample(g_history_sampler, float2(_484, _457.y), level(0.0)).xyz) * _490) * _503)) + ((float3(r_history_color.sample(g_history_sampler, float2(_460, _527), level(0.0)).xyz) * _466) * _534)) + ((float3(r_history_color.sample(g_history_sampler, float2(_457.x, _527), level(0.0)).xyz) * _478) * _534)) + ((float3(r_history_color.sample(g_history_sampler, _456, level(0.0)).xyz) * _490) * _534);
                _561 = float4(r_recurrent_0.sample(g_history_sampler, (_405 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _562 = _555;
            }
            else
            {
                _561 = float4(0.0);
                _562 = _390;
            }
            _588 = _561;
            _589 = (_340.xyz * _341) + (precise::max(log(float3(1.0) + (((precise::max((exp(precise::max(_562, float3(0.0)) * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0)) / float3(r_auto_exposure_texture.read(uint2(uint2(1u, 0u)), 0u).x / MLSR_Optimized_Constants.previous_preExposure)) * _202) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * (1.0 - _341));
        }
        else
        {
            _588 = float4(0.0);
            _589 = _390;
        }
        rw_reprojected_color.write(half3(_589).xyzz, uint2(_183));
        float _596 = ((_336.x * 0.2125999927520751953125) + (_336.y * 0.715200006961822509765625)) + (_336.z * 0.072200000286102294921875);
        float _606 = ((_589.x * 0.2125999927520751953125) + (_589.y * 0.715200006961822509765625)) + (_589.z * 0.072200000286102294921875);
        half4 _629 = half4((half(2.0) * half(_596)) - half(1.0), (half(2.0) * half(_606)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_336.z - _596) - (_589.z - _606)), 2.0) + powr(0.635001242160797119140625 * ((_336.x - _596) - (_589.x - _606)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_588.x)) - half(1.0));
        half4 _642 = half4((half(2.0) * half(_588.y)) - half(1.0), (half(2.0) * half(_588.z)) - half(1.0), (half(2.0) * half(_588.w)) - half(1.0), half(0.0));
        uint2 _643 = _175 % uint2(2u);
        uint _648 = (16u * _643.x) + (512u * _643.y);
        uint _649 = _648 >> 2u;
        uint _652 = _649 + 1u;
        uint _655 = _649 + 2u;
        uint _658 = _649 + 3u;
        half4 _681 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_649] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_649] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_652] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_652] >> 16u)).x)));
        half2 _683 = _629.xy;
        float2 _685 = float2(_681.xy * _683);
        half2 _690 = _629.zw;
        float2 _692 = float2(_681.zw * _690);
        half4 _717 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_655] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_655] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_658] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_658] >> 16u)).x)));
        half2 _719 = _642.xy;
        float2 _721 = float2(_717.xy * _719);
        half2 _727 = _642.zw;
        float2 _729 = float2(_717.zw * _727);
        float _733 = (_729.x + _729.y) + ((_721.x + _721.y) + ((_692.x + _692.y) + (_685.x + _685.y)));
        float _734 = spvQuadSwap(_733, 0u);
        float _735 = _733 + _734;
        float _736 = spvQuadSwap(_735, 1u);
        uint _739 = (_648 + 32u) >> 2u;
        uint _742 = _739 + 1u;
        uint _745 = _739 + 2u;
        uint _748 = _739 + 3u;
        half4 _771 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_739] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_739] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_742] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_742] >> 16u)).x)));
        float2 _774 = float2(_771.xy * _683);
        float2 _780 = float2(_771.zw * _690);
        half4 _805 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_745] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_745] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_748] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_748] >> 16u)).x)));
        float2 _808 = float2(_805.xy * _719);
        float2 _815 = float2(_805.zw * _727);
        float _819 = (_815.x + _815.y) + ((_808.x + _808.y) + ((_780.x + _780.y) + (_774.x + _774.y)));
        float _820 = spvQuadSwap(_819, 0u);
        float _821 = _819 + _820;
        float _822 = spvQuadSwap(_821, 1u);
        uint _825 = (_648 + 64u) >> 2u;
        uint _828 = _825 + 1u;
        uint _831 = _825 + 2u;
        uint _834 = _825 + 3u;
        half4 _857 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_825] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_825] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_828] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_828] >> 16u)).x)));
        float2 _860 = float2(_857.xy * _683);
        float2 _866 = float2(_857.zw * _690);
        half4 _891 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_831] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_831] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_834] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_834] >> 16u)).x)));
        float2 _894 = float2(_891.xy * _719);
        float2 _901 = float2(_891.zw * _727);
        float _905 = (_901.x + _901.y) + ((_894.x + _894.y) + ((_866.x + _866.y) + (_860.x + _860.y)));
        float _906 = spvQuadSwap(_905, 0u);
        float _907 = _905 + _906;
        float _908 = spvQuadSwap(_907, 1u);
        uint _911 = (_648 + 96u) >> 2u;
        uint _914 = _911 + 1u;
        uint _917 = _911 + 2u;
        uint _920 = _911 + 3u;
        half4 _943 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_911] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_911] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_914] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_914] >> 16u)).x)));
        float2 _946 = float2(_943.xy * _683);
        float2 _952 = float2(_943.zw * _690);
        half4 _977 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_917] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_917] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_920] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_920] >> 16u)).x)));
        float2 _980 = float2(_977.xy * _719);
        float2 _987 = float2(_977.zw * _727);
        float _991 = (_987.x + _987.y) + ((_980.x + _980.y) + ((_952.x + _952.y) + (_946.x + _946.y)));
        float _992 = spvQuadSwap(_991, 0u);
        float _993 = _991 + _992;
        float _994 = spvQuadSwap(_993, 1u);
        uint _997 = (_648 + 128u) >> 2u;
        uint _1000 = _997 + 1u;
        uint _1003 = _997 + 2u;
        uint _1006 = _997 + 3u;
        half4 _1029 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_997] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_997] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1000] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1000] >> 16u)).x)));
        float2 _1032 = float2(_1029.xy * _683);
        float2 _1038 = float2(_1029.zw * _690);
        half4 _1063 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1003] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1003] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1006] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1006] >> 16u)).x)));
        float2 _1066 = float2(_1063.xy * _719);
        float2 _1073 = float2(_1063.zw * _727);
        float _1077 = (_1073.x + _1073.y) + ((_1066.x + _1066.y) + ((_1038.x + _1038.y) + (_1032.x + _1032.y)));
        float _1078 = spvQuadSwap(_1077, 0u);
        float _1079 = _1077 + _1078;
        float _1080 = spvQuadSwap(_1079, 1u);
        uint _1083 = (_648 + 160u) >> 2u;
        uint _1086 = _1083 + 1u;
        uint _1089 = _1083 + 2u;
        uint _1092 = _1083 + 3u;
        half4 _1115 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1083] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1083] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1086] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1086] >> 16u)).x)));
        float2 _1118 = float2(_1115.xy * _683);
        float2 _1124 = float2(_1115.zw * _690);
        half4 _1149 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1089] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1089] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1092] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1092] >> 16u)).x)));
        float2 _1152 = float2(_1149.xy * _719);
        float2 _1159 = float2(_1149.zw * _727);
        float _1163 = (_1159.x + _1159.y) + ((_1152.x + _1152.y) + ((_1124.x + _1124.y) + (_1118.x + _1118.y)));
        float _1164 = spvQuadSwap(_1163, 0u);
        float _1165 = _1163 + _1164;
        float _1166 = spvQuadSwap(_1165, 1u);
        uint _1169 = (_648 + 192u) >> 2u;
        uint _1172 = _1169 + 1u;
        uint _1175 = _1169 + 2u;
        uint _1178 = _1169 + 3u;
        half4 _1201 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1169] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1169] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1172] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1172] >> 16u)).x)));
        float2 _1204 = float2(_1201.xy * _683);
        float2 _1210 = float2(_1201.zw * _690);
        half4 _1235 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1175] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1175] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1178] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1178] >> 16u)).x)));
        float2 _1238 = float2(_1235.xy * _719);
        float2 _1245 = float2(_1235.zw * _727);
        float _1249 = (_1245.x + _1245.y) + ((_1238.x + _1238.y) + ((_1210.x + _1210.y) + (_1204.x + _1204.y)));
        float _1250 = spvQuadSwap(_1249, 0u);
        float _1251 = _1249 + _1250;
        float _1252 = spvQuadSwap(_1251, 1u);
        uint _1255 = (_648 + 224u) >> 2u;
        uint _1258 = _1255 + 1u;
        uint _1261 = _1255 + 2u;
        uint _1264 = _1255 + 3u;
        half4 _1287 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1255] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1255] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1258] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1258] >> 16u)).x)));
        float2 _1290 = float2(_1287.xy * _683);
        float2 _1296 = float2(_1287.zw * _690);
        half4 _1321 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1261] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1261] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1264] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1264] >> 16u)).x)));
        float2 _1324 = float2(_1321.xy * _719);
        float2 _1331 = float2(_1321.zw * _727);
        float _1335 = (_1331.x + _1331.y) + ((_1324.x + _1324.y) + ((_1296.x + _1296.y) + (_1290.x + _1290.y)));
        float _1336 = spvQuadSwap(_1335, 0u);
        float _1337 = _1335 + _1336;
        float _1338 = spvQuadSwap(_1337, 1u);
        uint _1341 = (_648 + 256u) >> 2u;
        uint _1344 = _1341 + 1u;
        uint _1347 = _1341 + 2u;
        uint _1350 = _1341 + 3u;
        half4 _1373 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1341] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1341] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1344] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1344] >> 16u)).x)));
        float2 _1376 = float2(_1373.xy * _683);
        float2 _1382 = float2(_1373.zw * _690);
        half4 _1407 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1347] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1347] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1350] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1350] >> 16u)).x)));
        float2 _1410 = float2(_1407.xy * _719);
        float2 _1417 = float2(_1407.zw * _727);
        float _1421 = (_1417.x + _1417.y) + ((_1410.x + _1410.y) + ((_1382.x + _1382.y) + (_1376.x + _1376.y)));
        float _1422 = spvQuadSwap(_1421, 0u);
        float _1423 = _1421 + _1422;
        float _1424 = spvQuadSwap(_1423, 1u);
        uint _1427 = (_648 + 288u) >> 2u;
        uint _1430 = _1427 + 1u;
        uint _1433 = _1427 + 2u;
        uint _1436 = _1427 + 3u;
        half4 _1459 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1427] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1427] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1430] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1430] >> 16u)).x)));
        float2 _1462 = float2(_1459.xy * _683);
        float2 _1468 = float2(_1459.zw * _690);
        half4 _1493 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1433] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1433] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1436] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1436] >> 16u)).x)));
        float2 _1496 = float2(_1493.xy * _719);
        float2 _1503 = float2(_1493.zw * _727);
        float _1507 = (_1503.x + _1503.y) + ((_1496.x + _1496.y) + ((_1468.x + _1468.y) + (_1462.x + _1462.y)));
        float _1508 = spvQuadSwap(_1507, 0u);
        float _1509 = _1507 + _1508;
        float _1510 = spvQuadSwap(_1509, 1u);
        uint _1513 = (_648 + 320u) >> 2u;
        uint _1516 = _1513 + 1u;
        uint _1519 = _1513 + 2u;
        uint _1522 = _1513 + 3u;
        half4 _1545 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1513] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1513] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1516] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1516] >> 16u)).x)));
        float2 _1548 = float2(_1545.xy * _683);
        float2 _1554 = float2(_1545.zw * _690);
        half4 _1579 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1519] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1519] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1522] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1522] >> 16u)).x)));
        float2 _1582 = float2(_1579.xy * _719);
        float2 _1589 = float2(_1579.zw * _727);
        float _1593 = (_1589.x + _1589.y) + ((_1582.x + _1582.y) + ((_1554.x + _1554.y) + (_1548.x + _1548.y)));
        float _1594 = spvQuadSwap(_1593, 0u);
        float _1595 = _1593 + _1594;
        float _1596 = spvQuadSwap(_1595, 1u);
        uint _1599 = (_648 + 352u) >> 2u;
        uint _1602 = _1599 + 1u;
        uint _1605 = _1599 + 2u;
        uint _1608 = _1599 + 3u;
        half4 _1631 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1599] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1599] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1602] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1602] >> 16u)).x)));
        float2 _1634 = float2(_1631.xy * _683);
        float2 _1640 = float2(_1631.zw * _690);
        half4 _1665 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1605] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1605] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1608] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1608] >> 16u)).x)));
        float2 _1668 = float2(_1665.xy * _719);
        float2 _1675 = float2(_1665.zw * _727);
        float _1679 = (_1675.x + _1675.y) + ((_1668.x + _1668.y) + ((_1640.x + _1640.y) + (_1634.x + _1634.y)));
        float _1680 = spvQuadSwap(_1679, 0u);
        float _1681 = _1679 + _1680;
        float _1682 = spvQuadSwap(_1681, 1u);
        uint _1685 = (_648 + 384u) >> 2u;
        uint _1688 = _1685 + 1u;
        uint _1691 = _1685 + 2u;
        uint _1694 = _1685 + 3u;
        half4 _1717 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1685] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1685] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1688] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1688] >> 16u)).x)));
        float2 _1720 = float2(_1717.xy * _683);
        float2 _1726 = float2(_1717.zw * _690);
        half4 _1751 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1691] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1691] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1694] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1694] >> 16u)).x)));
        float2 _1754 = float2(_1751.xy * _719);
        float2 _1761 = float2(_1751.zw * _727);
        float _1765 = (_1761.x + _1761.y) + ((_1754.x + _1754.y) + ((_1726.x + _1726.y) + (_1720.x + _1720.y)));
        float _1766 = spvQuadSwap(_1765, 0u);
        float _1767 = _1765 + _1766;
        float _1768 = spvQuadSwap(_1767, 1u);
        uint _1771 = (_648 + 416u) >> 2u;
        uint _1774 = _1771 + 1u;
        uint _1777 = _1771 + 2u;
        uint _1780 = _1771 + 3u;
        half4 _1803 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1771] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1771] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1774] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1774] >> 16u)).x)));
        float2 _1806 = float2(_1803.xy * _683);
        float2 _1812 = float2(_1803.zw * _690);
        half4 _1837 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1777] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1777] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1780] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1780] >> 16u)).x)));
        float2 _1840 = float2(_1837.xy * _719);
        float2 _1847 = float2(_1837.zw * _727);
        float _1851 = (_1847.x + _1847.y) + ((_1840.x + _1840.y) + ((_1812.x + _1812.y) + (_1806.x + _1806.y)));
        float _1852 = spvQuadSwap(_1851, 0u);
        float _1853 = _1851 + _1852;
        float _1854 = spvQuadSwap(_1853, 1u);
        uint _1857 = (_648 + 448u) >> 2u;
        uint _1860 = _1857 + 1u;
        uint _1863 = _1857 + 2u;
        uint _1866 = _1857 + 3u;
        half4 _1889 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1857] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1857] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1860] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1860] >> 16u)).x)));
        float2 _1892 = float2(_1889.xy * _683);
        float2 _1898 = float2(_1889.zw * _690);
        half4 _1923 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1863] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1863] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1866] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1866] >> 16u)).x)));
        float2 _1926 = float2(_1923.xy * _719);
        float2 _1933 = float2(_1923.zw * _727);
        float _1937 = (_1933.x + _1933.y) + ((_1926.x + _1926.y) + ((_1898.x + _1898.y) + (_1892.x + _1892.y)));
        float _1938 = spvQuadSwap(_1937, 0u);
        float _1939 = _1937 + _1938;
        float _1940 = spvQuadSwap(_1939, 1u);
        uint _1943 = (_648 + 480u) >> 2u;
        uint _1946 = _1943 + 1u;
        uint _1949 = _1943 + 2u;
        uint _1952 = _1943 + 3u;
        half4 _1975 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1943] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1943] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1946] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1946] >> 16u)).x)));
        float2 _1978 = float2(_1975.xy * _683);
        float2 _1984 = float2(_1975.zw * _690);
        half4 _2009 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1949] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1949] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1952] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1952] >> 16u)).x)));
        float2 _2012 = float2(_2009.xy * _719);
        float2 _2019 = float2(_2009.zw * _727);
        float _2023 = (_2019.x + _2019.y) + ((_2012.x + _2012.y) + ((_1984.x + _1984.y) + (_1978.x + _1978.y)));
        float _2024 = spvQuadSwap(_2023, 0u);
        float _2025 = _2023 + _2024;
        float _2026 = spvQuadSwap(_2025, 1u);
        if (all(_643 == uint2(0u)))
        {
            int4 _2073 = int4(rint((float4(_735 + _736, _821 + _822, _907 + _908, _993 + _994) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2101 = int4(rint((float4(_1079 + _1080, _1165 + _1166, _1251 + _1252, _1337 + _1338) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2129 = int4(rint((float4(_1423 + _1424, _1509 + _1510, _1595 + _1596, _1681 + _1682) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2157 = int4(rint((float4(_1767 + _1768, _1853 + _1854, _1939 + _1940, _2025 + _2026) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2185 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_175 / uint2(2u));
            uint4 _2191 = uint4(uint(_2185.x), uint(_2185.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2202 = ((((16u * _2191.x) + (61472u * _2191.y)) + _2191.z) + (132902464u * _2191.w)) >> 2u;
            ScratchBuffer._m0[_2202] = (((uint(clamp(_2073.x, -128, 127)) & 255u) | ((uint(clamp(_2073.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2073.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2073.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2202 + 1u] = (((uint(clamp(_2101.x, -128, 127)) & 255u) | ((uint(clamp(_2101.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2101.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2101.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2202 + 2u] = (((uint(clamp(_2129.x, -128, 127)) & 255u) | ((uint(clamp(_2129.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2129.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2129.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2202 + 3u] = (((uint(clamp(_2157.x, -128, 127)) & 255u) | ((uint(clamp(_2157.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2157.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2157.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

