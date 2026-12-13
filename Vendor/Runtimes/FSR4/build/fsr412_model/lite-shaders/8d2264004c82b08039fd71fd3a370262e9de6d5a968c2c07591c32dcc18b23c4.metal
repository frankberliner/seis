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
        uint _187 = gl_LocalInvocationID.x >> 2u;
        uint2 _197 = uint2(((_187 % 8u) << 1u) | (gl_LocalInvocationID.x & 1u), ((_187 / 8u) << 1u) | ((gl_LocalInvocationID.x & 3u) >> 1u));
        uint2 _205 = _197 + uint2(gl_WorkGroupID.x * 16u, gl_WorkGroupID.y * 16u);
        bool _216;
        if (_205.x < MLSR_Optimized_Constants.width)
        {
            _216 = _205.y >= MLSR_Optimized_Constants.height;
        }
        else
        {
            _216 = true;
        }
        if (_216)
        {
            break;
        }
        float2 _222 = (MLSR_Optimized_Constants.inv_scale * 0.5) - float2(0.5);
        float2 _225 = float2(_205);
        float2 _226 = _225 * MLSR_Optimized_Constants.inv_scale;
        float2 _230 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + _226) + MLSR_Optimized_Constants.jitter;
        int2 _232 = int2(floor(_230));
        int _233 = _232.x;
        int _234 = _233 + 1;
        int _235 = _232.y;
        int _236 = _235 + 1;
        uint _237 = uint(_233);
        uint _238 = uint(_235);
        int2 _249 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
        float3 _255 = r_input_color.read(uint2(uint2(clamp(int2(uint2(_237, _238)), int2(0), _249))), 0u).xyz * 1.0;
        uint _267 = uint(_234);
        float3 _275 = r_input_color.read(uint2(uint2(clamp(int2(uint2(_267, _238)), int2(0), _249))), 0u).xyz * 1.0;
        uint _287 = uint(_236);
        float3 _295 = r_input_color.read(uint2(uint2(clamp(int2(uint2(_237, _287)), int2(0), _249))), 0u).xyz * 1.0;
        float3 _314 = r_input_color.read(uint2(uint2(clamp(int2(uint2(_267, _287)), int2(0), _249))), 0u).xyz * 1.0;
        float _327 = _230.x;
        float _332 = MLSR_Optimized_Constants.scale.x * abs(float(_233) - _327);
        float _335 = exp((_332 * _332) * (-2.2634675502777099609375));
        float _339 = MLSR_Optimized_Constants.scale.x * abs(float(_234) - _327);
        float _342 = exp((_339 * _339) * (-2.2634675502777099609375));
        float _344 = _230.y;
        float _349 = MLSR_Optimized_Constants.scale.y * abs(float(_235) - _344);
        float _352 = exp((_349 * _349) * (-2.2634675502777099609375));
        float _356 = MLSR_Optimized_Constants.scale.y * abs(float(_236) - _344);
        float _359 = exp((_356 * _356) * (-2.2634675502777099609375));
        float _360 = _335 * _352;
        float _361 = _342 * _352;
        float _362 = _335 * _359;
        float _363 = _342 * _359;
        float _369 = precise::max(precise::max(precise::max(_360, _361), _362), _363);
        float3 _378 = ((((precise::max(log(float3(1.0) + (select(powr((_255 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _255 * float3(0.077399380505084991455078125), _255 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _360) + (precise::max(log(float3(1.0) + (select(powr((_275 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _275 * float3(0.077399380505084991455078125), _275 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _361)) + (precise::max(log(float3(1.0) + (select(powr((_295 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _295 * float3(0.077399380505084991455078125), _295 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _362)) + (precise::max(log(float3(1.0) + (select(powr((_314 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _314 * float3(0.077399380505084991455078125), _314 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _363)) / float3(((_360 + _361) + _362) + _363);
        float4 _382 = float4(_378, _369);
        float _383 = _369 * 0.100000001490116119384765625;
        int2 _387 = int2(rint(_226 + _222));
        float4 _389 = r_depth.read(uint2(uint2(_387)), 0u);
        float _390 = _389.x;
        int2 _395 = int2(rint(((_225 + float2(-1.0)) * MLSR_Optimized_Constants.inv_scale) + _222));
        float4 _397 = r_depth.read(uint2(uint2(_395)), 0u);
        float _398 = _397.x;
        bool _399 = _398 < _390;
        float _400 = _399 ? _398 : _390;
        int2 _407 = int2(rint(((_225 + float2(-1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _222));
        float4 _409 = r_depth.read(uint2(uint2(_407)), 0u);
        float _410 = _409.x;
        bool _411 = _410 < _400;
        float _412 = _411 ? _410 : _400;
        int2 _419 = int2(rint(((_225 + float2(-1.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _222));
        float4 _421 = r_depth.read(uint2(uint2(_419)), 0u);
        float _422 = _421.x;
        bool _423 = _422 < _412;
        float _424 = _423 ? _422 : _412;
        int2 _431 = int2(rint(((_225 + float2(0.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _222));
        float4 _433 = r_depth.read(uint2(uint2(_431)), 0u);
        float _434 = _433.x;
        bool _435 = _434 < _424;
        float _436 = _435 ? _434 : _424;
        int2 _443 = int2(rint(((_225 + float2(0.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _222));
        float4 _445 = r_depth.read(uint2(uint2(_443)), 0u);
        float _446 = _445.x;
        bool _447 = _446 < _436;
        float _448 = _447 ? _446 : _436;
        int2 _455 = int2(rint(((_225 + float2(1.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _222));
        float4 _457 = r_depth.read(uint2(uint2(_455)), 0u);
        float _458 = _457.x;
        bool _459 = _458 < _448;
        float _460 = _459 ? _458 : _448;
        int2 _467 = int2(rint(((_225 + float2(1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _222));
        float4 _469 = r_depth.read(uint2(uint2(_467)), 0u);
        float _470 = _469.x;
        bool _471 = _470 < _460;
        int2 _479 = int2(rint(((_225 + float2(1.0)) * MLSR_Optimized_Constants.inv_scale) + _222));
        float2 _492 = r_velocity.read(uint2(uint2(select(select(select(select(select(select(select(select(_387, _395, bool2(_399)), _407, bool2(_411)), _419, bool2(_423)), _431, bool2(_435)), _443, bool2(_447)), _455, bool2(_459)), _467, bool2(_471)), _479, bool2(r_depth.read(uint2(uint2(_479)), 0u).x < (_471 ? _470 : _460))))), 0u).xy * MLSR_Optimized_Constants.mv_scale;
        float2 _511;
        bool _512;
        do
        {
            bool _502;
            if (!any(isnan(_492)))
            {
                _502 = any(isinf(_492));
            }
            else
            {
                _502 = true;
            }
            bool _508;
            if (!_502)
            {
                _508 = any(_492 > float2(1000000.0));
            }
            else
            {
                _508 = true;
            }
            if (_508)
            {
                _511 = float2(0.0);
                _512 = true;
                break;
            }
            _511 = _492;
            _512 = false;
            break;
        } while(false);
        float3 _535;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _535 = _382.xyz;
        }
        else
        {
            _535 = float3(0.0);
        }
        bool _545;
        if (!_512)
        {
            _545 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _545 = false;
        }
        float4 _737;
        float3 _738;
        if (_545)
        {
            float2 _549 = _225 + (float2((abs(_511.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _511.x, (abs(_511.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _511.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _550 = _549 + float2(0.5);
            float _554 = _549.x;
            bool _561;
            if (0.0 <= _554)
            {
                _561 = _554 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _561 = false;
            }
            bool _566;
            if (_561)
            {
                _566 = 0.0 <= _549.y;
            }
            else
            {
                _566 = false;
            }
            bool _573;
            if (_566)
            {
                _573 = _549.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _573 = false;
            }
            float4 _706;
            float3 _707;
            if (_573)
            {
                float2 _576 = floor(_549);
                float2 _577 = _576 + float2(0.5);
                float2 _578 = _550 - _577;
                float2 _579 = _578 * 0.5;
                float2 _583 = _578 * (float2(-0.5) + (_578 * (float2(1.0) - _579)));
                float2 _584 = _578 * _578;
                float2 _585 = _578 * 1.5;
                float2 _592 = _578 * (float2(0.5) + (_578 * (float2(2.0) - _585)));
                float2 _594 = _584 * (float2(-0.5) + _579);
                float2 _595 = (float2(1.0) + (_584 * (float2(-2.5) + _585))) + _592;
                float2 _600 = (_576 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _601 = (_576 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _602 = (_577 + (_592 / _595)) / MLSR_Optimized_Constants.tex_size;
                float _605 = _600.x;
                float _606 = _600.y;
                float _611 = _583.x;
                float _613 = _583.y;
                float _623 = _595.x;
                float _629 = _601.x;
                float _635 = _594.x;
                float _648 = _595.y;
                float _672 = _601.y;
                float _679 = _594.y;
                float3 _700 = (((((((((float3(r_history_color.sample(g_history_sampler, _600, level(0.0)).xyz) * _611) * _613) + ((float3(r_history_color.sample(g_history_sampler, float2(_602.x, _606), level(0.0)).xyz) * _623) * _613)) + ((float3(r_history_color.sample(g_history_sampler, float2(_629, _606), level(0.0)).xyz) * _635) * _613)) + ((float3(r_history_color.sample(g_history_sampler, float2(_605, _602.y), level(0.0)).xyz) * _611) * _648)) + ((float3(r_history_color.sample(g_history_sampler, _602, level(0.0)).xyz) * _623) * _648)) + ((float3(r_history_color.sample(g_history_sampler, float2(_629, _602.y), level(0.0)).xyz) * _635) * _648)) + ((float3(r_history_color.sample(g_history_sampler, float2(_605, _672), level(0.0)).xyz) * _611) * _679)) + ((float3(r_history_color.sample(g_history_sampler, float2(_602.x, _672), level(0.0)).xyz) * _623) * _679)) + ((float3(r_history_color.sample(g_history_sampler, _601, level(0.0)).xyz) * _635) * _679);
                _706 = float4(r_recurrent_0.sample(g_history_sampler, (_550 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _707 = _700;
            }
            else
            {
                _706 = float4(0.0);
                _707 = _535;
            }
            float3 _713 = precise::max((exp(precise::max(_707, float3(0.0)) * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0));
            float3 _720 = select((powr(_713, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), _713 * 12.9200000762939453125, _713 < float3(0.003130800090730190277099609375)) * 1.0;
            _737 = _706;
            _738 = (_382.xyz * _383) + (precise::max(log(float3(1.0) + (select(powr((_720 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _720 * float3(0.077399380505084991455078125), _720 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * (1.0 - _383));
        }
        else
        {
            _737 = float4(0.0);
            _738 = _535;
        }
        rw_reprojected_color.write(half3(_738).xyzz, uint2(_205));
        float _745 = ((_378.x * 0.2125999927520751953125) + (_378.y * 0.715200006961822509765625)) + (_378.z * 0.072200000286102294921875);
        float _755 = ((_738.x * 0.2125999927520751953125) + (_738.y * 0.715200006961822509765625)) + (_738.z * 0.072200000286102294921875);
        half4 _778 = half4((half(2.0) * half(_745)) - half(1.0), (half(2.0) * half(_755)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_378.z - _745) - (_738.z - _755)), 2.0) + powr(0.635001242160797119140625 * ((_378.x - _745) - (_738.x - _755)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_737.x)) - half(1.0));
        half4 _791 = half4((half(2.0) * half(_737.y)) - half(1.0), (half(2.0) * half(_737.z)) - half(1.0), (half(2.0) * half(_737.w)) - half(1.0), half(0.0));
        uint2 _792 = _197 % uint2(2u);
        uint _797 = (16u * _792.x) + (512u * _792.y);
        uint _798 = _797 >> 2u;
        uint _801 = _798 + 1u;
        uint _804 = _798 + 2u;
        uint _807 = _798 + 3u;
        half4 _830 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_798] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_798] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_801] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_801] >> 16u)).x)));
        half2 _832 = _778.xy;
        float2 _834 = float2(_830.xy * _832);
        half2 _839 = _778.zw;
        float2 _841 = float2(_830.zw * _839);
        half4 _866 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_804] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_804] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_807] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_807] >> 16u)).x)));
        half2 _868 = _791.xy;
        float2 _870 = float2(_866.xy * _868);
        half2 _876 = _791.zw;
        float2 _878 = float2(_866.zw * _876);
        float _882 = (_878.x + _878.y) + ((_870.x + _870.y) + ((_841.x + _841.y) + (_834.x + _834.y)));
        float _883 = spvQuadSwap(_882, 0u);
        float _884 = _882 + _883;
        float _885 = spvQuadSwap(_884, 1u);
        uint _888 = (_797 + 32u) >> 2u;
        uint _891 = _888 + 1u;
        uint _894 = _888 + 2u;
        uint _897 = _888 + 3u;
        half4 _920 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_888] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_888] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_891] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_891] >> 16u)).x)));
        float2 _923 = float2(_920.xy * _832);
        float2 _929 = float2(_920.zw * _839);
        half4 _954 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_894] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_894] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_897] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_897] >> 16u)).x)));
        float2 _957 = float2(_954.xy * _868);
        float2 _964 = float2(_954.zw * _876);
        float _968 = (_964.x + _964.y) + ((_957.x + _957.y) + ((_929.x + _929.y) + (_923.x + _923.y)));
        float _969 = spvQuadSwap(_968, 0u);
        float _970 = _968 + _969;
        float _971 = spvQuadSwap(_970, 1u);
        uint _974 = (_797 + 64u) >> 2u;
        uint _977 = _974 + 1u;
        uint _980 = _974 + 2u;
        uint _983 = _974 + 3u;
        half4 _1006 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_974] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_974] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_977] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_977] >> 16u)).x)));
        float2 _1009 = float2(_1006.xy * _832);
        float2 _1015 = float2(_1006.zw * _839);
        half4 _1040 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_980] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_980] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_983] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_983] >> 16u)).x)));
        float2 _1043 = float2(_1040.xy * _868);
        float2 _1050 = float2(_1040.zw * _876);
        float _1054 = (_1050.x + _1050.y) + ((_1043.x + _1043.y) + ((_1015.x + _1015.y) + (_1009.x + _1009.y)));
        float _1055 = spvQuadSwap(_1054, 0u);
        float _1056 = _1054 + _1055;
        float _1057 = spvQuadSwap(_1056, 1u);
        uint _1060 = (_797 + 96u) >> 2u;
        uint _1063 = _1060 + 1u;
        uint _1066 = _1060 + 2u;
        uint _1069 = _1060 + 3u;
        half4 _1092 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1060] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1060] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1063] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1063] >> 16u)).x)));
        float2 _1095 = float2(_1092.xy * _832);
        float2 _1101 = float2(_1092.zw * _839);
        half4 _1126 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1066] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1066] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1069] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1069] >> 16u)).x)));
        float2 _1129 = float2(_1126.xy * _868);
        float2 _1136 = float2(_1126.zw * _876);
        float _1140 = (_1136.x + _1136.y) + ((_1129.x + _1129.y) + ((_1101.x + _1101.y) + (_1095.x + _1095.y)));
        float _1141 = spvQuadSwap(_1140, 0u);
        float _1142 = _1140 + _1141;
        float _1143 = spvQuadSwap(_1142, 1u);
        uint _1146 = (_797 + 128u) >> 2u;
        uint _1149 = _1146 + 1u;
        uint _1152 = _1146 + 2u;
        uint _1155 = _1146 + 3u;
        half4 _1178 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1146] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1146] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1149] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1149] >> 16u)).x)));
        float2 _1181 = float2(_1178.xy * _832);
        float2 _1187 = float2(_1178.zw * _839);
        half4 _1212 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1152] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1152] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1155] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1155] >> 16u)).x)));
        float2 _1215 = float2(_1212.xy * _868);
        float2 _1222 = float2(_1212.zw * _876);
        float _1226 = (_1222.x + _1222.y) + ((_1215.x + _1215.y) + ((_1187.x + _1187.y) + (_1181.x + _1181.y)));
        float _1227 = spvQuadSwap(_1226, 0u);
        float _1228 = _1226 + _1227;
        float _1229 = spvQuadSwap(_1228, 1u);
        uint _1232 = (_797 + 160u) >> 2u;
        uint _1235 = _1232 + 1u;
        uint _1238 = _1232 + 2u;
        uint _1241 = _1232 + 3u;
        half4 _1264 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1232] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1232] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1235] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1235] >> 16u)).x)));
        float2 _1267 = float2(_1264.xy * _832);
        float2 _1273 = float2(_1264.zw * _839);
        half4 _1298 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1238] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1238] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1241] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1241] >> 16u)).x)));
        float2 _1301 = float2(_1298.xy * _868);
        float2 _1308 = float2(_1298.zw * _876);
        float _1312 = (_1308.x + _1308.y) + ((_1301.x + _1301.y) + ((_1273.x + _1273.y) + (_1267.x + _1267.y)));
        float _1313 = spvQuadSwap(_1312, 0u);
        float _1314 = _1312 + _1313;
        float _1315 = spvQuadSwap(_1314, 1u);
        uint _1318 = (_797 + 192u) >> 2u;
        uint _1321 = _1318 + 1u;
        uint _1324 = _1318 + 2u;
        uint _1327 = _1318 + 3u;
        half4 _1350 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1318] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1318] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1321] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1321] >> 16u)).x)));
        float2 _1353 = float2(_1350.xy * _832);
        float2 _1359 = float2(_1350.zw * _839);
        half4 _1384 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1324] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1324] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1327] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1327] >> 16u)).x)));
        float2 _1387 = float2(_1384.xy * _868);
        float2 _1394 = float2(_1384.zw * _876);
        float _1398 = (_1394.x + _1394.y) + ((_1387.x + _1387.y) + ((_1359.x + _1359.y) + (_1353.x + _1353.y)));
        float _1399 = spvQuadSwap(_1398, 0u);
        float _1400 = _1398 + _1399;
        float _1401 = spvQuadSwap(_1400, 1u);
        uint _1404 = (_797 + 224u) >> 2u;
        uint _1407 = _1404 + 1u;
        uint _1410 = _1404 + 2u;
        uint _1413 = _1404 + 3u;
        half4 _1436 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1404] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1404] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1407] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1407] >> 16u)).x)));
        float2 _1439 = float2(_1436.xy * _832);
        float2 _1445 = float2(_1436.zw * _839);
        half4 _1470 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1410] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1410] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1413] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1413] >> 16u)).x)));
        float2 _1473 = float2(_1470.xy * _868);
        float2 _1480 = float2(_1470.zw * _876);
        float _1484 = (_1480.x + _1480.y) + ((_1473.x + _1473.y) + ((_1445.x + _1445.y) + (_1439.x + _1439.y)));
        float _1485 = spvQuadSwap(_1484, 0u);
        float _1486 = _1484 + _1485;
        float _1487 = spvQuadSwap(_1486, 1u);
        uint _1490 = (_797 + 256u) >> 2u;
        uint _1493 = _1490 + 1u;
        uint _1496 = _1490 + 2u;
        uint _1499 = _1490 + 3u;
        half4 _1522 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1490] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1490] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1493] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1493] >> 16u)).x)));
        float2 _1525 = float2(_1522.xy * _832);
        float2 _1531 = float2(_1522.zw * _839);
        half4 _1556 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1496] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1496] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1499] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1499] >> 16u)).x)));
        float2 _1559 = float2(_1556.xy * _868);
        float2 _1566 = float2(_1556.zw * _876);
        float _1570 = (_1566.x + _1566.y) + ((_1559.x + _1559.y) + ((_1531.x + _1531.y) + (_1525.x + _1525.y)));
        float _1571 = spvQuadSwap(_1570, 0u);
        float _1572 = _1570 + _1571;
        float _1573 = spvQuadSwap(_1572, 1u);
        uint _1576 = (_797 + 288u) >> 2u;
        uint _1579 = _1576 + 1u;
        uint _1582 = _1576 + 2u;
        uint _1585 = _1576 + 3u;
        half4 _1608 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1576] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1576] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1579] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1579] >> 16u)).x)));
        float2 _1611 = float2(_1608.xy * _832);
        float2 _1617 = float2(_1608.zw * _839);
        half4 _1642 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1582] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1582] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1585] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1585] >> 16u)).x)));
        float2 _1645 = float2(_1642.xy * _868);
        float2 _1652 = float2(_1642.zw * _876);
        float _1656 = (_1652.x + _1652.y) + ((_1645.x + _1645.y) + ((_1617.x + _1617.y) + (_1611.x + _1611.y)));
        float _1657 = spvQuadSwap(_1656, 0u);
        float _1658 = _1656 + _1657;
        float _1659 = spvQuadSwap(_1658, 1u);
        uint _1662 = (_797 + 320u) >> 2u;
        uint _1665 = _1662 + 1u;
        uint _1668 = _1662 + 2u;
        uint _1671 = _1662 + 3u;
        half4 _1694 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1662] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1662] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1665] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1665] >> 16u)).x)));
        float2 _1697 = float2(_1694.xy * _832);
        float2 _1703 = float2(_1694.zw * _839);
        half4 _1728 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1668] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1668] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1671] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1671] >> 16u)).x)));
        float2 _1731 = float2(_1728.xy * _868);
        float2 _1738 = float2(_1728.zw * _876);
        float _1742 = (_1738.x + _1738.y) + ((_1731.x + _1731.y) + ((_1703.x + _1703.y) + (_1697.x + _1697.y)));
        float _1743 = spvQuadSwap(_1742, 0u);
        float _1744 = _1742 + _1743;
        float _1745 = spvQuadSwap(_1744, 1u);
        uint _1748 = (_797 + 352u) >> 2u;
        uint _1751 = _1748 + 1u;
        uint _1754 = _1748 + 2u;
        uint _1757 = _1748 + 3u;
        half4 _1780 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1748] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1748] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1751] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1751] >> 16u)).x)));
        float2 _1783 = float2(_1780.xy * _832);
        float2 _1789 = float2(_1780.zw * _839);
        half4 _1814 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1754] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1754] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1757] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1757] >> 16u)).x)));
        float2 _1817 = float2(_1814.xy * _868);
        float2 _1824 = float2(_1814.zw * _876);
        float _1828 = (_1824.x + _1824.y) + ((_1817.x + _1817.y) + ((_1789.x + _1789.y) + (_1783.x + _1783.y)));
        float _1829 = spvQuadSwap(_1828, 0u);
        float _1830 = _1828 + _1829;
        float _1831 = spvQuadSwap(_1830, 1u);
        uint _1834 = (_797 + 384u) >> 2u;
        uint _1837 = _1834 + 1u;
        uint _1840 = _1834 + 2u;
        uint _1843 = _1834 + 3u;
        half4 _1866 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1834] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1834] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1837] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1837] >> 16u)).x)));
        float2 _1869 = float2(_1866.xy * _832);
        float2 _1875 = float2(_1866.zw * _839);
        half4 _1900 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1840] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1840] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1843] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1843] >> 16u)).x)));
        float2 _1903 = float2(_1900.xy * _868);
        float2 _1910 = float2(_1900.zw * _876);
        float _1914 = (_1910.x + _1910.y) + ((_1903.x + _1903.y) + ((_1875.x + _1875.y) + (_1869.x + _1869.y)));
        float _1915 = spvQuadSwap(_1914, 0u);
        float _1916 = _1914 + _1915;
        float _1917 = spvQuadSwap(_1916, 1u);
        uint _1920 = (_797 + 416u) >> 2u;
        uint _1923 = _1920 + 1u;
        uint _1926 = _1920 + 2u;
        uint _1929 = _1920 + 3u;
        half4 _1952 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1920] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1920] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1923] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1923] >> 16u)).x)));
        float2 _1955 = float2(_1952.xy * _832);
        float2 _1961 = float2(_1952.zw * _839);
        half4 _1986 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1926] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1926] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1929] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1929] >> 16u)).x)));
        float2 _1989 = float2(_1986.xy * _868);
        float2 _1996 = float2(_1986.zw * _876);
        float _2000 = (_1996.x + _1996.y) + ((_1989.x + _1989.y) + ((_1961.x + _1961.y) + (_1955.x + _1955.y)));
        float _2001 = spvQuadSwap(_2000, 0u);
        float _2002 = _2000 + _2001;
        float _2003 = spvQuadSwap(_2002, 1u);
        uint _2006 = (_797 + 448u) >> 2u;
        uint _2009 = _2006 + 1u;
        uint _2012 = _2006 + 2u;
        uint _2015 = _2006 + 3u;
        half4 _2038 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2006] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2006] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2009] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2009] >> 16u)).x)));
        float2 _2041 = float2(_2038.xy * _832);
        float2 _2047 = float2(_2038.zw * _839);
        half4 _2072 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2012] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2012] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2015] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2015] >> 16u)).x)));
        float2 _2075 = float2(_2072.xy * _868);
        float2 _2082 = float2(_2072.zw * _876);
        float _2086 = (_2082.x + _2082.y) + ((_2075.x + _2075.y) + ((_2047.x + _2047.y) + (_2041.x + _2041.y)));
        float _2087 = spvQuadSwap(_2086, 0u);
        float _2088 = _2086 + _2087;
        float _2089 = spvQuadSwap(_2088, 1u);
        uint _2092 = (_797 + 480u) >> 2u;
        uint _2095 = _2092 + 1u;
        uint _2098 = _2092 + 2u;
        uint _2101 = _2092 + 3u;
        half4 _2124 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2092] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2092] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2095] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2095] >> 16u)).x)));
        float2 _2127 = float2(_2124.xy * _832);
        float2 _2133 = float2(_2124.zw * _839);
        half4 _2158 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2098] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2098] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2101] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2101] >> 16u)).x)));
        float2 _2161 = float2(_2158.xy * _868);
        float2 _2168 = float2(_2158.zw * _876);
        float _2172 = (_2168.x + _2168.y) + ((_2161.x + _2161.y) + ((_2133.x + _2133.y) + (_2127.x + _2127.y)));
        float _2173 = spvQuadSwap(_2172, 0u);
        float _2174 = _2172 + _2173;
        float _2175 = spvQuadSwap(_2174, 1u);
        if (all(_792 == uint2(0u)))
        {
            int4 _2222 = int4(rint((float4(_884 + _885, _970 + _971, _1056 + _1057, _1142 + _1143) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2250 = int4(rint((float4(_1228 + _1229, _1314 + _1315, _1400 + _1401, _1486 + _1487) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2278 = int4(rint((float4(_1572 + _1573, _1658 + _1659, _1744 + _1745, _1830 + _1831) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2306 = int4(rint((float4(_1916 + _1917, _2002 + _2003, _2088 + _2089, _2174 + _2175) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2334 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_197 / uint2(2u));
            uint4 _2340 = uint4(uint(_2334.x), uint(_2334.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2351 = ((((16u * _2340.x) + (61472u * _2340.y)) + _2340.z) + (132902464u * _2340.w)) >> 2u;
            ScratchBuffer._m0[_2351] = (((uint(clamp(_2222.x, -128, 127)) & 255u) | ((uint(clamp(_2222.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2222.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2222.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2351 + 1u] = (((uint(clamp(_2250.x, -128, 127)) & 255u) | ((uint(clamp(_2250.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2250.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2250.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2351 + 2u] = (((uint(clamp(_2278.x, -128, 127)) & 255u) | ((uint(clamp(_2278.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2278.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2278.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2351 + 3u] = (((uint(clamp(_2306.x, -128, 127)) & 255u) | ((uint(clamp(_2306.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2306.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2306.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

