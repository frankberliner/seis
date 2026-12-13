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
        uint _178 = gl_LocalInvocationID.x >> 2u;
        uint2 _188 = uint2(((_178 % 8u) << 1u) | (gl_LocalInvocationID.x & 1u), ((_178 / 8u) << 1u) | ((gl_LocalInvocationID.x & 3u) >> 1u));
        uint2 _196 = _188 + uint2(gl_WorkGroupID.x * 16u, gl_WorkGroupID.y * 16u);
        bool _207;
        if (_196.x < MLSR_Optimized_Constants.width)
        {
            _207 = _196.y >= MLSR_Optimized_Constants.height;
        }
        else
        {
            _207 = true;
        }
        if (_207)
        {
            break;
        }
        float2 _214 = float2(_196);
        float2 _219 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + (_214 * MLSR_Optimized_Constants.inv_scale)) + MLSR_Optimized_Constants.jitter;
        int2 _221 = int2(floor(_219));
        int _222 = _221.x;
        int _223 = _222 + 1;
        int _224 = _221.y;
        int _225 = _224 + 1;
        uint _226 = uint(_222);
        uint _227 = uint(_224);
        int2 _238 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
        float3 _244 = r_input_color.read(uint2(uint2(clamp(int2(uint2(_226, _227)), int2(0), _238))), 0u).xyz * 1.0;
        uint _256 = uint(_223);
        float3 _264 = r_input_color.read(uint2(uint2(clamp(int2(uint2(_256, _227)), int2(0), _238))), 0u).xyz * 1.0;
        uint _276 = uint(_225);
        float3 _284 = r_input_color.read(uint2(uint2(clamp(int2(uint2(_226, _276)), int2(0), _238))), 0u).xyz * 1.0;
        float3 _303 = r_input_color.read(uint2(uint2(clamp(int2(uint2(_256, _276)), int2(0), _238))), 0u).xyz * 1.0;
        float _316 = _219.x;
        float _321 = MLSR_Optimized_Constants.scale.x * abs(float(_222) - _316);
        float _324 = exp((_321 * _321) * (-2.2634675502777099609375));
        float _328 = MLSR_Optimized_Constants.scale.x * abs(float(_223) - _316);
        float _331 = exp((_328 * _328) * (-2.2634675502777099609375));
        float _333 = _219.y;
        float _338 = MLSR_Optimized_Constants.scale.y * abs(float(_224) - _333);
        float _341 = exp((_338 * _338) * (-2.2634675502777099609375));
        float _345 = MLSR_Optimized_Constants.scale.y * abs(float(_225) - _333);
        float _348 = exp((_345 * _345) * (-2.2634675502777099609375));
        float _349 = _324 * _341;
        float _350 = _331 * _341;
        float _351 = _324 * _348;
        float _352 = _331 * _348;
        float _358 = precise::max(precise::max(precise::max(_349, _350), _351), _352);
        float3 _367 = ((((precise::max(log(float3(1.0) + (select(powr((_244 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _244 * float3(0.077399380505084991455078125), _244 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _349) + (precise::max(log(float3(1.0) + (select(powr((_264 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _264 * float3(0.077399380505084991455078125), _264 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _350)) + (precise::max(log(float3(1.0) + (select(powr((_284 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _284 * float3(0.077399380505084991455078125), _284 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _351)) + (precise::max(log(float3(1.0) + (select(powr((_303 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _303 * float3(0.077399380505084991455078125), _303 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _352)) / float3(((_349 + _350) + _351) + _352);
        float4 _371 = float4(_367, _358);
        float _372 = _358 * 0.100000001490116119384765625;
        float2 _378 = r_velocity.read(uint2(_196), 0u).xy * MLSR_Optimized_Constants.mv_scale;
        float2 _397;
        bool _398;
        do
        {
            bool _388;
            if (!any(isnan(_378)))
            {
                _388 = any(isinf(_378));
            }
            else
            {
                _388 = true;
            }
            bool _394;
            if (!_388)
            {
                _394 = any(_378 > float2(1000000.0));
            }
            else
            {
                _394 = true;
            }
            if (_394)
            {
                _397 = float2(0.0);
                _398 = true;
                break;
            }
            _397 = _378;
            _398 = false;
            break;
        } while(false);
        float3 _421;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _421 = _371.xyz;
        }
        else
        {
            _421 = float3(0.0);
        }
        bool _431;
        if (!_398)
        {
            _431 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _431 = false;
        }
        float4 _623;
        float3 _624;
        if (_431)
        {
            float2 _435 = _214 + (float2((abs(_397.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _397.x, (abs(_397.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _397.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _436 = _435 + float2(0.5);
            float _440 = _435.x;
            bool _447;
            if (0.0 <= _440)
            {
                _447 = _440 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _447 = false;
            }
            bool _452;
            if (_447)
            {
                _452 = 0.0 <= _435.y;
            }
            else
            {
                _452 = false;
            }
            bool _459;
            if (_452)
            {
                _459 = _435.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _459 = false;
            }
            float4 _592;
            float3 _593;
            if (_459)
            {
                float2 _462 = floor(_435);
                float2 _463 = _462 + float2(0.5);
                float2 _464 = _436 - _463;
                float2 _465 = _464 * 0.5;
                float2 _469 = _464 * (float2(-0.5) + (_464 * (float2(1.0) - _465)));
                float2 _470 = _464 * _464;
                float2 _471 = _464 * 1.5;
                float2 _478 = _464 * (float2(0.5) + (_464 * (float2(2.0) - _471)));
                float2 _480 = _470 * (float2(-0.5) + _465);
                float2 _481 = (float2(1.0) + (_470 * (float2(-2.5) + _471))) + _478;
                float2 _486 = (_462 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _487 = (_462 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _488 = (_463 + (_478 / _481)) / MLSR_Optimized_Constants.tex_size;
                float _491 = _486.x;
                float _492 = _486.y;
                float _497 = _469.x;
                float _499 = _469.y;
                float _509 = _481.x;
                float _515 = _487.x;
                float _521 = _480.x;
                float _534 = _481.y;
                float _558 = _487.y;
                float _565 = _480.y;
                float3 _586 = (((((((((float3(r_history_color.sample(g_history_sampler, _486, level(0.0)).xyz) * _497) * _499) + ((float3(r_history_color.sample(g_history_sampler, float2(_488.x, _492), level(0.0)).xyz) * _509) * _499)) + ((float3(r_history_color.sample(g_history_sampler, float2(_515, _492), level(0.0)).xyz) * _521) * _499)) + ((float3(r_history_color.sample(g_history_sampler, float2(_491, _488.y), level(0.0)).xyz) * _497) * _534)) + ((float3(r_history_color.sample(g_history_sampler, _488, level(0.0)).xyz) * _509) * _534)) + ((float3(r_history_color.sample(g_history_sampler, float2(_515, _488.y), level(0.0)).xyz) * _521) * _534)) + ((float3(r_history_color.sample(g_history_sampler, float2(_491, _558), level(0.0)).xyz) * _497) * _565)) + ((float3(r_history_color.sample(g_history_sampler, float2(_488.x, _558), level(0.0)).xyz) * _509) * _565)) + ((float3(r_history_color.sample(g_history_sampler, _487, level(0.0)).xyz) * _521) * _565);
                _592 = float4(r_recurrent_0.sample(g_history_sampler, (_436 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _593 = _586;
            }
            else
            {
                _592 = float4(0.0);
                _593 = _421;
            }
            float3 _599 = precise::max((exp(precise::max(_593, float3(0.0)) * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0));
            float3 _606 = select((powr(_599, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), _599 * 12.9200000762939453125, _599 < float3(0.003130800090730190277099609375)) * 1.0;
            _623 = _592;
            _624 = (_371.xyz * _372) + (precise::max(log(float3(1.0) + (select(powr((_606 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _606 * float3(0.077399380505084991455078125), _606 < float3(0.040449999272823333740234375)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * (1.0 - _372));
        }
        else
        {
            _623 = float4(0.0);
            _624 = _421;
        }
        rw_reprojected_color.write(half3(_624).xyzz, uint2(_196));
        float _631 = ((_367.x * 0.2125999927520751953125) + (_367.y * 0.715200006961822509765625)) + (_367.z * 0.072200000286102294921875);
        float _641 = ((_624.x * 0.2125999927520751953125) + (_624.y * 0.715200006961822509765625)) + (_624.z * 0.072200000286102294921875);
        half4 _664 = half4((half(2.0) * half(_631)) - half(1.0), (half(2.0) * half(_641)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_367.z - _631) - (_624.z - _641)), 2.0) + powr(0.635001242160797119140625 * ((_367.x - _631) - (_624.x - _641)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_623.x)) - half(1.0));
        half4 _677 = half4((half(2.0) * half(_623.y)) - half(1.0), (half(2.0) * half(_623.z)) - half(1.0), (half(2.0) * half(_623.w)) - half(1.0), half(0.0));
        uint2 _678 = _188 % uint2(2u);
        uint _683 = (16u * _678.x) + (512u * _678.y);
        uint _684 = _683 >> 2u;
        uint _687 = _684 + 1u;
        uint _690 = _684 + 2u;
        uint _693 = _684 + 3u;
        half4 _716 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_684] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_684] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_687] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_687] >> 16u)).x)));
        half2 _718 = _664.xy;
        float2 _720 = float2(_716.xy * _718);
        half2 _725 = _664.zw;
        float2 _727 = float2(_716.zw * _725);
        half4 _752 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_690] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_690] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_693] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_693] >> 16u)).x)));
        half2 _754 = _677.xy;
        float2 _756 = float2(_752.xy * _754);
        half2 _762 = _677.zw;
        float2 _764 = float2(_752.zw * _762);
        float _768 = (_764.x + _764.y) + ((_756.x + _756.y) + ((_727.x + _727.y) + (_720.x + _720.y)));
        float _769 = spvQuadSwap(_768, 0u);
        float _770 = _768 + _769;
        float _771 = spvQuadSwap(_770, 1u);
        uint _774 = (_683 + 32u) >> 2u;
        uint _777 = _774 + 1u;
        uint _780 = _774 + 2u;
        uint _783 = _774 + 3u;
        half4 _806 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_774] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_774] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_777] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_777] >> 16u)).x)));
        float2 _809 = float2(_806.xy * _718);
        float2 _815 = float2(_806.zw * _725);
        half4 _840 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_780] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_780] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_783] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_783] >> 16u)).x)));
        float2 _843 = float2(_840.xy * _754);
        float2 _850 = float2(_840.zw * _762);
        float _854 = (_850.x + _850.y) + ((_843.x + _843.y) + ((_815.x + _815.y) + (_809.x + _809.y)));
        float _855 = spvQuadSwap(_854, 0u);
        float _856 = _854 + _855;
        float _857 = spvQuadSwap(_856, 1u);
        uint _860 = (_683 + 64u) >> 2u;
        uint _863 = _860 + 1u;
        uint _866 = _860 + 2u;
        uint _869 = _860 + 3u;
        half4 _892 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_860] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_860] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_863] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_863] >> 16u)).x)));
        float2 _895 = float2(_892.xy * _718);
        float2 _901 = float2(_892.zw * _725);
        half4 _926 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_866] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_866] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_869] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_869] >> 16u)).x)));
        float2 _929 = float2(_926.xy * _754);
        float2 _936 = float2(_926.zw * _762);
        float _940 = (_936.x + _936.y) + ((_929.x + _929.y) + ((_901.x + _901.y) + (_895.x + _895.y)));
        float _941 = spvQuadSwap(_940, 0u);
        float _942 = _940 + _941;
        float _943 = spvQuadSwap(_942, 1u);
        uint _946 = (_683 + 96u) >> 2u;
        uint _949 = _946 + 1u;
        uint _952 = _946 + 2u;
        uint _955 = _946 + 3u;
        half4 _978 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_946] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_946] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_949] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_949] >> 16u)).x)));
        float2 _981 = float2(_978.xy * _718);
        float2 _987 = float2(_978.zw * _725);
        half4 _1012 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_952] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_952] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_955] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_955] >> 16u)).x)));
        float2 _1015 = float2(_1012.xy * _754);
        float2 _1022 = float2(_1012.zw * _762);
        float _1026 = (_1022.x + _1022.y) + ((_1015.x + _1015.y) + ((_987.x + _987.y) + (_981.x + _981.y)));
        float _1027 = spvQuadSwap(_1026, 0u);
        float _1028 = _1026 + _1027;
        float _1029 = spvQuadSwap(_1028, 1u);
        uint _1032 = (_683 + 128u) >> 2u;
        uint _1035 = _1032 + 1u;
        uint _1038 = _1032 + 2u;
        uint _1041 = _1032 + 3u;
        half4 _1064 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1032] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1032] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1035] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1035] >> 16u)).x)));
        float2 _1067 = float2(_1064.xy * _718);
        float2 _1073 = float2(_1064.zw * _725);
        half4 _1098 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1038] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1038] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1041] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1041] >> 16u)).x)));
        float2 _1101 = float2(_1098.xy * _754);
        float2 _1108 = float2(_1098.zw * _762);
        float _1112 = (_1108.x + _1108.y) + ((_1101.x + _1101.y) + ((_1073.x + _1073.y) + (_1067.x + _1067.y)));
        float _1113 = spvQuadSwap(_1112, 0u);
        float _1114 = _1112 + _1113;
        float _1115 = spvQuadSwap(_1114, 1u);
        uint _1118 = (_683 + 160u) >> 2u;
        uint _1121 = _1118 + 1u;
        uint _1124 = _1118 + 2u;
        uint _1127 = _1118 + 3u;
        half4 _1150 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1118] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1118] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1121] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1121] >> 16u)).x)));
        float2 _1153 = float2(_1150.xy * _718);
        float2 _1159 = float2(_1150.zw * _725);
        half4 _1184 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1124] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1124] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1127] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1127] >> 16u)).x)));
        float2 _1187 = float2(_1184.xy * _754);
        float2 _1194 = float2(_1184.zw * _762);
        float _1198 = (_1194.x + _1194.y) + ((_1187.x + _1187.y) + ((_1159.x + _1159.y) + (_1153.x + _1153.y)));
        float _1199 = spvQuadSwap(_1198, 0u);
        float _1200 = _1198 + _1199;
        float _1201 = spvQuadSwap(_1200, 1u);
        uint _1204 = (_683 + 192u) >> 2u;
        uint _1207 = _1204 + 1u;
        uint _1210 = _1204 + 2u;
        uint _1213 = _1204 + 3u;
        half4 _1236 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1204] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1204] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1207] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1207] >> 16u)).x)));
        float2 _1239 = float2(_1236.xy * _718);
        float2 _1245 = float2(_1236.zw * _725);
        half4 _1270 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1210] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1210] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1213] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1213] >> 16u)).x)));
        float2 _1273 = float2(_1270.xy * _754);
        float2 _1280 = float2(_1270.zw * _762);
        float _1284 = (_1280.x + _1280.y) + ((_1273.x + _1273.y) + ((_1245.x + _1245.y) + (_1239.x + _1239.y)));
        float _1285 = spvQuadSwap(_1284, 0u);
        float _1286 = _1284 + _1285;
        float _1287 = spvQuadSwap(_1286, 1u);
        uint _1290 = (_683 + 224u) >> 2u;
        uint _1293 = _1290 + 1u;
        uint _1296 = _1290 + 2u;
        uint _1299 = _1290 + 3u;
        half4 _1322 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1290] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1290] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1293] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1293] >> 16u)).x)));
        float2 _1325 = float2(_1322.xy * _718);
        float2 _1331 = float2(_1322.zw * _725);
        half4 _1356 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1296] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1296] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1299] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1299] >> 16u)).x)));
        float2 _1359 = float2(_1356.xy * _754);
        float2 _1366 = float2(_1356.zw * _762);
        float _1370 = (_1366.x + _1366.y) + ((_1359.x + _1359.y) + ((_1331.x + _1331.y) + (_1325.x + _1325.y)));
        float _1371 = spvQuadSwap(_1370, 0u);
        float _1372 = _1370 + _1371;
        float _1373 = spvQuadSwap(_1372, 1u);
        uint _1376 = (_683 + 256u) >> 2u;
        uint _1379 = _1376 + 1u;
        uint _1382 = _1376 + 2u;
        uint _1385 = _1376 + 3u;
        half4 _1408 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1376] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1376] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1379] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1379] >> 16u)).x)));
        float2 _1411 = float2(_1408.xy * _718);
        float2 _1417 = float2(_1408.zw * _725);
        half4 _1442 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1382] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1382] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1385] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1385] >> 16u)).x)));
        float2 _1445 = float2(_1442.xy * _754);
        float2 _1452 = float2(_1442.zw * _762);
        float _1456 = (_1452.x + _1452.y) + ((_1445.x + _1445.y) + ((_1417.x + _1417.y) + (_1411.x + _1411.y)));
        float _1457 = spvQuadSwap(_1456, 0u);
        float _1458 = _1456 + _1457;
        float _1459 = spvQuadSwap(_1458, 1u);
        uint _1462 = (_683 + 288u) >> 2u;
        uint _1465 = _1462 + 1u;
        uint _1468 = _1462 + 2u;
        uint _1471 = _1462 + 3u;
        half4 _1494 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1462] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1462] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1465] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1465] >> 16u)).x)));
        float2 _1497 = float2(_1494.xy * _718);
        float2 _1503 = float2(_1494.zw * _725);
        half4 _1528 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1468] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1468] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1471] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1471] >> 16u)).x)));
        float2 _1531 = float2(_1528.xy * _754);
        float2 _1538 = float2(_1528.zw * _762);
        float _1542 = (_1538.x + _1538.y) + ((_1531.x + _1531.y) + ((_1503.x + _1503.y) + (_1497.x + _1497.y)));
        float _1543 = spvQuadSwap(_1542, 0u);
        float _1544 = _1542 + _1543;
        float _1545 = spvQuadSwap(_1544, 1u);
        uint _1548 = (_683 + 320u) >> 2u;
        uint _1551 = _1548 + 1u;
        uint _1554 = _1548 + 2u;
        uint _1557 = _1548 + 3u;
        half4 _1580 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1548] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1548] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1551] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1551] >> 16u)).x)));
        float2 _1583 = float2(_1580.xy * _718);
        float2 _1589 = float2(_1580.zw * _725);
        half4 _1614 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1554] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1554] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1557] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1557] >> 16u)).x)));
        float2 _1617 = float2(_1614.xy * _754);
        float2 _1624 = float2(_1614.zw * _762);
        float _1628 = (_1624.x + _1624.y) + ((_1617.x + _1617.y) + ((_1589.x + _1589.y) + (_1583.x + _1583.y)));
        float _1629 = spvQuadSwap(_1628, 0u);
        float _1630 = _1628 + _1629;
        float _1631 = spvQuadSwap(_1630, 1u);
        uint _1634 = (_683 + 352u) >> 2u;
        uint _1637 = _1634 + 1u;
        uint _1640 = _1634 + 2u;
        uint _1643 = _1634 + 3u;
        half4 _1666 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1634] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1634] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1637] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1637] >> 16u)).x)));
        float2 _1669 = float2(_1666.xy * _718);
        float2 _1675 = float2(_1666.zw * _725);
        half4 _1700 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1640] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1640] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1643] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1643] >> 16u)).x)));
        float2 _1703 = float2(_1700.xy * _754);
        float2 _1710 = float2(_1700.zw * _762);
        float _1714 = (_1710.x + _1710.y) + ((_1703.x + _1703.y) + ((_1675.x + _1675.y) + (_1669.x + _1669.y)));
        float _1715 = spvQuadSwap(_1714, 0u);
        float _1716 = _1714 + _1715;
        float _1717 = spvQuadSwap(_1716, 1u);
        uint _1720 = (_683 + 384u) >> 2u;
        uint _1723 = _1720 + 1u;
        uint _1726 = _1720 + 2u;
        uint _1729 = _1720 + 3u;
        half4 _1752 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1720] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1720] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1723] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1723] >> 16u)).x)));
        float2 _1755 = float2(_1752.xy * _718);
        float2 _1761 = float2(_1752.zw * _725);
        half4 _1786 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1726] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1726] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1729] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1729] >> 16u)).x)));
        float2 _1789 = float2(_1786.xy * _754);
        float2 _1796 = float2(_1786.zw * _762);
        float _1800 = (_1796.x + _1796.y) + ((_1789.x + _1789.y) + ((_1761.x + _1761.y) + (_1755.x + _1755.y)));
        float _1801 = spvQuadSwap(_1800, 0u);
        float _1802 = _1800 + _1801;
        float _1803 = spvQuadSwap(_1802, 1u);
        uint _1806 = (_683 + 416u) >> 2u;
        uint _1809 = _1806 + 1u;
        uint _1812 = _1806 + 2u;
        uint _1815 = _1806 + 3u;
        half4 _1838 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1806] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1806] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1809] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1809] >> 16u)).x)));
        float2 _1841 = float2(_1838.xy * _718);
        float2 _1847 = float2(_1838.zw * _725);
        half4 _1872 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1812] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1812] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1815] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1815] >> 16u)).x)));
        float2 _1875 = float2(_1872.xy * _754);
        float2 _1882 = float2(_1872.zw * _762);
        float _1886 = (_1882.x + _1882.y) + ((_1875.x + _1875.y) + ((_1847.x + _1847.y) + (_1841.x + _1841.y)));
        float _1887 = spvQuadSwap(_1886, 0u);
        float _1888 = _1886 + _1887;
        float _1889 = spvQuadSwap(_1888, 1u);
        uint _1892 = (_683 + 448u) >> 2u;
        uint _1895 = _1892 + 1u;
        uint _1898 = _1892 + 2u;
        uint _1901 = _1892 + 3u;
        half4 _1924 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1892] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1892] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1895] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1895] >> 16u)).x)));
        float2 _1927 = float2(_1924.xy * _718);
        float2 _1933 = float2(_1924.zw * _725);
        half4 _1958 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1898] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1898] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1901] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1901] >> 16u)).x)));
        float2 _1961 = float2(_1958.xy * _754);
        float2 _1968 = float2(_1958.zw * _762);
        float _1972 = (_1968.x + _1968.y) + ((_1961.x + _1961.y) + ((_1933.x + _1933.y) + (_1927.x + _1927.y)));
        float _1973 = spvQuadSwap(_1972, 0u);
        float _1974 = _1972 + _1973;
        float _1975 = spvQuadSwap(_1974, 1u);
        uint _1978 = (_683 + 480u) >> 2u;
        uint _1981 = _1978 + 1u;
        uint _1984 = _1978 + 2u;
        uint _1987 = _1978 + 3u;
        half4 _2010 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1978] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1978] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1981] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1981] >> 16u)).x)));
        float2 _2013 = float2(_2010.xy * _718);
        float2 _2019 = float2(_2010.zw * _725);
        half4 _2044 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1984] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1984] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1987] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1987] >> 16u)).x)));
        float2 _2047 = float2(_2044.xy * _754);
        float2 _2054 = float2(_2044.zw * _762);
        float _2058 = (_2054.x + _2054.y) + ((_2047.x + _2047.y) + ((_2019.x + _2019.y) + (_2013.x + _2013.y)));
        float _2059 = spvQuadSwap(_2058, 0u);
        float _2060 = _2058 + _2059;
        float _2061 = spvQuadSwap(_2060, 1u);
        if (all(_678 == uint2(0u)))
        {
            int4 _2108 = int4(rint((float4(_770 + _771, _856 + _857, _942 + _943, _1028 + _1029) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2136 = int4(rint((float4(_1114 + _1115, _1200 + _1201, _1286 + _1287, _1372 + _1373) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2164 = int4(rint((float4(_1458 + _1459, _1544 + _1545, _1630 + _1631, _1716 + _1717) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2192 = int4(rint((float4(_1802 + _1803, _1888 + _1889, _1974 + _1975, _2060 + _2061) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2220 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_188 / uint2(2u));
            uint4 _2226 = uint4(uint(_2220.x), uint(_2220.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2237 = ((((16u * _2226.x) + (61472u * _2226.y)) + _2226.z) + (132902464u * _2226.w)) >> 2u;
            ScratchBuffer._m0[_2237] = (((uint(clamp(_2108.x, -128, 127)) & 255u) | ((uint(clamp(_2108.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2108.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2108.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2237 + 1u] = (((uint(clamp(_2136.x, -128, 127)) & 255u) | ((uint(clamp(_2136.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2136.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2136.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2237 + 2u] = (((uint(clamp(_2164.x, -128, 127)) & 255u) | ((uint(clamp(_2164.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2164.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2164.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2237 + 3u] = (((uint(clamp(_2192.x, -128, 127)) & 255u) | ((uint(clamp(_2192.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2192.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2192.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

