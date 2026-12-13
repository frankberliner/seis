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
        uint _166 = gl_LocalInvocationID.x >> 2u;
        uint2 _176 = uint2(((_166 % 8u) << 1u) | (gl_LocalInvocationID.x & 1u), ((_166 / 8u) << 1u) | ((gl_LocalInvocationID.x & 3u) >> 1u));
        uint2 _184 = _176 + uint2(gl_WorkGroupID.x * 16u, gl_WorkGroupID.y * 16u);
        bool _195;
        if (_184.x < MLSR_Optimized_Constants.width)
        {
            _195 = _184.y >= MLSR_Optimized_Constants.height;
        }
        else
        {
            _195 = true;
        }
        if (_195)
        {
            break;
        }
        float _208;
        if (r_input_exposure.read(uint2(uint2(0u)), 0u).x == 0.0)
        {
            _208 = 1.0;
        }
        else
        {
            _208 = r_input_exposure.read(uint2(uint2(0u)), 0u).x;
        }
        float _211 = _208 / MLSR_Optimized_Constants.preExposure;
        float2 _216 = float2(_184);
        float2 _221 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + (_216 * MLSR_Optimized_Constants.inv_scale)) + MLSR_Optimized_Constants.jitter;
        int2 _223 = int2(floor(_221));
        int _224 = _223.x;
        int _225 = _224 + 1;
        int _226 = _223.y;
        int _227 = _226 + 1;
        uint _228 = uint(_224);
        uint _229 = uint(_226);
        int2 _240 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
        uint _252 = uint(_225);
        uint _266 = uint(_227);
        float _294 = _221.x;
        float _299 = MLSR_Optimized_Constants.scale.x * abs(float(_224) - _294);
        float _302 = exp((_299 * _299) * (-2.2634675502777099609375));
        float _306 = MLSR_Optimized_Constants.scale.x * abs(float(_225) - _294);
        float _309 = exp((_306 * _306) * (-2.2634675502777099609375));
        float _311 = _221.y;
        float _316 = MLSR_Optimized_Constants.scale.y * abs(float(_226) - _311);
        float _319 = exp((_316 * _316) * (-2.2634675502777099609375));
        float _323 = MLSR_Optimized_Constants.scale.y * abs(float(_227) - _311);
        float _326 = exp((_323 * _323) * (-2.2634675502777099609375));
        float _327 = _302 * _319;
        float _328 = _309 * _319;
        float _329 = _302 * _326;
        float _330 = _309 * _326;
        float _336 = precise::max(precise::max(precise::max(_327, _328), _329), _330);
        float3 _345 = ((((precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_228, _229)), int2(0), _240))), 0u).xyz * _211) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _327) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_252, _229)), int2(0), _240))), 0u).xyz * _211) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _328)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_228, _266)), int2(0), _240))), 0u).xyz * _211) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _329)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_252, _266)), int2(0), _240))), 0u).xyz * _211) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _330)) / float3(((_327 + _328) + _329) + _330);
        float _346 = _345.x;
        float _348 = _345.z;
        float4 _349 = float4(_346, _345.y, _348, _336);
        float _350 = _336 * 0.100000001490116119384765625;
        float2 _356 = r_velocity.read(uint2(_184), 0u).xy * MLSR_Optimized_Constants.mv_scale;
        float2 _375;
        bool _376;
        do
        {
            bool _366;
            if (!any(isnan(_356)))
            {
                _366 = any(isinf(_356));
            }
            else
            {
                _366 = true;
            }
            bool _372;
            if (!_366)
            {
                _372 = any(_356 > float2(1000000.0));
            }
            else
            {
                _372 = true;
            }
            if (_372)
            {
                _375 = float2(0.0);
                _376 = true;
                break;
            }
            _375 = _356;
            _376 = false;
            break;
        } while(false);
        float3 _399;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _399 = _349.xyz;
        }
        else
        {
            _399 = float3(0.0);
        }
        bool _409;
        if (!_376)
        {
            _409 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _409 = false;
        }
        float4 _597;
        float3 _598;
        if (_409)
        {
            float2 _413 = _216 + (float2((abs(_375.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _375.x, (abs(_375.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _375.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _414 = _413 + float2(0.5);
            float _418 = _413.x;
            bool _425;
            if (0.0 <= _418)
            {
                _425 = _418 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _425 = false;
            }
            bool _430;
            if (_425)
            {
                _430 = 0.0 <= _413.y;
            }
            else
            {
                _430 = false;
            }
            bool _437;
            if (_430)
            {
                _437 = _413.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _437 = false;
            }
            float4 _570;
            float3 _571;
            if (_437)
            {
                float2 _440 = floor(_413);
                float2 _441 = _440 + float2(0.5);
                float2 _442 = _414 - _441;
                float2 _443 = _442 * 0.5;
                float2 _447 = _442 * (float2(-0.5) + (_442 * (float2(1.0) - _443)));
                float2 _448 = _442 * _442;
                float2 _449 = _442 * 1.5;
                float2 _456 = _442 * (float2(0.5) + (_442 * (float2(2.0) - _449)));
                float2 _458 = _448 * (float2(-0.5) + _443);
                float2 _459 = (float2(1.0) + (_448 * (float2(-2.5) + _449))) + _456;
                float2 _464 = (_440 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _465 = (_440 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _466 = (_441 + (_456 / _459)) / MLSR_Optimized_Constants.tex_size;
                float _469 = _464.x;
                float _470 = _464.y;
                float _475 = _447.x;
                float _477 = _447.y;
                float _487 = _459.x;
                float _493 = _465.x;
                float _499 = _458.x;
                float _512 = _459.y;
                float _536 = _465.y;
                float _543 = _458.y;
                float3 _564 = (((((((((float3(r_history_color.sample(g_history_sampler, _464, level(0.0)).xyz) * _475) * _477) + ((float3(r_history_color.sample(g_history_sampler, float2(_466.x, _470), level(0.0)).xyz) * _487) * _477)) + ((float3(r_history_color.sample(g_history_sampler, float2(_493, _470), level(0.0)).xyz) * _499) * _477)) + ((float3(r_history_color.sample(g_history_sampler, float2(_469, _466.y), level(0.0)).xyz) * _475) * _512)) + ((float3(r_history_color.sample(g_history_sampler, _466, level(0.0)).xyz) * _487) * _512)) + ((float3(r_history_color.sample(g_history_sampler, float2(_493, _466.y), level(0.0)).xyz) * _499) * _512)) + ((float3(r_history_color.sample(g_history_sampler, float2(_469, _536), level(0.0)).xyz) * _475) * _543)) + ((float3(r_history_color.sample(g_history_sampler, float2(_466.x, _536), level(0.0)).xyz) * _487) * _543)) + ((float3(r_history_color.sample(g_history_sampler, _465, level(0.0)).xyz) * _499) * _543);
                _570 = float4(r_recurrent_0.sample(g_history_sampler, (_414 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _571 = _564;
            }
            else
            {
                _570 = float4(0.0);
                _571 = _399;
            }
            _597 = _570;
            _598 = (_349.xyz * _350) + (precise::max(log(float3(1.0) + (((precise::max((exp(precise::max(_571, float3(0.0)) * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0)) / float3(r_auto_exposure_texture.read(uint2(uint2(1u, 0u)), 0u).x / MLSR_Optimized_Constants.previous_preExposure)) * _211) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * (1.0 - _350));
        }
        else
        {
            _597 = float4(0.0);
            _598 = _399;
        }
        rw_reprojected_color.write(half3(_598).xyzz, uint2(_184));
        float _605 = ((_346 * 0.2125999927520751953125) + (_345.y * 0.715200006961822509765625)) + (_348 * 0.072200000286102294921875);
        float _615 = ((_598.x * 0.2125999927520751953125) + (_598.y * 0.715200006961822509765625)) + (_598.z * 0.072200000286102294921875);
        half4 _638 = half4((half(2.0) * half(_605)) - half(1.0), (half(2.0) * half(_615)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_348 - _605) - (_598.z - _615)), 2.0) + powr(0.635001242160797119140625 * ((_346 - _605) - (_598.x - _615)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_597.x)) - half(1.0));
        half4 _651 = half4((half(2.0) * half(_597.y)) - half(1.0), (half(2.0) * half(_597.z)) - half(1.0), (half(2.0) * half(_597.w)) - half(1.0), half(0.0));
        uint2 _652 = _176 % uint2(2u);
        uint _657 = (16u * _652.x) + (512u * _652.y);
        uint _658 = _657 >> 2u;
        uint _661 = _658 + 1u;
        uint _664 = _658 + 2u;
        uint _667 = _658 + 3u;
        half4 _690 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_658] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_658] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_661] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_661] >> 16u)).x)));
        half2 _692 = _638.xy;
        float2 _694 = float2(_690.xy * _692);
        half2 _699 = _638.zw;
        float2 _701 = float2(_690.zw * _699);
        half4 _726 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_664] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_664] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_667] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_667] >> 16u)).x)));
        half2 _728 = _651.xy;
        float2 _730 = float2(_726.xy * _728);
        half2 _736 = _651.zw;
        float2 _738 = float2(_726.zw * _736);
        float _742 = (_738.x + _738.y) + ((_730.x + _730.y) + ((_701.x + _701.y) + (_694.x + _694.y)));
        float _743 = spvQuadSwap(_742, 0u);
        float _744 = _742 + _743;
        float _745 = spvQuadSwap(_744, 1u);
        uint _748 = (_657 + 32u) >> 2u;
        uint _751 = _748 + 1u;
        uint _754 = _748 + 2u;
        uint _757 = _748 + 3u;
        half4 _780 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_748] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_748] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_751] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_751] >> 16u)).x)));
        float2 _783 = float2(_780.xy * _692);
        float2 _789 = float2(_780.zw * _699);
        half4 _814 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_754] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_754] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_757] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_757] >> 16u)).x)));
        float2 _817 = float2(_814.xy * _728);
        float2 _824 = float2(_814.zw * _736);
        float _828 = (_824.x + _824.y) + ((_817.x + _817.y) + ((_789.x + _789.y) + (_783.x + _783.y)));
        float _829 = spvQuadSwap(_828, 0u);
        float _830 = _828 + _829;
        float _831 = spvQuadSwap(_830, 1u);
        uint _834 = (_657 + 64u) >> 2u;
        uint _837 = _834 + 1u;
        uint _840 = _834 + 2u;
        uint _843 = _834 + 3u;
        half4 _866 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_834] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_834] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_837] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_837] >> 16u)).x)));
        float2 _869 = float2(_866.xy * _692);
        float2 _875 = float2(_866.zw * _699);
        half4 _900 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_840] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_840] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_843] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_843] >> 16u)).x)));
        float2 _903 = float2(_900.xy * _728);
        float2 _910 = float2(_900.zw * _736);
        float _914 = (_910.x + _910.y) + ((_903.x + _903.y) + ((_875.x + _875.y) + (_869.x + _869.y)));
        float _915 = spvQuadSwap(_914, 0u);
        float _916 = _914 + _915;
        float _917 = spvQuadSwap(_916, 1u);
        uint _920 = (_657 + 96u) >> 2u;
        uint _923 = _920 + 1u;
        uint _926 = _920 + 2u;
        uint _929 = _920 + 3u;
        half4 _952 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_920] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_920] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_923] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_923] >> 16u)).x)));
        float2 _955 = float2(_952.xy * _692);
        float2 _961 = float2(_952.zw * _699);
        half4 _986 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_926] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_926] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_929] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_929] >> 16u)).x)));
        float2 _989 = float2(_986.xy * _728);
        float2 _996 = float2(_986.zw * _736);
        float _1000 = (_996.x + _996.y) + ((_989.x + _989.y) + ((_961.x + _961.y) + (_955.x + _955.y)));
        float _1001 = spvQuadSwap(_1000, 0u);
        float _1002 = _1000 + _1001;
        float _1003 = spvQuadSwap(_1002, 1u);
        uint _1006 = (_657 + 128u) >> 2u;
        uint _1009 = _1006 + 1u;
        uint _1012 = _1006 + 2u;
        uint _1015 = _1006 + 3u;
        half4 _1038 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1006] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1006] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1009] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1009] >> 16u)).x)));
        float2 _1041 = float2(_1038.xy * _692);
        float2 _1047 = float2(_1038.zw * _699);
        half4 _1072 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1012] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1012] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1015] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1015] >> 16u)).x)));
        float2 _1075 = float2(_1072.xy * _728);
        float2 _1082 = float2(_1072.zw * _736);
        float _1086 = (_1082.x + _1082.y) + ((_1075.x + _1075.y) + ((_1047.x + _1047.y) + (_1041.x + _1041.y)));
        float _1087 = spvQuadSwap(_1086, 0u);
        float _1088 = _1086 + _1087;
        float _1089 = spvQuadSwap(_1088, 1u);
        uint _1092 = (_657 + 160u) >> 2u;
        uint _1095 = _1092 + 1u;
        uint _1098 = _1092 + 2u;
        uint _1101 = _1092 + 3u;
        half4 _1124 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1092] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1092] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1095] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1095] >> 16u)).x)));
        float2 _1127 = float2(_1124.xy * _692);
        float2 _1133 = float2(_1124.zw * _699);
        half4 _1158 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1098] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1098] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1101] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1101] >> 16u)).x)));
        float2 _1161 = float2(_1158.xy * _728);
        float2 _1168 = float2(_1158.zw * _736);
        float _1172 = (_1168.x + _1168.y) + ((_1161.x + _1161.y) + ((_1133.x + _1133.y) + (_1127.x + _1127.y)));
        float _1173 = spvQuadSwap(_1172, 0u);
        float _1174 = _1172 + _1173;
        float _1175 = spvQuadSwap(_1174, 1u);
        uint _1178 = (_657 + 192u) >> 2u;
        uint _1181 = _1178 + 1u;
        uint _1184 = _1178 + 2u;
        uint _1187 = _1178 + 3u;
        half4 _1210 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1178] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1178] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1181] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1181] >> 16u)).x)));
        float2 _1213 = float2(_1210.xy * _692);
        float2 _1219 = float2(_1210.zw * _699);
        half4 _1244 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1184] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1184] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1187] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1187] >> 16u)).x)));
        float2 _1247 = float2(_1244.xy * _728);
        float2 _1254 = float2(_1244.zw * _736);
        float _1258 = (_1254.x + _1254.y) + ((_1247.x + _1247.y) + ((_1219.x + _1219.y) + (_1213.x + _1213.y)));
        float _1259 = spvQuadSwap(_1258, 0u);
        float _1260 = _1258 + _1259;
        float _1261 = spvQuadSwap(_1260, 1u);
        uint _1264 = (_657 + 224u) >> 2u;
        uint _1267 = _1264 + 1u;
        uint _1270 = _1264 + 2u;
        uint _1273 = _1264 + 3u;
        half4 _1296 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1264] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1264] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1267] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1267] >> 16u)).x)));
        float2 _1299 = float2(_1296.xy * _692);
        float2 _1305 = float2(_1296.zw * _699);
        half4 _1330 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1270] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1270] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1273] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1273] >> 16u)).x)));
        float2 _1333 = float2(_1330.xy * _728);
        float2 _1340 = float2(_1330.zw * _736);
        float _1344 = (_1340.x + _1340.y) + ((_1333.x + _1333.y) + ((_1305.x + _1305.y) + (_1299.x + _1299.y)));
        float _1345 = spvQuadSwap(_1344, 0u);
        float _1346 = _1344 + _1345;
        float _1347 = spvQuadSwap(_1346, 1u);
        uint _1350 = (_657 + 256u) >> 2u;
        uint _1353 = _1350 + 1u;
        uint _1356 = _1350 + 2u;
        uint _1359 = _1350 + 3u;
        half4 _1382 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1350] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1350] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1353] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1353] >> 16u)).x)));
        float2 _1385 = float2(_1382.xy * _692);
        float2 _1391 = float2(_1382.zw * _699);
        half4 _1416 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1356] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1356] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1359] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1359] >> 16u)).x)));
        float2 _1419 = float2(_1416.xy * _728);
        float2 _1426 = float2(_1416.zw * _736);
        float _1430 = (_1426.x + _1426.y) + ((_1419.x + _1419.y) + ((_1391.x + _1391.y) + (_1385.x + _1385.y)));
        float _1431 = spvQuadSwap(_1430, 0u);
        float _1432 = _1430 + _1431;
        float _1433 = spvQuadSwap(_1432, 1u);
        uint _1436 = (_657 + 288u) >> 2u;
        uint _1439 = _1436 + 1u;
        uint _1442 = _1436 + 2u;
        uint _1445 = _1436 + 3u;
        half4 _1468 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1436] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1436] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1439] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1439] >> 16u)).x)));
        float2 _1471 = float2(_1468.xy * _692);
        float2 _1477 = float2(_1468.zw * _699);
        half4 _1502 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1442] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1442] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1445] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1445] >> 16u)).x)));
        float2 _1505 = float2(_1502.xy * _728);
        float2 _1512 = float2(_1502.zw * _736);
        float _1516 = (_1512.x + _1512.y) + ((_1505.x + _1505.y) + ((_1477.x + _1477.y) + (_1471.x + _1471.y)));
        float _1517 = spvQuadSwap(_1516, 0u);
        float _1518 = _1516 + _1517;
        float _1519 = spvQuadSwap(_1518, 1u);
        uint _1522 = (_657 + 320u) >> 2u;
        uint _1525 = _1522 + 1u;
        uint _1528 = _1522 + 2u;
        uint _1531 = _1522 + 3u;
        half4 _1554 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1522] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1522] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1525] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1525] >> 16u)).x)));
        float2 _1557 = float2(_1554.xy * _692);
        float2 _1563 = float2(_1554.zw * _699);
        half4 _1588 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1528] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1528] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1531] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1531] >> 16u)).x)));
        float2 _1591 = float2(_1588.xy * _728);
        float2 _1598 = float2(_1588.zw * _736);
        float _1602 = (_1598.x + _1598.y) + ((_1591.x + _1591.y) + ((_1563.x + _1563.y) + (_1557.x + _1557.y)));
        float _1603 = spvQuadSwap(_1602, 0u);
        float _1604 = _1602 + _1603;
        float _1605 = spvQuadSwap(_1604, 1u);
        uint _1608 = (_657 + 352u) >> 2u;
        uint _1611 = _1608 + 1u;
        uint _1614 = _1608 + 2u;
        uint _1617 = _1608 + 3u;
        half4 _1640 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1608] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1608] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1611] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1611] >> 16u)).x)));
        float2 _1643 = float2(_1640.xy * _692);
        float2 _1649 = float2(_1640.zw * _699);
        half4 _1674 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1614] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1614] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1617] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1617] >> 16u)).x)));
        float2 _1677 = float2(_1674.xy * _728);
        float2 _1684 = float2(_1674.zw * _736);
        float _1688 = (_1684.x + _1684.y) + ((_1677.x + _1677.y) + ((_1649.x + _1649.y) + (_1643.x + _1643.y)));
        float _1689 = spvQuadSwap(_1688, 0u);
        float _1690 = _1688 + _1689;
        float _1691 = spvQuadSwap(_1690, 1u);
        uint _1694 = (_657 + 384u) >> 2u;
        uint _1697 = _1694 + 1u;
        uint _1700 = _1694 + 2u;
        uint _1703 = _1694 + 3u;
        half4 _1726 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1694] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1694] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1697] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1697] >> 16u)).x)));
        float2 _1729 = float2(_1726.xy * _692);
        float2 _1735 = float2(_1726.zw * _699);
        half4 _1760 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1700] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1700] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1703] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1703] >> 16u)).x)));
        float2 _1763 = float2(_1760.xy * _728);
        float2 _1770 = float2(_1760.zw * _736);
        float _1774 = (_1770.x + _1770.y) + ((_1763.x + _1763.y) + ((_1735.x + _1735.y) + (_1729.x + _1729.y)));
        float _1775 = spvQuadSwap(_1774, 0u);
        float _1776 = _1774 + _1775;
        float _1777 = spvQuadSwap(_1776, 1u);
        uint _1780 = (_657 + 416u) >> 2u;
        uint _1783 = _1780 + 1u;
        uint _1786 = _1780 + 2u;
        uint _1789 = _1780 + 3u;
        half4 _1812 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1780] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1780] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1783] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1783] >> 16u)).x)));
        float2 _1815 = float2(_1812.xy * _692);
        float2 _1821 = float2(_1812.zw * _699);
        half4 _1846 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1786] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1786] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1789] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1789] >> 16u)).x)));
        float2 _1849 = float2(_1846.xy * _728);
        float2 _1856 = float2(_1846.zw * _736);
        float _1860 = (_1856.x + _1856.y) + ((_1849.x + _1849.y) + ((_1821.x + _1821.y) + (_1815.x + _1815.y)));
        float _1861 = spvQuadSwap(_1860, 0u);
        float _1862 = _1860 + _1861;
        float _1863 = spvQuadSwap(_1862, 1u);
        uint _1866 = (_657 + 448u) >> 2u;
        uint _1869 = _1866 + 1u;
        uint _1872 = _1866 + 2u;
        uint _1875 = _1866 + 3u;
        half4 _1898 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1866] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1866] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1869] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1869] >> 16u)).x)));
        float2 _1901 = float2(_1898.xy * _692);
        float2 _1907 = float2(_1898.zw * _699);
        half4 _1932 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1872] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1872] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1875] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1875] >> 16u)).x)));
        float2 _1935 = float2(_1932.xy * _728);
        float2 _1942 = float2(_1932.zw * _736);
        float _1946 = (_1942.x + _1942.y) + ((_1935.x + _1935.y) + ((_1907.x + _1907.y) + (_1901.x + _1901.y)));
        float _1947 = spvQuadSwap(_1946, 0u);
        float _1948 = _1946 + _1947;
        float _1949 = spvQuadSwap(_1948, 1u);
        uint _1952 = (_657 + 480u) >> 2u;
        uint _1955 = _1952 + 1u;
        uint _1958 = _1952 + 2u;
        uint _1961 = _1952 + 3u;
        half4 _1984 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1952] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1952] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1955] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1955] >> 16u)).x)));
        float2 _1987 = float2(_1984.xy * _692);
        float2 _1993 = float2(_1984.zw * _699);
        half4 _2018 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1958] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1958] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1961] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1961] >> 16u)).x)));
        float2 _2021 = float2(_2018.xy * _728);
        float2 _2028 = float2(_2018.zw * _736);
        float _2032 = (_2028.x + _2028.y) + ((_2021.x + _2021.y) + ((_1993.x + _1993.y) + (_1987.x + _1987.y)));
        float _2033 = spvQuadSwap(_2032, 0u);
        float _2034 = _2032 + _2033;
        float _2035 = spvQuadSwap(_2034, 1u);
        if (all(_652 == uint2(0u)))
        {
            int4 _2082 = int4(rint((float4(_744 + _745, _830 + _831, _916 + _917, _1002 + _1003) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2110 = int4(rint((float4(_1088 + _1089, _1174 + _1175, _1260 + _1261, _1346 + _1347) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2138 = int4(rint((float4(_1432 + _1433, _1518 + _1519, _1604 + _1605, _1690 + _1691) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2166 = int4(rint((float4(_1776 + _1777, _1862 + _1863, _1948 + _1949, _2034 + _2035) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2194 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_176 / uint2(2u));
            uint4 _2200 = uint4(uint(_2194.x), uint(_2194.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2211 = ((((16u * _2200.x) + (61472u * _2200.y)) + _2200.z) + (132902464u * _2200.w)) >> 2u;
            ScratchBuffer._m0[_2211] = (((uint(clamp(_2082.x, -128, 127)) & 255u) | ((uint(clamp(_2082.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2082.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2082.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2211 + 1u] = (((uint(clamp(_2110.x, -128, 127)) & 255u) | ((uint(clamp(_2110.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2110.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2110.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2211 + 2u] = (((uint(clamp(_2138.x, -128, 127)) & 255u) | ((uint(clamp(_2138.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2138.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2138.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2211 + 3u] = (((uint(clamp(_2166.x, -128, 127)) & 255u) | ((uint(clamp(_2166.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2166.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2166.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

