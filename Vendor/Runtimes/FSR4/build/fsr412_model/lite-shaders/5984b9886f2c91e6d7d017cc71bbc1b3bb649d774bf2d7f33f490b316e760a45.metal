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

kernel void fsr4_model_v07_fp8_no_scale_prepass(device type_RWByteAddressBuffer& ScratchBuffer [[buffer(0)]], device type_ByteAddressBuffer& InitializerBuffer [[buffer(1)]], constant type_MLSR_Optimized_Constants& MLSR_Optimized_Constants [[buffer(2)]], texture2d<half> r_history_color [[texture(0)]], texture2d<float> r_velocity [[texture(1)]], texture2d<float> r_depth [[texture(2)]], texture2d<float> r_input_color [[texture(3)]], texture2d<half> r_recurrent_0 [[texture(4)]], texture2d<half, access::write> rw_reprojected_color [[texture(5)]], sampler g_history_sampler [[sampler(0)]], uint3 gl_WorkGroupID [[threadgroup_position_in_grid]], uint3 gl_LocalInvocationID [[thread_position_in_threadgroup]])
{
    do
    {
        uint _188 = gl_LocalInvocationID.x >> 2u;
        uint2 _198 = uint2(((_188 % 8u) << 1u) | (gl_LocalInvocationID.x & 1u), ((_188 / 8u) << 1u) | ((gl_LocalInvocationID.x & 3u) >> 1u));
        uint2 _206 = _198 + uint2(gl_WorkGroupID.x * 16u, gl_WorkGroupID.y * 16u);
        bool _217;
        if (_206.x < MLSR_Optimized_Constants.width)
        {
            _217 = _206.y >= MLSR_Optimized_Constants.height;
        }
        else
        {
            _217 = true;
        }
        if (_217)
        {
            break;
        }
        float2 _223 = (MLSR_Optimized_Constants.inv_scale * 0.5) - float2(0.5);
        float2 _226 = float2(_206);
        float2 _227 = _226 * MLSR_Optimized_Constants.inv_scale;
        float2 _231 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + _227) + MLSR_Optimized_Constants.jitter;
        int2 _233 = int2(floor(_231));
        int _234 = _233.x;
        int _235 = _234 + 1;
        int _236 = _233.y;
        int _237 = _236 + 1;
        uint _238 = uint(_234);
        uint _239 = uint(_236);
        int2 _250 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
        float3 _256 = r_input_color.read(uint2(uint2(clamp(int2(uint2(_238, _239)), int2(0), _250))), 0u).xyz * 1.0;
        uint _268 = uint(_235);
        float3 _276 = r_input_color.read(uint2(uint2(clamp(int2(uint2(_268, _239)), int2(0), _250))), 0u).xyz * 1.0;
        uint _288 = uint(_237);
        float3 _296 = r_input_color.read(uint2(uint2(clamp(int2(uint2(_238, _288)), int2(0), _250))), 0u).xyz * 1.0;
        float3 _315 = r_input_color.read(uint2(uint2(clamp(int2(uint2(_268, _288)), int2(0), _250))), 0u).xyz * 1.0;
        float _328 = _231.x;
        float _333 = MLSR_Optimized_Constants.scale.x * abs(float(_234) - _328);
        float _336 = exp((_333 * _333) * (-2.2634675502777099609375));
        float _340 = MLSR_Optimized_Constants.scale.x * abs(float(_235) - _328);
        float _343 = exp((_340 * _340) * (-2.2634675502777099609375));
        float _345 = _231.y;
        float _350 = MLSR_Optimized_Constants.scale.y * abs(float(_236) - _345);
        float _353 = exp((_350 * _350) * (-2.2634675502777099609375));
        float _357 = MLSR_Optimized_Constants.scale.y * abs(float(_237) - _345);
        float _360 = exp((_357 * _357) * (-2.2634675502777099609375));
        float _361 = _336 * _353;
        float _362 = _343 * _353;
        float _363 = _336 * _360;
        float _364 = _343 * _360;
        float _370 = precise::max(precise::max(precise::max(_361, _362), _363), _364);
        float3 _379 = ((((precise::max(log(float3(1.0) + (select(powr((_256 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _256 * float3(0.077399380505084991455078125), _256 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _361) + (precise::max(log(float3(1.0) + (select(powr((_276 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _276 * float3(0.077399380505084991455078125), _276 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _362)) + (precise::max(log(float3(1.0) + (select(powr((_296 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _296 * float3(0.077399380505084991455078125), _296 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _363)) + (precise::max(log(float3(1.0) + (select(powr((_315 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _315 * float3(0.077399380505084991455078125), _315 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _364)) / float3(((_361 + _362) + _363) + _364);
        float4 _383 = float4(_379, _370);
        float _384 = _370 * 0.100000001490116119384765625;
        int2 _388 = int2(rint(_227 + _223));
        float4 _390 = r_depth.read(uint2(uint2(_388)), 0u);
        float _391 = _390.x;
        int2 _396 = int2(rint(((_226 + float2(-1.0)) * MLSR_Optimized_Constants.inv_scale) + _223));
        float4 _398 = r_depth.read(uint2(uint2(_396)), 0u);
        float _399 = _398.x;
        bool _400 = _399 < _391;
        float _401 = _400 ? _399 : _391;
        int2 _408 = int2(rint(((_226 + float2(-1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _223));
        float4 _410 = r_depth.read(uint2(uint2(_408)), 0u);
        float _411 = _410.x;
        bool _412 = _411 < _401;
        float _413 = _412 ? _411 : _401;
        int2 _420 = int2(rint(((_226 + float2(-1.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _223));
        float4 _422 = r_depth.read(uint2(uint2(_420)), 0u);
        float _423 = _422.x;
        bool _424 = _423 < _413;
        float _425 = _424 ? _423 : _413;
        int2 _432 = int2(rint(((_226 + float2(0.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _223));
        float4 _434 = r_depth.read(uint2(uint2(_432)), 0u);
        float _435 = _434.x;
        bool _436 = _435 < _425;
        float _437 = _436 ? _435 : _425;
        int2 _444 = int2(rint(((_226 + float2(0.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _223));
        float4 _446 = r_depth.read(uint2(uint2(_444)), 0u);
        float _447 = _446.x;
        bool _448 = _447 < _437;
        float _449 = _448 ? _447 : _437;
        int2 _456 = int2(rint(((_226 + float2(1.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _223));
        float4 _458 = r_depth.read(uint2(uint2(_456)), 0u);
        float _459 = _458.x;
        bool _460 = _459 < _449;
        float _461 = _460 ? _459 : _449;
        int2 _468 = int2(rint(((_226 + float2(1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _223));
        float4 _470 = r_depth.read(uint2(uint2(_468)), 0u);
        float _471 = _470.x;
        bool _472 = _471 < _461;
        int2 _480 = int2(rint(((_226 + float2(1.0)) * MLSR_Optimized_Constants.inv_scale) + _223));
        float2 _496 = (r_velocity.read(uint2(uint2(select(select(select(select(select(select(select(select(_388, _396, bool2(_400)), _408, bool2(_412)), _420, bool2(_424)), _432, bool2(_436)), _444, bool2(_448)), _456, bool2(_460)), _468, bool2(_472)), _480, bool2(r_depth.read(uint2(uint2(_480)), 0u).x < (_472 ? _471 : _461))))), 0u).xy * MLSR_Optimized_Constants.mv_scale) - MLSR_Optimized_Constants.fMotionVectorJitterCancellation;
        float2 _515;
        bool _516;
        do
        {
            bool _506;
            if (!any(isnan(_496)))
            {
                _506 = any(isinf(_496));
            }
            else
            {
                _506 = true;
            }
            bool _512;
            if (!_506)
            {
                _512 = any(_496 > float2(1000000.0));
            }
            else
            {
                _512 = true;
            }
            if (_512)
            {
                _515 = float2(0.0);
                _516 = true;
                break;
            }
            _515 = _496;
            _516 = false;
            break;
        } while(false);
        float3 _539;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _539 = _383.xyz;
        }
        else
        {
            _539 = float3(0.0);
        }
        bool _549;
        if (!_516)
        {
            _549 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _549 = false;
        }
        float4 _741;
        float3 _742;
        if (_549)
        {
            float2 _553 = _226 + (float2((abs(_515.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _515.x, (abs(_515.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _515.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _554 = _553 + float2(0.5);
            float _558 = _553.x;
            bool _565;
            if (0.0 <= _558)
            {
                _565 = _558 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _565 = false;
            }
            bool _570;
            if (_565)
            {
                _570 = 0.0 <= _553.y;
            }
            else
            {
                _570 = false;
            }
            bool _577;
            if (_570)
            {
                _577 = _553.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _577 = false;
            }
            float4 _710;
            float3 _711;
            if (_577)
            {
                float2 _580 = floor(_553);
                float2 _581 = _580 + float2(0.5);
                float2 _582 = _554 - _581;
                float2 _583 = _582 * 0.5;
                float2 _587 = _582 * (float2(-0.5) + (_582 * (float2(1.0) - _583)));
                float2 _588 = _582 * _582;
                float2 _589 = _582 * 1.5;
                float2 _596 = _582 * (float2(0.5) + (_582 * (float2(2.0) - _589)));
                float2 _598 = _588 * (float2(-0.5) + _583);
                float2 _599 = (float2(1.0) + (_588 * (float2(-2.5) + _589))) + _596;
                float2 _604 = (_580 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _605 = (_580 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _606 = (_581 + (_596 / _599)) / MLSR_Optimized_Constants.tex_size;
                float _609 = _604.x;
                float _610 = _604.y;
                float _615 = _587.x;
                float _617 = _587.y;
                float _627 = _599.x;
                float _633 = _605.x;
                float _639 = _598.x;
                float _652 = _599.y;
                float _676 = _605.y;
                float _683 = _598.y;
                float3 _704 = (((((((((float3(r_history_color.sample(g_history_sampler, _604, level(0.0)).xyz) * _615) * _617) + ((float3(r_history_color.sample(g_history_sampler, float2(_606.x, _610), level(0.0)).xyz) * _627) * _617)) + ((float3(r_history_color.sample(g_history_sampler, float2(_633, _610), level(0.0)).xyz) * _639) * _617)) + ((float3(r_history_color.sample(g_history_sampler, float2(_609, _606.y), level(0.0)).xyz) * _615) * _652)) + ((float3(r_history_color.sample(g_history_sampler, _606, level(0.0)).xyz) * _627) * _652)) + ((float3(r_history_color.sample(g_history_sampler, float2(_633, _606.y), level(0.0)).xyz) * _639) * _652)) + ((float3(r_history_color.sample(g_history_sampler, float2(_609, _676), level(0.0)).xyz) * _615) * _683)) + ((float3(r_history_color.sample(g_history_sampler, float2(_606.x, _676), level(0.0)).xyz) * _627) * _683)) + ((float3(r_history_color.sample(g_history_sampler, _605, level(0.0)).xyz) * _639) * _683);
                _710 = float4(r_recurrent_0.sample(g_history_sampler, (_554 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _711 = _704;
            }
            else
            {
                _710 = float4(0.0);
                _711 = _539;
            }
            float3 _717 = precise::max((exp(precise::max(_711, float3(0.0)) * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0));
            float3 _724 = select((powr(_717, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), _717 * 12.9200000762939453125, _717 < float3(0.003130800090730190277099609375)) * 1.0;
            _741 = _710;
            _742 = (_383.xyz * _384) + (precise::max(log(float3(1.0) + (select(powr((_724 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _724 * float3(0.077399380505084991455078125), _724 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * (1.0 - _384));
        }
        else
        {
            _741 = float4(0.0);
            _742 = _539;
        }
        rw_reprojected_color.write(half3(_742).xyzz, uint2(_206));
        float _749 = ((_379.x * 0.2125999927520751953125) + (_379.y * 0.715200006961822509765625)) + (_379.z * 0.072200000286102294921875);
        float _759 = ((_742.x * 0.2125999927520751953125) + (_742.y * 0.715200006961822509765625)) + (_742.z * 0.072200000286102294921875);
        half4 _782 = half4((half(2.0) * half(_749)) - half(1.0), (half(2.0) * half(_759)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_379.z - _749) - (_742.z - _759)), 2.0) + powr(0.635001242160797119140625 * ((_379.x - _749) - (_742.x - _759)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_741.x)) - half(1.0));
        half4 _795 = half4((half(2.0) * half(_741.y)) - half(1.0), (half(2.0) * half(_741.z)) - half(1.0), (half(2.0) * half(_741.w)) - half(1.0), half(0.0));
        uint2 _796 = _198 % uint2(2u);
        uint _801 = (16u * _796.x) + (512u * _796.y);
        uint _802 = _801 >> 2u;
        uint _805 = _802 + 1u;
        uint _808 = _802 + 2u;
        uint _811 = _802 + 3u;
        half4 _834 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_802] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_802] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_805] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_805] >> 16u)).x)));
        half2 _836 = _782.xy;
        float2 _838 = float2(_834.xy * _836);
        half2 _843 = _782.zw;
        float2 _845 = float2(_834.zw * _843);
        half4 _870 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_808] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_808] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_811] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_811] >> 16u)).x)));
        half2 _872 = _795.xy;
        float2 _874 = float2(_870.xy * _872);
        half2 _880 = _795.zw;
        float2 _882 = float2(_870.zw * _880);
        float _886 = (_882.x + _882.y) + ((_874.x + _874.y) + ((_845.x + _845.y) + (_838.x + _838.y)));
        float _887 = spvQuadSwap(_886, 0u);
        float _888 = _886 + _887;
        float _889 = spvQuadSwap(_888, 1u);
        uint _892 = (_801 + 32u) >> 2u;
        uint _895 = _892 + 1u;
        uint _898 = _892 + 2u;
        uint _901 = _892 + 3u;
        half4 _924 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_892] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_892] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_895] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_895] >> 16u)).x)));
        float2 _927 = float2(_924.xy * _836);
        float2 _933 = float2(_924.zw * _843);
        half4 _958 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_898] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_898] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_901] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_901] >> 16u)).x)));
        float2 _961 = float2(_958.xy * _872);
        float2 _968 = float2(_958.zw * _880);
        float _972 = (_968.x + _968.y) + ((_961.x + _961.y) + ((_933.x + _933.y) + (_927.x + _927.y)));
        float _973 = spvQuadSwap(_972, 0u);
        float _974 = _972 + _973;
        float _975 = spvQuadSwap(_974, 1u);
        uint _978 = (_801 + 64u) >> 2u;
        uint _981 = _978 + 1u;
        uint _984 = _978 + 2u;
        uint _987 = _978 + 3u;
        half4 _1010 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_978] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_978] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_981] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_981] >> 16u)).x)));
        float2 _1013 = float2(_1010.xy * _836);
        float2 _1019 = float2(_1010.zw * _843);
        half4 _1044 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_984] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_984] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_987] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_987] >> 16u)).x)));
        float2 _1047 = float2(_1044.xy * _872);
        float2 _1054 = float2(_1044.zw * _880);
        float _1058 = (_1054.x + _1054.y) + ((_1047.x + _1047.y) + ((_1019.x + _1019.y) + (_1013.x + _1013.y)));
        float _1059 = spvQuadSwap(_1058, 0u);
        float _1060 = _1058 + _1059;
        float _1061 = spvQuadSwap(_1060, 1u);
        uint _1064 = (_801 + 96u) >> 2u;
        uint _1067 = _1064 + 1u;
        uint _1070 = _1064 + 2u;
        uint _1073 = _1064 + 3u;
        half4 _1096 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1064] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1064] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1067] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1067] >> 16u)).x)));
        float2 _1099 = float2(_1096.xy * _836);
        float2 _1105 = float2(_1096.zw * _843);
        half4 _1130 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1070] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1070] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1073] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1073] >> 16u)).x)));
        float2 _1133 = float2(_1130.xy * _872);
        float2 _1140 = float2(_1130.zw * _880);
        float _1144 = (_1140.x + _1140.y) + ((_1133.x + _1133.y) + ((_1105.x + _1105.y) + (_1099.x + _1099.y)));
        float _1145 = spvQuadSwap(_1144, 0u);
        float _1146 = _1144 + _1145;
        float _1147 = spvQuadSwap(_1146, 1u);
        uint _1150 = (_801 + 128u) >> 2u;
        uint _1153 = _1150 + 1u;
        uint _1156 = _1150 + 2u;
        uint _1159 = _1150 + 3u;
        half4 _1182 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1150] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1150] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1153] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1153] >> 16u)).x)));
        float2 _1185 = float2(_1182.xy * _836);
        float2 _1191 = float2(_1182.zw * _843);
        half4 _1216 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1156] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1156] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1159] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1159] >> 16u)).x)));
        float2 _1219 = float2(_1216.xy * _872);
        float2 _1226 = float2(_1216.zw * _880);
        float _1230 = (_1226.x + _1226.y) + ((_1219.x + _1219.y) + ((_1191.x + _1191.y) + (_1185.x + _1185.y)));
        float _1231 = spvQuadSwap(_1230, 0u);
        float _1232 = _1230 + _1231;
        float _1233 = spvQuadSwap(_1232, 1u);
        uint _1236 = (_801 + 160u) >> 2u;
        uint _1239 = _1236 + 1u;
        uint _1242 = _1236 + 2u;
        uint _1245 = _1236 + 3u;
        half4 _1268 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1236] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1236] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1239] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1239] >> 16u)).x)));
        float2 _1271 = float2(_1268.xy * _836);
        float2 _1277 = float2(_1268.zw * _843);
        half4 _1302 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1242] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1242] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1245] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1245] >> 16u)).x)));
        float2 _1305 = float2(_1302.xy * _872);
        float2 _1312 = float2(_1302.zw * _880);
        float _1316 = (_1312.x + _1312.y) + ((_1305.x + _1305.y) + ((_1277.x + _1277.y) + (_1271.x + _1271.y)));
        float _1317 = spvQuadSwap(_1316, 0u);
        float _1318 = _1316 + _1317;
        float _1319 = spvQuadSwap(_1318, 1u);
        uint _1322 = (_801 + 192u) >> 2u;
        uint _1325 = _1322 + 1u;
        uint _1328 = _1322 + 2u;
        uint _1331 = _1322 + 3u;
        half4 _1354 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1322] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1322] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1325] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1325] >> 16u)).x)));
        float2 _1357 = float2(_1354.xy * _836);
        float2 _1363 = float2(_1354.zw * _843);
        half4 _1388 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1328] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1328] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1331] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1331] >> 16u)).x)));
        float2 _1391 = float2(_1388.xy * _872);
        float2 _1398 = float2(_1388.zw * _880);
        float _1402 = (_1398.x + _1398.y) + ((_1391.x + _1391.y) + ((_1363.x + _1363.y) + (_1357.x + _1357.y)));
        float _1403 = spvQuadSwap(_1402, 0u);
        float _1404 = _1402 + _1403;
        float _1405 = spvQuadSwap(_1404, 1u);
        uint _1408 = (_801 + 224u) >> 2u;
        uint _1411 = _1408 + 1u;
        uint _1414 = _1408 + 2u;
        uint _1417 = _1408 + 3u;
        half4 _1440 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1408] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1408] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1411] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1411] >> 16u)).x)));
        float2 _1443 = float2(_1440.xy * _836);
        float2 _1449 = float2(_1440.zw * _843);
        half4 _1474 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1414] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1414] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1417] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1417] >> 16u)).x)));
        float2 _1477 = float2(_1474.xy * _872);
        float2 _1484 = float2(_1474.zw * _880);
        float _1488 = (_1484.x + _1484.y) + ((_1477.x + _1477.y) + ((_1449.x + _1449.y) + (_1443.x + _1443.y)));
        float _1489 = spvQuadSwap(_1488, 0u);
        float _1490 = _1488 + _1489;
        float _1491 = spvQuadSwap(_1490, 1u);
        uint _1494 = (_801 + 256u) >> 2u;
        uint _1497 = _1494 + 1u;
        uint _1500 = _1494 + 2u;
        uint _1503 = _1494 + 3u;
        half4 _1526 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1494] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1494] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1497] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1497] >> 16u)).x)));
        float2 _1529 = float2(_1526.xy * _836);
        float2 _1535 = float2(_1526.zw * _843);
        half4 _1560 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1500] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1500] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1503] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1503] >> 16u)).x)));
        float2 _1563 = float2(_1560.xy * _872);
        float2 _1570 = float2(_1560.zw * _880);
        float _1574 = (_1570.x + _1570.y) + ((_1563.x + _1563.y) + ((_1535.x + _1535.y) + (_1529.x + _1529.y)));
        float _1575 = spvQuadSwap(_1574, 0u);
        float _1576 = _1574 + _1575;
        float _1577 = spvQuadSwap(_1576, 1u);
        uint _1580 = (_801 + 288u) >> 2u;
        uint _1583 = _1580 + 1u;
        uint _1586 = _1580 + 2u;
        uint _1589 = _1580 + 3u;
        half4 _1612 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1580] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1580] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1583] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1583] >> 16u)).x)));
        float2 _1615 = float2(_1612.xy * _836);
        float2 _1621 = float2(_1612.zw * _843);
        half4 _1646 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1586] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1586] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1589] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1589] >> 16u)).x)));
        float2 _1649 = float2(_1646.xy * _872);
        float2 _1656 = float2(_1646.zw * _880);
        float _1660 = (_1656.x + _1656.y) + ((_1649.x + _1649.y) + ((_1621.x + _1621.y) + (_1615.x + _1615.y)));
        float _1661 = spvQuadSwap(_1660, 0u);
        float _1662 = _1660 + _1661;
        float _1663 = spvQuadSwap(_1662, 1u);
        uint _1666 = (_801 + 320u) >> 2u;
        uint _1669 = _1666 + 1u;
        uint _1672 = _1666 + 2u;
        uint _1675 = _1666 + 3u;
        half4 _1698 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1666] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1666] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1669] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1669] >> 16u)).x)));
        float2 _1701 = float2(_1698.xy * _836);
        float2 _1707 = float2(_1698.zw * _843);
        half4 _1732 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1672] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1672] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1675] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1675] >> 16u)).x)));
        float2 _1735 = float2(_1732.xy * _872);
        float2 _1742 = float2(_1732.zw * _880);
        float _1746 = (_1742.x + _1742.y) + ((_1735.x + _1735.y) + ((_1707.x + _1707.y) + (_1701.x + _1701.y)));
        float _1747 = spvQuadSwap(_1746, 0u);
        float _1748 = _1746 + _1747;
        float _1749 = spvQuadSwap(_1748, 1u);
        uint _1752 = (_801 + 352u) >> 2u;
        uint _1755 = _1752 + 1u;
        uint _1758 = _1752 + 2u;
        uint _1761 = _1752 + 3u;
        half4 _1784 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1752] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1752] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1755] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1755] >> 16u)).x)));
        float2 _1787 = float2(_1784.xy * _836);
        float2 _1793 = float2(_1784.zw * _843);
        half4 _1818 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1758] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1758] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1761] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1761] >> 16u)).x)));
        float2 _1821 = float2(_1818.xy * _872);
        float2 _1828 = float2(_1818.zw * _880);
        float _1832 = (_1828.x + _1828.y) + ((_1821.x + _1821.y) + ((_1793.x + _1793.y) + (_1787.x + _1787.y)));
        float _1833 = spvQuadSwap(_1832, 0u);
        float _1834 = _1832 + _1833;
        float _1835 = spvQuadSwap(_1834, 1u);
        uint _1838 = (_801 + 384u) >> 2u;
        uint _1841 = _1838 + 1u;
        uint _1844 = _1838 + 2u;
        uint _1847 = _1838 + 3u;
        half4 _1870 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1838] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1838] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1841] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1841] >> 16u)).x)));
        float2 _1873 = float2(_1870.xy * _836);
        float2 _1879 = float2(_1870.zw * _843);
        half4 _1904 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1844] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1844] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1847] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1847] >> 16u)).x)));
        float2 _1907 = float2(_1904.xy * _872);
        float2 _1914 = float2(_1904.zw * _880);
        float _1918 = (_1914.x + _1914.y) + ((_1907.x + _1907.y) + ((_1879.x + _1879.y) + (_1873.x + _1873.y)));
        float _1919 = spvQuadSwap(_1918, 0u);
        float _1920 = _1918 + _1919;
        float _1921 = spvQuadSwap(_1920, 1u);
        uint _1924 = (_801 + 416u) >> 2u;
        uint _1927 = _1924 + 1u;
        uint _1930 = _1924 + 2u;
        uint _1933 = _1924 + 3u;
        half4 _1956 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1924] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1924] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1927] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1927] >> 16u)).x)));
        float2 _1959 = float2(_1956.xy * _836);
        float2 _1965 = float2(_1956.zw * _843);
        half4 _1990 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1930] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1930] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1933] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1933] >> 16u)).x)));
        float2 _1993 = float2(_1990.xy * _872);
        float2 _2000 = float2(_1990.zw * _880);
        float _2004 = (_2000.x + _2000.y) + ((_1993.x + _1993.y) + ((_1965.x + _1965.y) + (_1959.x + _1959.y)));
        float _2005 = spvQuadSwap(_2004, 0u);
        float _2006 = _2004 + _2005;
        float _2007 = spvQuadSwap(_2006, 1u);
        uint _2010 = (_801 + 448u) >> 2u;
        uint _2013 = _2010 + 1u;
        uint _2016 = _2010 + 2u;
        uint _2019 = _2010 + 3u;
        half4 _2042 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2010] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2010] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2013] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2013] >> 16u)).x)));
        float2 _2045 = float2(_2042.xy * _836);
        float2 _2051 = float2(_2042.zw * _843);
        half4 _2076 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2016] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2016] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2019] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2019] >> 16u)).x)));
        float2 _2079 = float2(_2076.xy * _872);
        float2 _2086 = float2(_2076.zw * _880);
        float _2090 = (_2086.x + _2086.y) + ((_2079.x + _2079.y) + ((_2051.x + _2051.y) + (_2045.x + _2045.y)));
        float _2091 = spvQuadSwap(_2090, 0u);
        float _2092 = _2090 + _2091;
        float _2093 = spvQuadSwap(_2092, 1u);
        uint _2096 = (_801 + 480u) >> 2u;
        uint _2099 = _2096 + 1u;
        uint _2102 = _2096 + 2u;
        uint _2105 = _2096 + 3u;
        half4 _2128 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2096] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2096] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2099] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2099] >> 16u)).x)));
        float2 _2131 = float2(_2128.xy * _836);
        float2 _2137 = float2(_2128.zw * _843);
        half4 _2162 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2102] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2102] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2105] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2105] >> 16u)).x)));
        float2 _2165 = float2(_2162.xy * _872);
        float2 _2172 = float2(_2162.zw * _880);
        float _2176 = (_2172.x + _2172.y) + ((_2165.x + _2165.y) + ((_2137.x + _2137.y) + (_2131.x + _2131.y)));
        float _2177 = spvQuadSwap(_2176, 0u);
        float _2178 = _2176 + _2177;
        float _2179 = spvQuadSwap(_2178, 1u);
        if (all(_796 == uint2(0u)))
        {
            int4 _2226 = int4(rint((float4(_888 + _889, _974 + _975, _1060 + _1061, _1146 + _1147) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2254 = int4(rint((float4(_1232 + _1233, _1318 + _1319, _1404 + _1405, _1490 + _1491) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2282 = int4(rint((float4(_1576 + _1577, _1662 + _1663, _1748 + _1749, _1834 + _1835) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2310 = int4(rint((float4(_1920 + _1921, _2006 + _2007, _2092 + _2093, _2178 + _2179) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2338 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_198 / uint2(2u));
            uint4 _2344 = uint4(uint(_2338.x), uint(_2338.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2355 = ((((16u * _2344.x) + (61472u * _2344.y)) + _2344.z) + (132902464u * _2344.w)) >> 2u;
            ScratchBuffer._m0[_2355] = (((uint(clamp(_2226.x, -128, 127)) & 255u) | ((uint(clamp(_2226.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2226.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2226.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2355 + 1u] = (((uint(clamp(_2254.x, -128, 127)) & 255u) | ((uint(clamp(_2254.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2254.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2254.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2355 + 2u] = (((uint(clamp(_2282.x, -128, 127)) & 255u) | ((uint(clamp(_2282.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2282.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2282.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2355 + 3u] = (((uint(clamp(_2310.x, -128, 127)) & 255u) | ((uint(clamp(_2310.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2310.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2310.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

