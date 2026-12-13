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

kernel void fsr4_model_v07_fp8_no_scale_prepass(device type_RWByteAddressBuffer& ScratchBuffer [[buffer(0)]], device type_ByteAddressBuffer& InitializerBuffer [[buffer(1)]], constant type_MLSR_Optimized_Constants& MLSR_Optimized_Constants [[buffer(2)]], texture2d<half> r_history_color [[texture(0)]], texture2d<float> r_velocity [[texture(1)]], texture2d<float> r_input_color [[texture(2)]], texture2d<half> r_recurrent_0 [[texture(3)]], texture2d<float> r_input_exposure [[texture(4)]], texture2d<float> r_auto_exposure_texture [[texture(5)]], texture2d<half, access::write> rw_reprojected_color [[texture(6)]], sampler g_history_sampler [[sampler(0)]], uint3 gl_WorkGroupID [[threadgroup_position_in_grid]], uint3 gl_LocalInvocationID [[thread_position_in_threadgroup]])
{
    do
    {
        uint _167 = gl_LocalInvocationID.x >> 2u;
        uint2 _177 = uint2(((_167 % 8u) << 1u) | (gl_LocalInvocationID.x & 1u), ((_167 / 8u) << 1u) | ((gl_LocalInvocationID.x & 3u) >> 1u));
        uint2 _185 = _177 + uint2(gl_WorkGroupID.x * 16u, gl_WorkGroupID.y * 16u);
        bool _196;
        if (_185.x < MLSR_Optimized_Constants.width)
        {
            _196 = _185.y >= MLSR_Optimized_Constants.height;
        }
        else
        {
            _196 = true;
        }
        if (_196)
        {
            break;
        }
        float _209;
        if (r_input_exposure.read(uint2(uint2(0u)), 0u).x == 0.0)
        {
            _209 = 1.0;
        }
        else
        {
            _209 = r_input_exposure.read(uint2(uint2(0u)), 0u).x;
        }
        float _212 = _209 / MLSR_Optimized_Constants.preExposure;
        float2 _217 = float2(_185);
        float2 _222 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + (_217 * MLSR_Optimized_Constants.inv_scale)) + MLSR_Optimized_Constants.jitter;
        int2 _224 = int2(floor(_222));
        int _225 = _224.x;
        int _226 = _225 + 1;
        int _227 = _224.y;
        int _228 = _227 + 1;
        uint _229 = uint(_225);
        uint _230 = uint(_227);
        int2 _241 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
        uint _253 = uint(_226);
        uint _267 = uint(_228);
        float _295 = _222.x;
        float _300 = MLSR_Optimized_Constants.scale.x * abs(float(_225) - _295);
        float _303 = exp((_300 * _300) * (-2.2634675502777099609375));
        float _307 = MLSR_Optimized_Constants.scale.x * abs(float(_226) - _295);
        float _310 = exp((_307 * _307) * (-2.2634675502777099609375));
        float _312 = _222.y;
        float _317 = MLSR_Optimized_Constants.scale.y * abs(float(_227) - _312);
        float _320 = exp((_317 * _317) * (-2.2634675502777099609375));
        float _324 = MLSR_Optimized_Constants.scale.y * abs(float(_228) - _312);
        float _327 = exp((_324 * _324) * (-2.2634675502777099609375));
        float _328 = _303 * _320;
        float _329 = _310 * _320;
        float _330 = _303 * _327;
        float _331 = _310 * _327;
        float _337 = precise::max(precise::max(precise::max(_328, _329), _330), _331);
        float3 _346 = ((((precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_229, _230)), int2(0), _241))), 0u).xyz * _212) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _328) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_253, _230)), int2(0), _241))), 0u).xyz * _212) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _329)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_229, _267)), int2(0), _241))), 0u).xyz * _212) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _330)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_253, _267)), int2(0), _241))), 0u).xyz * _212) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _331)) / float3(((_328 + _329) + _330) + _331);
        float _347 = _346.x;
        float _349 = _346.z;
        float4 _350 = float4(_347, _346.y, _349, _337);
        float _351 = _337 * 0.100000001490116119384765625;
        float2 _360 = (r_velocity.read(uint2(_185), 0u).xy * MLSR_Optimized_Constants.mv_scale) - MLSR_Optimized_Constants.fMotionVectorJitterCancellation;
        float2 _379;
        bool _380;
        do
        {
            bool _370;
            if (!any(isnan(_360)))
            {
                _370 = any(isinf(_360));
            }
            else
            {
                _370 = true;
            }
            bool _376;
            if (!_370)
            {
                _376 = any(_360 > float2(1000000.0));
            }
            else
            {
                _376 = true;
            }
            if (_376)
            {
                _379 = float2(0.0);
                _380 = true;
                break;
            }
            _379 = _360;
            _380 = false;
            break;
        } while(false);
        float3 _403;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _403 = _350.xyz;
        }
        else
        {
            _403 = float3(0.0);
        }
        bool _413;
        if (!_380)
        {
            _413 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _413 = false;
        }
        float4 _601;
        float3 _602;
        if (_413)
        {
            float2 _417 = _217 + (float2((abs(_379.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _379.x, (abs(_379.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _379.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _418 = _417 + float2(0.5);
            float _422 = _417.x;
            bool _429;
            if (0.0 <= _422)
            {
                _429 = _422 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _429 = false;
            }
            bool _434;
            if (_429)
            {
                _434 = 0.0 <= _417.y;
            }
            else
            {
                _434 = false;
            }
            bool _441;
            if (_434)
            {
                _441 = _417.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _441 = false;
            }
            float4 _574;
            float3 _575;
            if (_441)
            {
                float2 _444 = floor(_417);
                float2 _445 = _444 + float2(0.5);
                float2 _446 = _418 - _445;
                float2 _447 = _446 * 0.5;
                float2 _451 = _446 * (float2(-0.5) + (_446 * (float2(1.0) - _447)));
                float2 _452 = _446 * _446;
                float2 _453 = _446 * 1.5;
                float2 _460 = _446 * (float2(0.5) + (_446 * (float2(2.0) - _453)));
                float2 _462 = _452 * (float2(-0.5) + _447);
                float2 _463 = (float2(1.0) + (_452 * (float2(-2.5) + _453))) + _460;
                float2 _468 = (_444 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _469 = (_444 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _470 = (_445 + (_460 / _463)) / MLSR_Optimized_Constants.tex_size;
                float _473 = _468.x;
                float _474 = _468.y;
                float _479 = _451.x;
                float _481 = _451.y;
                float _491 = _463.x;
                float _497 = _469.x;
                float _503 = _462.x;
                float _516 = _463.y;
                float _540 = _469.y;
                float _547 = _462.y;
                float3 _568 = (((((((((float3(r_history_color.sample(g_history_sampler, _468, level(0.0)).xyz) * _479) * _481) + ((float3(r_history_color.sample(g_history_sampler, float2(_470.x, _474), level(0.0)).xyz) * _491) * _481)) + ((float3(r_history_color.sample(g_history_sampler, float2(_497, _474), level(0.0)).xyz) * _503) * _481)) + ((float3(r_history_color.sample(g_history_sampler, float2(_473, _470.y), level(0.0)).xyz) * _479) * _516)) + ((float3(r_history_color.sample(g_history_sampler, _470, level(0.0)).xyz) * _491) * _516)) + ((float3(r_history_color.sample(g_history_sampler, float2(_497, _470.y), level(0.0)).xyz) * _503) * _516)) + ((float3(r_history_color.sample(g_history_sampler, float2(_473, _540), level(0.0)).xyz) * _479) * _547)) + ((float3(r_history_color.sample(g_history_sampler, float2(_470.x, _540), level(0.0)).xyz) * _491) * _547)) + ((float3(r_history_color.sample(g_history_sampler, _469, level(0.0)).xyz) * _503) * _547);
                _574 = float4(r_recurrent_0.sample(g_history_sampler, (_418 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _575 = _568;
            }
            else
            {
                _574 = float4(0.0);
                _575 = _403;
            }
            _601 = _574;
            _602 = (_350.xyz * _351) + (precise::max(log(float3(1.0) + (((precise::max((exp(precise::max(_575, float3(0.0)) * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0)) / float3(r_auto_exposure_texture.read(uint2(uint2(1u, 0u)), 0u).x / MLSR_Optimized_Constants.previous_preExposure)) * _212) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * (1.0 - _351));
        }
        else
        {
            _601 = float4(0.0);
            _602 = _403;
        }
        rw_reprojected_color.write(half3(_602).xyzz, uint2(_185));
        float _609 = ((_347 * 0.2125999927520751953125) + (_346.y * 0.715200006961822509765625)) + (_349 * 0.072200000286102294921875);
        float _619 = ((_602.x * 0.2125999927520751953125) + (_602.y * 0.715200006961822509765625)) + (_602.z * 0.072200000286102294921875);
        half4 _642 = half4((half(2.0) * half(_609)) - half(1.0), (half(2.0) * half(_619)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_349 - _609) - (_602.z - _619)), 2.0) + powr(0.635001242160797119140625 * ((_347 - _609) - (_602.x - _619)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_601.x)) - half(1.0));
        half4 _655 = half4((half(2.0) * half(_601.y)) - half(1.0), (half(2.0) * half(_601.z)) - half(1.0), (half(2.0) * half(_601.w)) - half(1.0), half(0.0));
        uint2 _656 = _177 % uint2(2u);
        uint _661 = (16u * _656.x) + (512u * _656.y);
        uint _662 = _661 >> 2u;
        uint _665 = _662 + 1u;
        uint _668 = _662 + 2u;
        uint _671 = _662 + 3u;
        half4 _694 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_662] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_662] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_665] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_665] >> 16u)).x)));
        half2 _696 = _642.xy;
        float2 _698 = float2(_694.xy * _696);
        half2 _703 = _642.zw;
        float2 _705 = float2(_694.zw * _703);
        half4 _730 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_668] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_668] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_671] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_671] >> 16u)).x)));
        half2 _732 = _655.xy;
        float2 _734 = float2(_730.xy * _732);
        half2 _740 = _655.zw;
        float2 _742 = float2(_730.zw * _740);
        float _746 = (_742.x + _742.y) + ((_734.x + _734.y) + ((_705.x + _705.y) + (_698.x + _698.y)));
        float _747 = spvQuadSwap(_746, 0u);
        float _748 = _746 + _747;
        float _749 = spvQuadSwap(_748, 1u);
        uint _752 = (_661 + 32u) >> 2u;
        uint _755 = _752 + 1u;
        uint _758 = _752 + 2u;
        uint _761 = _752 + 3u;
        half4 _784 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_752] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_752] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_755] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_755] >> 16u)).x)));
        float2 _787 = float2(_784.xy * _696);
        float2 _793 = float2(_784.zw * _703);
        half4 _818 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_758] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_758] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_761] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_761] >> 16u)).x)));
        float2 _821 = float2(_818.xy * _732);
        float2 _828 = float2(_818.zw * _740);
        float _832 = (_828.x + _828.y) + ((_821.x + _821.y) + ((_793.x + _793.y) + (_787.x + _787.y)));
        float _833 = spvQuadSwap(_832, 0u);
        float _834 = _832 + _833;
        float _835 = spvQuadSwap(_834, 1u);
        uint _838 = (_661 + 64u) >> 2u;
        uint _841 = _838 + 1u;
        uint _844 = _838 + 2u;
        uint _847 = _838 + 3u;
        half4 _870 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_838] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_838] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_841] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_841] >> 16u)).x)));
        float2 _873 = float2(_870.xy * _696);
        float2 _879 = float2(_870.zw * _703);
        half4 _904 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_844] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_844] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_847] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_847] >> 16u)).x)));
        float2 _907 = float2(_904.xy * _732);
        float2 _914 = float2(_904.zw * _740);
        float _918 = (_914.x + _914.y) + ((_907.x + _907.y) + ((_879.x + _879.y) + (_873.x + _873.y)));
        float _919 = spvQuadSwap(_918, 0u);
        float _920 = _918 + _919;
        float _921 = spvQuadSwap(_920, 1u);
        uint _924 = (_661 + 96u) >> 2u;
        uint _927 = _924 + 1u;
        uint _930 = _924 + 2u;
        uint _933 = _924 + 3u;
        half4 _956 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_924] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_924] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_927] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_927] >> 16u)).x)));
        float2 _959 = float2(_956.xy * _696);
        float2 _965 = float2(_956.zw * _703);
        half4 _990 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_930] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_930] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_933] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_933] >> 16u)).x)));
        float2 _993 = float2(_990.xy * _732);
        float2 _1000 = float2(_990.zw * _740);
        float _1004 = (_1000.x + _1000.y) + ((_993.x + _993.y) + ((_965.x + _965.y) + (_959.x + _959.y)));
        float _1005 = spvQuadSwap(_1004, 0u);
        float _1006 = _1004 + _1005;
        float _1007 = spvQuadSwap(_1006, 1u);
        uint _1010 = (_661 + 128u) >> 2u;
        uint _1013 = _1010 + 1u;
        uint _1016 = _1010 + 2u;
        uint _1019 = _1010 + 3u;
        half4 _1042 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1010] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1010] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1013] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1013] >> 16u)).x)));
        float2 _1045 = float2(_1042.xy * _696);
        float2 _1051 = float2(_1042.zw * _703);
        half4 _1076 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1016] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1016] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1019] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1019] >> 16u)).x)));
        float2 _1079 = float2(_1076.xy * _732);
        float2 _1086 = float2(_1076.zw * _740);
        float _1090 = (_1086.x + _1086.y) + ((_1079.x + _1079.y) + ((_1051.x + _1051.y) + (_1045.x + _1045.y)));
        float _1091 = spvQuadSwap(_1090, 0u);
        float _1092 = _1090 + _1091;
        float _1093 = spvQuadSwap(_1092, 1u);
        uint _1096 = (_661 + 160u) >> 2u;
        uint _1099 = _1096 + 1u;
        uint _1102 = _1096 + 2u;
        uint _1105 = _1096 + 3u;
        half4 _1128 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1096] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1096] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1099] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1099] >> 16u)).x)));
        float2 _1131 = float2(_1128.xy * _696);
        float2 _1137 = float2(_1128.zw * _703);
        half4 _1162 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1102] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1102] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1105] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1105] >> 16u)).x)));
        float2 _1165 = float2(_1162.xy * _732);
        float2 _1172 = float2(_1162.zw * _740);
        float _1176 = (_1172.x + _1172.y) + ((_1165.x + _1165.y) + ((_1137.x + _1137.y) + (_1131.x + _1131.y)));
        float _1177 = spvQuadSwap(_1176, 0u);
        float _1178 = _1176 + _1177;
        float _1179 = spvQuadSwap(_1178, 1u);
        uint _1182 = (_661 + 192u) >> 2u;
        uint _1185 = _1182 + 1u;
        uint _1188 = _1182 + 2u;
        uint _1191 = _1182 + 3u;
        half4 _1214 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1182] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1182] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1185] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1185] >> 16u)).x)));
        float2 _1217 = float2(_1214.xy * _696);
        float2 _1223 = float2(_1214.zw * _703);
        half4 _1248 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1188] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1188] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1191] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1191] >> 16u)).x)));
        float2 _1251 = float2(_1248.xy * _732);
        float2 _1258 = float2(_1248.zw * _740);
        float _1262 = (_1258.x + _1258.y) + ((_1251.x + _1251.y) + ((_1223.x + _1223.y) + (_1217.x + _1217.y)));
        float _1263 = spvQuadSwap(_1262, 0u);
        float _1264 = _1262 + _1263;
        float _1265 = spvQuadSwap(_1264, 1u);
        uint _1268 = (_661 + 224u) >> 2u;
        uint _1271 = _1268 + 1u;
        uint _1274 = _1268 + 2u;
        uint _1277 = _1268 + 3u;
        half4 _1300 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1268] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1268] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1271] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1271] >> 16u)).x)));
        float2 _1303 = float2(_1300.xy * _696);
        float2 _1309 = float2(_1300.zw * _703);
        half4 _1334 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1274] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1274] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1277] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1277] >> 16u)).x)));
        float2 _1337 = float2(_1334.xy * _732);
        float2 _1344 = float2(_1334.zw * _740);
        float _1348 = (_1344.x + _1344.y) + ((_1337.x + _1337.y) + ((_1309.x + _1309.y) + (_1303.x + _1303.y)));
        float _1349 = spvQuadSwap(_1348, 0u);
        float _1350 = _1348 + _1349;
        float _1351 = spvQuadSwap(_1350, 1u);
        uint _1354 = (_661 + 256u) >> 2u;
        uint _1357 = _1354 + 1u;
        uint _1360 = _1354 + 2u;
        uint _1363 = _1354 + 3u;
        half4 _1386 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1354] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1354] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1357] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1357] >> 16u)).x)));
        float2 _1389 = float2(_1386.xy * _696);
        float2 _1395 = float2(_1386.zw * _703);
        half4 _1420 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1360] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1360] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1363] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1363] >> 16u)).x)));
        float2 _1423 = float2(_1420.xy * _732);
        float2 _1430 = float2(_1420.zw * _740);
        float _1434 = (_1430.x + _1430.y) + ((_1423.x + _1423.y) + ((_1395.x + _1395.y) + (_1389.x + _1389.y)));
        float _1435 = spvQuadSwap(_1434, 0u);
        float _1436 = _1434 + _1435;
        float _1437 = spvQuadSwap(_1436, 1u);
        uint _1440 = (_661 + 288u) >> 2u;
        uint _1443 = _1440 + 1u;
        uint _1446 = _1440 + 2u;
        uint _1449 = _1440 + 3u;
        half4 _1472 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1440] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1440] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1443] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1443] >> 16u)).x)));
        float2 _1475 = float2(_1472.xy * _696);
        float2 _1481 = float2(_1472.zw * _703);
        half4 _1506 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1446] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1446] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1449] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1449] >> 16u)).x)));
        float2 _1509 = float2(_1506.xy * _732);
        float2 _1516 = float2(_1506.zw * _740);
        float _1520 = (_1516.x + _1516.y) + ((_1509.x + _1509.y) + ((_1481.x + _1481.y) + (_1475.x + _1475.y)));
        float _1521 = spvQuadSwap(_1520, 0u);
        float _1522 = _1520 + _1521;
        float _1523 = spvQuadSwap(_1522, 1u);
        uint _1526 = (_661 + 320u) >> 2u;
        uint _1529 = _1526 + 1u;
        uint _1532 = _1526 + 2u;
        uint _1535 = _1526 + 3u;
        half4 _1558 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1526] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1526] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1529] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1529] >> 16u)).x)));
        float2 _1561 = float2(_1558.xy * _696);
        float2 _1567 = float2(_1558.zw * _703);
        half4 _1592 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1532] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1532] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1535] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1535] >> 16u)).x)));
        float2 _1595 = float2(_1592.xy * _732);
        float2 _1602 = float2(_1592.zw * _740);
        float _1606 = (_1602.x + _1602.y) + ((_1595.x + _1595.y) + ((_1567.x + _1567.y) + (_1561.x + _1561.y)));
        float _1607 = spvQuadSwap(_1606, 0u);
        float _1608 = _1606 + _1607;
        float _1609 = spvQuadSwap(_1608, 1u);
        uint _1612 = (_661 + 352u) >> 2u;
        uint _1615 = _1612 + 1u;
        uint _1618 = _1612 + 2u;
        uint _1621 = _1612 + 3u;
        half4 _1644 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1612] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1612] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1615] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1615] >> 16u)).x)));
        float2 _1647 = float2(_1644.xy * _696);
        float2 _1653 = float2(_1644.zw * _703);
        half4 _1678 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1618] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1618] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1621] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1621] >> 16u)).x)));
        float2 _1681 = float2(_1678.xy * _732);
        float2 _1688 = float2(_1678.zw * _740);
        float _1692 = (_1688.x + _1688.y) + ((_1681.x + _1681.y) + ((_1653.x + _1653.y) + (_1647.x + _1647.y)));
        float _1693 = spvQuadSwap(_1692, 0u);
        float _1694 = _1692 + _1693;
        float _1695 = spvQuadSwap(_1694, 1u);
        uint _1698 = (_661 + 384u) >> 2u;
        uint _1701 = _1698 + 1u;
        uint _1704 = _1698 + 2u;
        uint _1707 = _1698 + 3u;
        half4 _1730 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1698] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1698] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1701] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1701] >> 16u)).x)));
        float2 _1733 = float2(_1730.xy * _696);
        float2 _1739 = float2(_1730.zw * _703);
        half4 _1764 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1704] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1704] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1707] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1707] >> 16u)).x)));
        float2 _1767 = float2(_1764.xy * _732);
        float2 _1774 = float2(_1764.zw * _740);
        float _1778 = (_1774.x + _1774.y) + ((_1767.x + _1767.y) + ((_1739.x + _1739.y) + (_1733.x + _1733.y)));
        float _1779 = spvQuadSwap(_1778, 0u);
        float _1780 = _1778 + _1779;
        float _1781 = spvQuadSwap(_1780, 1u);
        uint _1784 = (_661 + 416u) >> 2u;
        uint _1787 = _1784 + 1u;
        uint _1790 = _1784 + 2u;
        uint _1793 = _1784 + 3u;
        half4 _1816 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1784] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1784] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1787] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1787] >> 16u)).x)));
        float2 _1819 = float2(_1816.xy * _696);
        float2 _1825 = float2(_1816.zw * _703);
        half4 _1850 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1790] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1790] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1793] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1793] >> 16u)).x)));
        float2 _1853 = float2(_1850.xy * _732);
        float2 _1860 = float2(_1850.zw * _740);
        float _1864 = (_1860.x + _1860.y) + ((_1853.x + _1853.y) + ((_1825.x + _1825.y) + (_1819.x + _1819.y)));
        float _1865 = spvQuadSwap(_1864, 0u);
        float _1866 = _1864 + _1865;
        float _1867 = spvQuadSwap(_1866, 1u);
        uint _1870 = (_661 + 448u) >> 2u;
        uint _1873 = _1870 + 1u;
        uint _1876 = _1870 + 2u;
        uint _1879 = _1870 + 3u;
        half4 _1902 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1870] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1870] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1873] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1873] >> 16u)).x)));
        float2 _1905 = float2(_1902.xy * _696);
        float2 _1911 = float2(_1902.zw * _703);
        half4 _1936 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1876] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1876] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1879] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1879] >> 16u)).x)));
        float2 _1939 = float2(_1936.xy * _732);
        float2 _1946 = float2(_1936.zw * _740);
        float _1950 = (_1946.x + _1946.y) + ((_1939.x + _1939.y) + ((_1911.x + _1911.y) + (_1905.x + _1905.y)));
        float _1951 = spvQuadSwap(_1950, 0u);
        float _1952 = _1950 + _1951;
        float _1953 = spvQuadSwap(_1952, 1u);
        uint _1956 = (_661 + 480u) >> 2u;
        uint _1959 = _1956 + 1u;
        uint _1962 = _1956 + 2u;
        uint _1965 = _1956 + 3u;
        half4 _1988 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1956] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1956] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1959] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1959] >> 16u)).x)));
        float2 _1991 = float2(_1988.xy * _696);
        float2 _1997 = float2(_1988.zw * _703);
        half4 _2022 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1962] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1962] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1965] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1965] >> 16u)).x)));
        float2 _2025 = float2(_2022.xy * _732);
        float2 _2032 = float2(_2022.zw * _740);
        float _2036 = (_2032.x + _2032.y) + ((_2025.x + _2025.y) + ((_1997.x + _1997.y) + (_1991.x + _1991.y)));
        float _2037 = spvQuadSwap(_2036, 0u);
        float _2038 = _2036 + _2037;
        float _2039 = spvQuadSwap(_2038, 1u);
        if (all(_656 == uint2(0u)))
        {
            int4 _2086 = int4(rint((float4(_748 + _749, _834 + _835, _920 + _921, _1006 + _1007) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2114 = int4(rint((float4(_1092 + _1093, _1178 + _1179, _1264 + _1265, _1350 + _1351) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2142 = int4(rint((float4(_1436 + _1437, _1522 + _1523, _1608 + _1609, _1694 + _1695) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2170 = int4(rint((float4(_1780 + _1781, _1866 + _1867, _1952 + _1953, _2038 + _2039) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2198 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_177 / uint2(2u));
            uint4 _2204 = uint4(uint(_2198.x), uint(_2198.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2215 = ((((16u * _2204.x) + (61472u * _2204.y)) + _2204.z) + (132902464u * _2204.w)) >> 2u;
            ScratchBuffer._m0[_2215] = (((uint(clamp(_2086.x, -128, 127)) & 255u) | ((uint(clamp(_2086.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2086.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2086.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2215 + 1u] = (((uint(clamp(_2114.x, -128, 127)) & 255u) | ((uint(clamp(_2114.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2114.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2114.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2215 + 2u] = (((uint(clamp(_2142.x, -128, 127)) & 255u) | ((uint(clamp(_2142.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2142.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2142.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2215 + 3u] = (((uint(clamp(_2170.x, -128, 127)) & 255u) | ((uint(clamp(_2170.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2170.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2170.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

