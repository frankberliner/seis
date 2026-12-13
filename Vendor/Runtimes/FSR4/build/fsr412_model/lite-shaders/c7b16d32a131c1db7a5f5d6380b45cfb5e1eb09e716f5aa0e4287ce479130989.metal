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
        uint _179 = gl_LocalInvocationID.x >> 2u;
        uint2 _189 = uint2(((_179 % 8u) << 1u) | (gl_LocalInvocationID.x & 1u), ((_179 / 8u) << 1u) | ((gl_LocalInvocationID.x & 3u) >> 1u));
        uint2 _197 = _189 + uint2(gl_WorkGroupID.x * 16u, gl_WorkGroupID.y * 16u);
        bool _208;
        if (_197.x < MLSR_Optimized_Constants.width)
        {
            _208 = _197.y >= MLSR_Optimized_Constants.height;
        }
        else
        {
            _208 = true;
        }
        if (_208)
        {
            break;
        }
        float2 _215 = float2(_197);
        float2 _220 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + (_215 * MLSR_Optimized_Constants.inv_scale)) + MLSR_Optimized_Constants.jitter;
        int2 _222 = int2(floor(_220));
        int _223 = _222.x;
        int _224 = _223 + 1;
        int _225 = _222.y;
        int _226 = _225 + 1;
        uint _227 = uint(_223);
        uint _228 = uint(_225);
        int2 _239 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
        float3 _245 = r_input_color.read(uint2(uint2(clamp(int2(uint2(_227, _228)), int2(0), _239))), 0u).xyz * 1.0;
        uint _257 = uint(_224);
        float3 _265 = r_input_color.read(uint2(uint2(clamp(int2(uint2(_257, _228)), int2(0), _239))), 0u).xyz * 1.0;
        uint _277 = uint(_226);
        float3 _285 = r_input_color.read(uint2(uint2(clamp(int2(uint2(_227, _277)), int2(0), _239))), 0u).xyz * 1.0;
        float3 _304 = r_input_color.read(uint2(uint2(clamp(int2(uint2(_257, _277)), int2(0), _239))), 0u).xyz * 1.0;
        float _317 = _220.x;
        float _322 = MLSR_Optimized_Constants.scale.x * abs(float(_223) - _317);
        float _325 = exp((_322 * _322) * (-2.2634675502777099609375));
        float _329 = MLSR_Optimized_Constants.scale.x * abs(float(_224) - _317);
        float _332 = exp((_329 * _329) * (-2.2634675502777099609375));
        float _334 = _220.y;
        float _339 = MLSR_Optimized_Constants.scale.y * abs(float(_225) - _334);
        float _342 = exp((_339 * _339) * (-2.2634675502777099609375));
        float _346 = MLSR_Optimized_Constants.scale.y * abs(float(_226) - _334);
        float _349 = exp((_346 * _346) * (-2.2634675502777099609375));
        float _350 = _325 * _342;
        float _351 = _332 * _342;
        float _352 = _325 * _349;
        float _353 = _332 * _349;
        float _359 = precise::max(precise::max(precise::max(_350, _351), _352), _353);
        float3 _368 = ((((precise::max(log(float3(1.0) + (select(powr((_245 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _245 * float3(0.077399380505084991455078125), _245 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _350) + (precise::max(log(float3(1.0) + (select(powr((_265 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _265 * float3(0.077399380505084991455078125), _265 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _351)) + (precise::max(log(float3(1.0) + (select(powr((_285 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _285 * float3(0.077399380505084991455078125), _285 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _352)) + (precise::max(log(float3(1.0) + (select(powr((_304 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _304 * float3(0.077399380505084991455078125), _304 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _353)) / float3(((_350 + _351) + _352) + _353);
        float4 _372 = float4(_368, _359);
        float _373 = _359 * 0.100000001490116119384765625;
        float2 _382 = (r_velocity.read(uint2(_197), 0u).xy * MLSR_Optimized_Constants.mv_scale) - MLSR_Optimized_Constants.fMotionVectorJitterCancellation;
        float2 _401;
        bool _402;
        do
        {
            bool _392;
            if (!any(isnan(_382)))
            {
                _392 = any(isinf(_382));
            }
            else
            {
                _392 = true;
            }
            bool _398;
            if (!_392)
            {
                _398 = any(_382 > float2(1000000.0));
            }
            else
            {
                _398 = true;
            }
            if (_398)
            {
                _401 = float2(0.0);
                _402 = true;
                break;
            }
            _401 = _382;
            _402 = false;
            break;
        } while(false);
        float3 _425;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _425 = _372.xyz;
        }
        else
        {
            _425 = float3(0.0);
        }
        bool _435;
        if (!_402)
        {
            _435 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _435 = false;
        }
        float4 _627;
        float3 _628;
        if (_435)
        {
            float2 _439 = _215 + (float2((abs(_401.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _401.x, (abs(_401.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _401.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _440 = _439 + float2(0.5);
            float _444 = _439.x;
            bool _451;
            if (0.0 <= _444)
            {
                _451 = _444 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _451 = false;
            }
            bool _456;
            if (_451)
            {
                _456 = 0.0 <= _439.y;
            }
            else
            {
                _456 = false;
            }
            bool _463;
            if (_456)
            {
                _463 = _439.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _463 = false;
            }
            float4 _596;
            float3 _597;
            if (_463)
            {
                float2 _466 = floor(_439);
                float2 _467 = _466 + float2(0.5);
                float2 _468 = _440 - _467;
                float2 _469 = _468 * 0.5;
                float2 _473 = _468 * (float2(-0.5) + (_468 * (float2(1.0) - _469)));
                float2 _474 = _468 * _468;
                float2 _475 = _468 * 1.5;
                float2 _482 = _468 * (float2(0.5) + (_468 * (float2(2.0) - _475)));
                float2 _484 = _474 * (float2(-0.5) + _469);
                float2 _485 = (float2(1.0) + (_474 * (float2(-2.5) + _475))) + _482;
                float2 _490 = (_466 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _491 = (_466 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _492 = (_467 + (_482 / _485)) / MLSR_Optimized_Constants.tex_size;
                float _495 = _490.x;
                float _496 = _490.y;
                float _501 = _473.x;
                float _503 = _473.y;
                float _513 = _485.x;
                float _519 = _491.x;
                float _525 = _484.x;
                float _538 = _485.y;
                float _562 = _491.y;
                float _569 = _484.y;
                float3 _590 = (((((((((float3(r_history_color.sample(g_history_sampler, _490, level(0.0)).xyz) * _501) * _503) + ((float3(r_history_color.sample(g_history_sampler, float2(_492.x, _496), level(0.0)).xyz) * _513) * _503)) + ((float3(r_history_color.sample(g_history_sampler, float2(_519, _496), level(0.0)).xyz) * _525) * _503)) + ((float3(r_history_color.sample(g_history_sampler, float2(_495, _492.y), level(0.0)).xyz) * _501) * _538)) + ((float3(r_history_color.sample(g_history_sampler, _492, level(0.0)).xyz) * _513) * _538)) + ((float3(r_history_color.sample(g_history_sampler, float2(_519, _492.y), level(0.0)).xyz) * _525) * _538)) + ((float3(r_history_color.sample(g_history_sampler, float2(_495, _562), level(0.0)).xyz) * _501) * _569)) + ((float3(r_history_color.sample(g_history_sampler, float2(_492.x, _562), level(0.0)).xyz) * _513) * _569)) + ((float3(r_history_color.sample(g_history_sampler, _491, level(0.0)).xyz) * _525) * _569);
                _596 = float4(r_recurrent_0.sample(g_history_sampler, (_440 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _597 = _590;
            }
            else
            {
                _596 = float4(0.0);
                _597 = _425;
            }
            float3 _603 = precise::max((exp(precise::max(_597, float3(0.0)) * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0));
            float3 _610 = select((powr(_603, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), _603 * 12.9200000762939453125, _603 < float3(0.003130800090730190277099609375)) * 1.0;
            _627 = _596;
            _628 = (_372.xyz * _373) + (precise::max(log(float3(1.0) + (select(powr((_610 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _610 * float3(0.077399380505084991455078125), _610 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * (1.0 - _373));
        }
        else
        {
            _627 = float4(0.0);
            _628 = _425;
        }
        rw_reprojected_color.write(half3(_628).xyzz, uint2(_197));
        float _635 = ((_368.x * 0.2125999927520751953125) + (_368.y * 0.715200006961822509765625)) + (_368.z * 0.072200000286102294921875);
        float _645 = ((_628.x * 0.2125999927520751953125) + (_628.y * 0.715200006961822509765625)) + (_628.z * 0.072200000286102294921875);
        half4 _668 = half4((half(2.0) * half(_635)) - half(1.0), (half(2.0) * half(_645)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_368.z - _635) - (_628.z - _645)), 2.0) + powr(0.635001242160797119140625 * ((_368.x - _635) - (_628.x - _645)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_627.x)) - half(1.0));
        half4 _681 = half4((half(2.0) * half(_627.y)) - half(1.0), (half(2.0) * half(_627.z)) - half(1.0), (half(2.0) * half(_627.w)) - half(1.0), half(0.0));
        uint2 _682 = _189 % uint2(2u);
        uint _687 = (16u * _682.x) + (512u * _682.y);
        uint _688 = _687 >> 2u;
        uint _691 = _688 + 1u;
        uint _694 = _688 + 2u;
        uint _697 = _688 + 3u;
        half4 _720 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_688] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_688] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_691] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_691] >> 16u)).x)));
        half2 _722 = _668.xy;
        float2 _724 = float2(_720.xy * _722);
        half2 _729 = _668.zw;
        float2 _731 = float2(_720.zw * _729);
        half4 _756 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_694] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_694] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_697] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_697] >> 16u)).x)));
        half2 _758 = _681.xy;
        float2 _760 = float2(_756.xy * _758);
        half2 _766 = _681.zw;
        float2 _768 = float2(_756.zw * _766);
        float _772 = (_768.x + _768.y) + ((_760.x + _760.y) + ((_731.x + _731.y) + (_724.x + _724.y)));
        float _773 = spvQuadSwap(_772, 0u);
        float _774 = _772 + _773;
        float _775 = spvQuadSwap(_774, 1u);
        uint _778 = (_687 + 32u) >> 2u;
        uint _781 = _778 + 1u;
        uint _784 = _778 + 2u;
        uint _787 = _778 + 3u;
        half4 _810 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_778] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_778] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_781] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_781] >> 16u)).x)));
        float2 _813 = float2(_810.xy * _722);
        float2 _819 = float2(_810.zw * _729);
        half4 _844 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_784] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_784] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_787] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_787] >> 16u)).x)));
        float2 _847 = float2(_844.xy * _758);
        float2 _854 = float2(_844.zw * _766);
        float _858 = (_854.x + _854.y) + ((_847.x + _847.y) + ((_819.x + _819.y) + (_813.x + _813.y)));
        float _859 = spvQuadSwap(_858, 0u);
        float _860 = _858 + _859;
        float _861 = spvQuadSwap(_860, 1u);
        uint _864 = (_687 + 64u) >> 2u;
        uint _867 = _864 + 1u;
        uint _870 = _864 + 2u;
        uint _873 = _864 + 3u;
        half4 _896 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_864] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_864] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_867] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_867] >> 16u)).x)));
        float2 _899 = float2(_896.xy * _722);
        float2 _905 = float2(_896.zw * _729);
        half4 _930 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_870] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_870] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_873] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_873] >> 16u)).x)));
        float2 _933 = float2(_930.xy * _758);
        float2 _940 = float2(_930.zw * _766);
        float _944 = (_940.x + _940.y) + ((_933.x + _933.y) + ((_905.x + _905.y) + (_899.x + _899.y)));
        float _945 = spvQuadSwap(_944, 0u);
        float _946 = _944 + _945;
        float _947 = spvQuadSwap(_946, 1u);
        uint _950 = (_687 + 96u) >> 2u;
        uint _953 = _950 + 1u;
        uint _956 = _950 + 2u;
        uint _959 = _950 + 3u;
        half4 _982 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_950] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_950] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_953] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_953] >> 16u)).x)));
        float2 _985 = float2(_982.xy * _722);
        float2 _991 = float2(_982.zw * _729);
        half4 _1016 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_956] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_956] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_959] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_959] >> 16u)).x)));
        float2 _1019 = float2(_1016.xy * _758);
        float2 _1026 = float2(_1016.zw * _766);
        float _1030 = (_1026.x + _1026.y) + ((_1019.x + _1019.y) + ((_991.x + _991.y) + (_985.x + _985.y)));
        float _1031 = spvQuadSwap(_1030, 0u);
        float _1032 = _1030 + _1031;
        float _1033 = spvQuadSwap(_1032, 1u);
        uint _1036 = (_687 + 128u) >> 2u;
        uint _1039 = _1036 + 1u;
        uint _1042 = _1036 + 2u;
        uint _1045 = _1036 + 3u;
        half4 _1068 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1036] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1036] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1039] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1039] >> 16u)).x)));
        float2 _1071 = float2(_1068.xy * _722);
        float2 _1077 = float2(_1068.zw * _729);
        half4 _1102 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1042] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1042] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1045] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1045] >> 16u)).x)));
        float2 _1105 = float2(_1102.xy * _758);
        float2 _1112 = float2(_1102.zw * _766);
        float _1116 = (_1112.x + _1112.y) + ((_1105.x + _1105.y) + ((_1077.x + _1077.y) + (_1071.x + _1071.y)));
        float _1117 = spvQuadSwap(_1116, 0u);
        float _1118 = _1116 + _1117;
        float _1119 = spvQuadSwap(_1118, 1u);
        uint _1122 = (_687 + 160u) >> 2u;
        uint _1125 = _1122 + 1u;
        uint _1128 = _1122 + 2u;
        uint _1131 = _1122 + 3u;
        half4 _1154 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1122] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1122] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1125] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1125] >> 16u)).x)));
        float2 _1157 = float2(_1154.xy * _722);
        float2 _1163 = float2(_1154.zw * _729);
        half4 _1188 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1128] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1128] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1131] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1131] >> 16u)).x)));
        float2 _1191 = float2(_1188.xy * _758);
        float2 _1198 = float2(_1188.zw * _766);
        float _1202 = (_1198.x + _1198.y) + ((_1191.x + _1191.y) + ((_1163.x + _1163.y) + (_1157.x + _1157.y)));
        float _1203 = spvQuadSwap(_1202, 0u);
        float _1204 = _1202 + _1203;
        float _1205 = spvQuadSwap(_1204, 1u);
        uint _1208 = (_687 + 192u) >> 2u;
        uint _1211 = _1208 + 1u;
        uint _1214 = _1208 + 2u;
        uint _1217 = _1208 + 3u;
        half4 _1240 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1208] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1208] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1211] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1211] >> 16u)).x)));
        float2 _1243 = float2(_1240.xy * _722);
        float2 _1249 = float2(_1240.zw * _729);
        half4 _1274 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1214] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1214] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1217] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1217] >> 16u)).x)));
        float2 _1277 = float2(_1274.xy * _758);
        float2 _1284 = float2(_1274.zw * _766);
        float _1288 = (_1284.x + _1284.y) + ((_1277.x + _1277.y) + ((_1249.x + _1249.y) + (_1243.x + _1243.y)));
        float _1289 = spvQuadSwap(_1288, 0u);
        float _1290 = _1288 + _1289;
        float _1291 = spvQuadSwap(_1290, 1u);
        uint _1294 = (_687 + 224u) >> 2u;
        uint _1297 = _1294 + 1u;
        uint _1300 = _1294 + 2u;
        uint _1303 = _1294 + 3u;
        half4 _1326 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1294] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1294] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1297] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1297] >> 16u)).x)));
        float2 _1329 = float2(_1326.xy * _722);
        float2 _1335 = float2(_1326.zw * _729);
        half4 _1360 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1300] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1300] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1303] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1303] >> 16u)).x)));
        float2 _1363 = float2(_1360.xy * _758);
        float2 _1370 = float2(_1360.zw * _766);
        float _1374 = (_1370.x + _1370.y) + ((_1363.x + _1363.y) + ((_1335.x + _1335.y) + (_1329.x + _1329.y)));
        float _1375 = spvQuadSwap(_1374, 0u);
        float _1376 = _1374 + _1375;
        float _1377 = spvQuadSwap(_1376, 1u);
        uint _1380 = (_687 + 256u) >> 2u;
        uint _1383 = _1380 + 1u;
        uint _1386 = _1380 + 2u;
        uint _1389 = _1380 + 3u;
        half4 _1412 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1380] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1380] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1383] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1383] >> 16u)).x)));
        float2 _1415 = float2(_1412.xy * _722);
        float2 _1421 = float2(_1412.zw * _729);
        half4 _1446 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1386] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1386] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1389] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1389] >> 16u)).x)));
        float2 _1449 = float2(_1446.xy * _758);
        float2 _1456 = float2(_1446.zw * _766);
        float _1460 = (_1456.x + _1456.y) + ((_1449.x + _1449.y) + ((_1421.x + _1421.y) + (_1415.x + _1415.y)));
        float _1461 = spvQuadSwap(_1460, 0u);
        float _1462 = _1460 + _1461;
        float _1463 = spvQuadSwap(_1462, 1u);
        uint _1466 = (_687 + 288u) >> 2u;
        uint _1469 = _1466 + 1u;
        uint _1472 = _1466 + 2u;
        uint _1475 = _1466 + 3u;
        half4 _1498 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1466] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1466] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1469] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1469] >> 16u)).x)));
        float2 _1501 = float2(_1498.xy * _722);
        float2 _1507 = float2(_1498.zw * _729);
        half4 _1532 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1472] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1472] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1475] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1475] >> 16u)).x)));
        float2 _1535 = float2(_1532.xy * _758);
        float2 _1542 = float2(_1532.zw * _766);
        float _1546 = (_1542.x + _1542.y) + ((_1535.x + _1535.y) + ((_1507.x + _1507.y) + (_1501.x + _1501.y)));
        float _1547 = spvQuadSwap(_1546, 0u);
        float _1548 = _1546 + _1547;
        float _1549 = spvQuadSwap(_1548, 1u);
        uint _1552 = (_687 + 320u) >> 2u;
        uint _1555 = _1552 + 1u;
        uint _1558 = _1552 + 2u;
        uint _1561 = _1552 + 3u;
        half4 _1584 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1552] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1552] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1555] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1555] >> 16u)).x)));
        float2 _1587 = float2(_1584.xy * _722);
        float2 _1593 = float2(_1584.zw * _729);
        half4 _1618 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1558] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1558] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1561] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1561] >> 16u)).x)));
        float2 _1621 = float2(_1618.xy * _758);
        float2 _1628 = float2(_1618.zw * _766);
        float _1632 = (_1628.x + _1628.y) + ((_1621.x + _1621.y) + ((_1593.x + _1593.y) + (_1587.x + _1587.y)));
        float _1633 = spvQuadSwap(_1632, 0u);
        float _1634 = _1632 + _1633;
        float _1635 = spvQuadSwap(_1634, 1u);
        uint _1638 = (_687 + 352u) >> 2u;
        uint _1641 = _1638 + 1u;
        uint _1644 = _1638 + 2u;
        uint _1647 = _1638 + 3u;
        half4 _1670 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1638] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1638] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1641] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1641] >> 16u)).x)));
        float2 _1673 = float2(_1670.xy * _722);
        float2 _1679 = float2(_1670.zw * _729);
        half4 _1704 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1644] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1644] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1647] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1647] >> 16u)).x)));
        float2 _1707 = float2(_1704.xy * _758);
        float2 _1714 = float2(_1704.zw * _766);
        float _1718 = (_1714.x + _1714.y) + ((_1707.x + _1707.y) + ((_1679.x + _1679.y) + (_1673.x + _1673.y)));
        float _1719 = spvQuadSwap(_1718, 0u);
        float _1720 = _1718 + _1719;
        float _1721 = spvQuadSwap(_1720, 1u);
        uint _1724 = (_687 + 384u) >> 2u;
        uint _1727 = _1724 + 1u;
        uint _1730 = _1724 + 2u;
        uint _1733 = _1724 + 3u;
        half4 _1756 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1724] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1724] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1727] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1727] >> 16u)).x)));
        float2 _1759 = float2(_1756.xy * _722);
        float2 _1765 = float2(_1756.zw * _729);
        half4 _1790 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1730] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1730] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1733] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1733] >> 16u)).x)));
        float2 _1793 = float2(_1790.xy * _758);
        float2 _1800 = float2(_1790.zw * _766);
        float _1804 = (_1800.x + _1800.y) + ((_1793.x + _1793.y) + ((_1765.x + _1765.y) + (_1759.x + _1759.y)));
        float _1805 = spvQuadSwap(_1804, 0u);
        float _1806 = _1804 + _1805;
        float _1807 = spvQuadSwap(_1806, 1u);
        uint _1810 = (_687 + 416u) >> 2u;
        uint _1813 = _1810 + 1u;
        uint _1816 = _1810 + 2u;
        uint _1819 = _1810 + 3u;
        half4 _1842 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1810] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1810] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1813] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1813] >> 16u)).x)));
        float2 _1845 = float2(_1842.xy * _722);
        float2 _1851 = float2(_1842.zw * _729);
        half4 _1876 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1816] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1816] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1819] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1819] >> 16u)).x)));
        float2 _1879 = float2(_1876.xy * _758);
        float2 _1886 = float2(_1876.zw * _766);
        float _1890 = (_1886.x + _1886.y) + ((_1879.x + _1879.y) + ((_1851.x + _1851.y) + (_1845.x + _1845.y)));
        float _1891 = spvQuadSwap(_1890, 0u);
        float _1892 = _1890 + _1891;
        float _1893 = spvQuadSwap(_1892, 1u);
        uint _1896 = (_687 + 448u) >> 2u;
        uint _1899 = _1896 + 1u;
        uint _1902 = _1896 + 2u;
        uint _1905 = _1896 + 3u;
        half4 _1928 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1896] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1896] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1899] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1899] >> 16u)).x)));
        float2 _1931 = float2(_1928.xy * _722);
        float2 _1937 = float2(_1928.zw * _729);
        half4 _1962 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1902] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1902] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1905] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1905] >> 16u)).x)));
        float2 _1965 = float2(_1962.xy * _758);
        float2 _1972 = float2(_1962.zw * _766);
        float _1976 = (_1972.x + _1972.y) + ((_1965.x + _1965.y) + ((_1937.x + _1937.y) + (_1931.x + _1931.y)));
        float _1977 = spvQuadSwap(_1976, 0u);
        float _1978 = _1976 + _1977;
        float _1979 = spvQuadSwap(_1978, 1u);
        uint _1982 = (_687 + 480u) >> 2u;
        uint _1985 = _1982 + 1u;
        uint _1988 = _1982 + 2u;
        uint _1991 = _1982 + 3u;
        half4 _2014 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1982] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1982] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1985] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1985] >> 16u)).x)));
        float2 _2017 = float2(_2014.xy * _722);
        float2 _2023 = float2(_2014.zw * _729);
        half4 _2048 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1988] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1988] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1991] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1991] >> 16u)).x)));
        float2 _2051 = float2(_2048.xy * _758);
        float2 _2058 = float2(_2048.zw * _766);
        float _2062 = (_2058.x + _2058.y) + ((_2051.x + _2051.y) + ((_2023.x + _2023.y) + (_2017.x + _2017.y)));
        float _2063 = spvQuadSwap(_2062, 0u);
        float _2064 = _2062 + _2063;
        float _2065 = spvQuadSwap(_2064, 1u);
        if (all(_682 == uint2(0u)))
        {
            int4 _2112 = int4(rint((float4(_774 + _775, _860 + _861, _946 + _947, _1032 + _1033) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2140 = int4(rint((float4(_1118 + _1119, _1204 + _1205, _1290 + _1291, _1376 + _1377) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2168 = int4(rint((float4(_1462 + _1463, _1548 + _1549, _1634 + _1635, _1720 + _1721) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2196 = int4(rint((float4(_1806 + _1807, _1892 + _1893, _1978 + _1979, _2064 + _2065) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2224 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_189 / uint2(2u));
            uint4 _2230 = uint4(uint(_2224.x), uint(_2224.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2241 = ((((16u * _2230.x) + (61472u * _2230.y)) + _2230.z) + (132902464u * _2230.w)) >> 2u;
            ScratchBuffer._m0[_2241] = (((uint(clamp(_2112.x, -128, 127)) & 255u) | ((uint(clamp(_2112.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2112.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2112.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2241 + 1u] = (((uint(clamp(_2140.x, -128, 127)) & 255u) | ((uint(clamp(_2140.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2140.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2140.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2241 + 2u] = (((uint(clamp(_2168.x, -128, 127)) & 255u) | ((uint(clamp(_2168.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2168.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2168.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2241 + 3u] = (((uint(clamp(_2196.x, -128, 127)) & 255u) | ((uint(clamp(_2196.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2196.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2196.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

