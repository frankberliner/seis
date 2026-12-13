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
        float _203 = r_auto_exposure_texture.read(uint2(uint2(0u)), 0u).x / MLSR_Optimized_Constants.preExposure;
        float2 _208 = float2(_184);
        float2 _213 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + (_208 * MLSR_Optimized_Constants.inv_scale)) + MLSR_Optimized_Constants.jitter;
        int2 _215 = int2(floor(_213));
        int _216 = _215.x;
        int _217 = _216 + 1;
        int _218 = _215.y;
        int _219 = _218 + 1;
        uint _220 = uint(_216);
        uint _221 = uint(_218);
        int2 _232 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
        uint _244 = uint(_217);
        uint _258 = uint(_219);
        float _286 = _213.x;
        float _291 = MLSR_Optimized_Constants.scale.x * abs(float(_216) - _286);
        float _294 = exp((_291 * _291) * (-2.2634675502777099609375));
        float _298 = MLSR_Optimized_Constants.scale.x * abs(float(_217) - _286);
        float _301 = exp((_298 * _298) * (-2.2634675502777099609375));
        float _303 = _213.y;
        float _308 = MLSR_Optimized_Constants.scale.y * abs(float(_218) - _303);
        float _311 = exp((_308 * _308) * (-2.2634675502777099609375));
        float _315 = MLSR_Optimized_Constants.scale.y * abs(float(_219) - _303);
        float _318 = exp((_315 * _315) * (-2.2634675502777099609375));
        float _319 = _294 * _311;
        float _320 = _301 * _311;
        float _321 = _294 * _318;
        float _322 = _301 * _318;
        float _328 = precise::max(precise::max(precise::max(_319, _320), _321), _322);
        float3 _337 = ((((precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_220, _221)), int2(0), _232))), 0u).xyz * _203) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _319) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_244, _221)), int2(0), _232))), 0u).xyz * _203) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _320)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_220, _258)), int2(0), _232))), 0u).xyz * _203) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _321)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_244, _258)), int2(0), _232))), 0u).xyz * _203) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _322)) / float3(((_319 + _320) + _321) + _322);
        float4 _341 = float4(_337, _328);
        float _342 = _328 * 0.100000001490116119384765625;
        float2 _351 = (r_velocity.read(uint2(_184), 0u).xy * MLSR_Optimized_Constants.mv_scale) - MLSR_Optimized_Constants.fMotionVectorJitterCancellation;
        float2 _370;
        bool _371;
        do
        {
            bool _361;
            if (!any(isnan(_351)))
            {
                _361 = any(isinf(_351));
            }
            else
            {
                _361 = true;
            }
            bool _367;
            if (!_361)
            {
                _367 = any(_351 > float2(1000000.0));
            }
            else
            {
                _367 = true;
            }
            if (_367)
            {
                _370 = float2(0.0);
                _371 = true;
                break;
            }
            _370 = _351;
            _371 = false;
            break;
        } while(false);
        float3 _394;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _394 = _341.xyz;
        }
        else
        {
            _394 = float3(0.0);
        }
        bool _404;
        if (!_371)
        {
            _404 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _404 = false;
        }
        float4 _592;
        float3 _593;
        if (_404)
        {
            float2 _408 = _208 + (float2((abs(_370.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _370.x, (abs(_370.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _370.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _409 = _408 + float2(0.5);
            float _413 = _408.x;
            bool _420;
            if (0.0 <= _413)
            {
                _420 = _413 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _420 = false;
            }
            bool _425;
            if (_420)
            {
                _425 = 0.0 <= _408.y;
            }
            else
            {
                _425 = false;
            }
            bool _432;
            if (_425)
            {
                _432 = _408.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _432 = false;
            }
            float4 _565;
            float3 _566;
            if (_432)
            {
                float2 _435 = floor(_408);
                float2 _436 = _435 + float2(0.5);
                float2 _437 = _409 - _436;
                float2 _438 = _437 * 0.5;
                float2 _442 = _437 * (float2(-0.5) + (_437 * (float2(1.0) - _438)));
                float2 _443 = _437 * _437;
                float2 _444 = _437 * 1.5;
                float2 _451 = _437 * (float2(0.5) + (_437 * (float2(2.0) - _444)));
                float2 _453 = _443 * (float2(-0.5) + _438);
                float2 _454 = (float2(1.0) + (_443 * (float2(-2.5) + _444))) + _451;
                float2 _459 = (_435 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _460 = (_435 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _461 = (_436 + (_451 / _454)) / MLSR_Optimized_Constants.tex_size;
                float _464 = _459.x;
                float _465 = _459.y;
                float _470 = _442.x;
                float _472 = _442.y;
                float _482 = _454.x;
                float _488 = _460.x;
                float _494 = _453.x;
                float _507 = _454.y;
                float _531 = _460.y;
                float _538 = _453.y;
                float3 _559 = (((((((((float3(r_history_color.sample(g_history_sampler, _459, level(0.0)).xyz) * _470) * _472) + ((float3(r_history_color.sample(g_history_sampler, float2(_461.x, _465), level(0.0)).xyz) * _482) * _472)) + ((float3(r_history_color.sample(g_history_sampler, float2(_488, _465), level(0.0)).xyz) * _494) * _472)) + ((float3(r_history_color.sample(g_history_sampler, float2(_464, _461.y), level(0.0)).xyz) * _470) * _507)) + ((float3(r_history_color.sample(g_history_sampler, _461, level(0.0)).xyz) * _482) * _507)) + ((float3(r_history_color.sample(g_history_sampler, float2(_488, _461.y), level(0.0)).xyz) * _494) * _507)) + ((float3(r_history_color.sample(g_history_sampler, float2(_464, _531), level(0.0)).xyz) * _470) * _538)) + ((float3(r_history_color.sample(g_history_sampler, float2(_461.x, _531), level(0.0)).xyz) * _482) * _538)) + ((float3(r_history_color.sample(g_history_sampler, _460, level(0.0)).xyz) * _494) * _538);
                _565 = float4(r_recurrent_0.sample(g_history_sampler, (_409 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _566 = _559;
            }
            else
            {
                _565 = float4(0.0);
                _566 = _394;
            }
            _592 = _565;
            _593 = (_341.xyz * _342) + (precise::max(log(float3(1.0) + (((precise::max((exp(precise::max(_566, float3(0.0)) * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0)) / float3(r_auto_exposure_texture.read(uint2(uint2(1u, 0u)), 0u).x / MLSR_Optimized_Constants.previous_preExposure)) * _203) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * (1.0 - _342));
        }
        else
        {
            _592 = float4(0.0);
            _593 = _394;
        }
        rw_reprojected_color.write(half3(_593).xyzz, uint2(_184));
        float _600 = ((_337.x * 0.2125999927520751953125) + (_337.y * 0.715200006961822509765625)) + (_337.z * 0.072200000286102294921875);
        float _610 = ((_593.x * 0.2125999927520751953125) + (_593.y * 0.715200006961822509765625)) + (_593.z * 0.072200000286102294921875);
        half4 _633 = half4((half(2.0) * half(_600)) - half(1.0), (half(2.0) * half(_610)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_337.z - _600) - (_593.z - _610)), 2.0) + powr(0.635001242160797119140625 * ((_337.x - _600) - (_593.x - _610)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_592.x)) - half(1.0));
        half4 _646 = half4((half(2.0) * half(_592.y)) - half(1.0), (half(2.0) * half(_592.z)) - half(1.0), (half(2.0) * half(_592.w)) - half(1.0), half(0.0));
        uint2 _647 = _176 % uint2(2u);
        uint _652 = (16u * _647.x) + (512u * _647.y);
        uint _653 = _652 >> 2u;
        uint _656 = _653 + 1u;
        uint _659 = _653 + 2u;
        uint _662 = _653 + 3u;
        half4 _685 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_653] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_653] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_656] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_656] >> 16u)).x)));
        half2 _687 = _633.xy;
        float2 _689 = float2(_685.xy * _687);
        half2 _694 = _633.zw;
        float2 _696 = float2(_685.zw * _694);
        half4 _721 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_659] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_659] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_662] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_662] >> 16u)).x)));
        half2 _723 = _646.xy;
        float2 _725 = float2(_721.xy * _723);
        half2 _731 = _646.zw;
        float2 _733 = float2(_721.zw * _731);
        float _737 = (_733.x + _733.y) + ((_725.x + _725.y) + ((_696.x + _696.y) + (_689.x + _689.y)));
        float _738 = spvQuadSwap(_737, 0u);
        float _739 = _737 + _738;
        float _740 = spvQuadSwap(_739, 1u);
        uint _743 = (_652 + 32u) >> 2u;
        uint _746 = _743 + 1u;
        uint _749 = _743 + 2u;
        uint _752 = _743 + 3u;
        half4 _775 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_743] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_743] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_746] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_746] >> 16u)).x)));
        float2 _778 = float2(_775.xy * _687);
        float2 _784 = float2(_775.zw * _694);
        half4 _809 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_749] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_749] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_752] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_752] >> 16u)).x)));
        float2 _812 = float2(_809.xy * _723);
        float2 _819 = float2(_809.zw * _731);
        float _823 = (_819.x + _819.y) + ((_812.x + _812.y) + ((_784.x + _784.y) + (_778.x + _778.y)));
        float _824 = spvQuadSwap(_823, 0u);
        float _825 = _823 + _824;
        float _826 = spvQuadSwap(_825, 1u);
        uint _829 = (_652 + 64u) >> 2u;
        uint _832 = _829 + 1u;
        uint _835 = _829 + 2u;
        uint _838 = _829 + 3u;
        half4 _861 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_829] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_829] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_832] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_832] >> 16u)).x)));
        float2 _864 = float2(_861.xy * _687);
        float2 _870 = float2(_861.zw * _694);
        half4 _895 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_835] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_835] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_838] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_838] >> 16u)).x)));
        float2 _898 = float2(_895.xy * _723);
        float2 _905 = float2(_895.zw * _731);
        float _909 = (_905.x + _905.y) + ((_898.x + _898.y) + ((_870.x + _870.y) + (_864.x + _864.y)));
        float _910 = spvQuadSwap(_909, 0u);
        float _911 = _909 + _910;
        float _912 = spvQuadSwap(_911, 1u);
        uint _915 = (_652 + 96u) >> 2u;
        uint _918 = _915 + 1u;
        uint _921 = _915 + 2u;
        uint _924 = _915 + 3u;
        half4 _947 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_915] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_915] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_918] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_918] >> 16u)).x)));
        float2 _950 = float2(_947.xy * _687);
        float2 _956 = float2(_947.zw * _694);
        half4 _981 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_921] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_921] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_924] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_924] >> 16u)).x)));
        float2 _984 = float2(_981.xy * _723);
        float2 _991 = float2(_981.zw * _731);
        float _995 = (_991.x + _991.y) + ((_984.x + _984.y) + ((_956.x + _956.y) + (_950.x + _950.y)));
        float _996 = spvQuadSwap(_995, 0u);
        float _997 = _995 + _996;
        float _998 = spvQuadSwap(_997, 1u);
        uint _1001 = (_652 + 128u) >> 2u;
        uint _1004 = _1001 + 1u;
        uint _1007 = _1001 + 2u;
        uint _1010 = _1001 + 3u;
        half4 _1033 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1001] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1001] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1004] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1004] >> 16u)).x)));
        float2 _1036 = float2(_1033.xy * _687);
        float2 _1042 = float2(_1033.zw * _694);
        half4 _1067 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1007] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1007] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1010] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1010] >> 16u)).x)));
        float2 _1070 = float2(_1067.xy * _723);
        float2 _1077 = float2(_1067.zw * _731);
        float _1081 = (_1077.x + _1077.y) + ((_1070.x + _1070.y) + ((_1042.x + _1042.y) + (_1036.x + _1036.y)));
        float _1082 = spvQuadSwap(_1081, 0u);
        float _1083 = _1081 + _1082;
        float _1084 = spvQuadSwap(_1083, 1u);
        uint _1087 = (_652 + 160u) >> 2u;
        uint _1090 = _1087 + 1u;
        uint _1093 = _1087 + 2u;
        uint _1096 = _1087 + 3u;
        half4 _1119 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1087] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1087] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1090] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1090] >> 16u)).x)));
        float2 _1122 = float2(_1119.xy * _687);
        float2 _1128 = float2(_1119.zw * _694);
        half4 _1153 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1093] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1093] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1096] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1096] >> 16u)).x)));
        float2 _1156 = float2(_1153.xy * _723);
        float2 _1163 = float2(_1153.zw * _731);
        float _1167 = (_1163.x + _1163.y) + ((_1156.x + _1156.y) + ((_1128.x + _1128.y) + (_1122.x + _1122.y)));
        float _1168 = spvQuadSwap(_1167, 0u);
        float _1169 = _1167 + _1168;
        float _1170 = spvQuadSwap(_1169, 1u);
        uint _1173 = (_652 + 192u) >> 2u;
        uint _1176 = _1173 + 1u;
        uint _1179 = _1173 + 2u;
        uint _1182 = _1173 + 3u;
        half4 _1205 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1173] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1173] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1176] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1176] >> 16u)).x)));
        float2 _1208 = float2(_1205.xy * _687);
        float2 _1214 = float2(_1205.zw * _694);
        half4 _1239 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1179] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1179] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1182] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1182] >> 16u)).x)));
        float2 _1242 = float2(_1239.xy * _723);
        float2 _1249 = float2(_1239.zw * _731);
        float _1253 = (_1249.x + _1249.y) + ((_1242.x + _1242.y) + ((_1214.x + _1214.y) + (_1208.x + _1208.y)));
        float _1254 = spvQuadSwap(_1253, 0u);
        float _1255 = _1253 + _1254;
        float _1256 = spvQuadSwap(_1255, 1u);
        uint _1259 = (_652 + 224u) >> 2u;
        uint _1262 = _1259 + 1u;
        uint _1265 = _1259 + 2u;
        uint _1268 = _1259 + 3u;
        half4 _1291 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1259] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1259] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1262] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1262] >> 16u)).x)));
        float2 _1294 = float2(_1291.xy * _687);
        float2 _1300 = float2(_1291.zw * _694);
        half4 _1325 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1265] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1265] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1268] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1268] >> 16u)).x)));
        float2 _1328 = float2(_1325.xy * _723);
        float2 _1335 = float2(_1325.zw * _731);
        float _1339 = (_1335.x + _1335.y) + ((_1328.x + _1328.y) + ((_1300.x + _1300.y) + (_1294.x + _1294.y)));
        float _1340 = spvQuadSwap(_1339, 0u);
        float _1341 = _1339 + _1340;
        float _1342 = spvQuadSwap(_1341, 1u);
        uint _1345 = (_652 + 256u) >> 2u;
        uint _1348 = _1345 + 1u;
        uint _1351 = _1345 + 2u;
        uint _1354 = _1345 + 3u;
        half4 _1377 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1345] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1345] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1348] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1348] >> 16u)).x)));
        float2 _1380 = float2(_1377.xy * _687);
        float2 _1386 = float2(_1377.zw * _694);
        half4 _1411 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1351] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1351] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1354] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1354] >> 16u)).x)));
        float2 _1414 = float2(_1411.xy * _723);
        float2 _1421 = float2(_1411.zw * _731);
        float _1425 = (_1421.x + _1421.y) + ((_1414.x + _1414.y) + ((_1386.x + _1386.y) + (_1380.x + _1380.y)));
        float _1426 = spvQuadSwap(_1425, 0u);
        float _1427 = _1425 + _1426;
        float _1428 = spvQuadSwap(_1427, 1u);
        uint _1431 = (_652 + 288u) >> 2u;
        uint _1434 = _1431 + 1u;
        uint _1437 = _1431 + 2u;
        uint _1440 = _1431 + 3u;
        half4 _1463 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1431] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1431] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1434] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1434] >> 16u)).x)));
        float2 _1466 = float2(_1463.xy * _687);
        float2 _1472 = float2(_1463.zw * _694);
        half4 _1497 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1437] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1437] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1440] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1440] >> 16u)).x)));
        float2 _1500 = float2(_1497.xy * _723);
        float2 _1507 = float2(_1497.zw * _731);
        float _1511 = (_1507.x + _1507.y) + ((_1500.x + _1500.y) + ((_1472.x + _1472.y) + (_1466.x + _1466.y)));
        float _1512 = spvQuadSwap(_1511, 0u);
        float _1513 = _1511 + _1512;
        float _1514 = spvQuadSwap(_1513, 1u);
        uint _1517 = (_652 + 320u) >> 2u;
        uint _1520 = _1517 + 1u;
        uint _1523 = _1517 + 2u;
        uint _1526 = _1517 + 3u;
        half4 _1549 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1517] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1517] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1520] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1520] >> 16u)).x)));
        float2 _1552 = float2(_1549.xy * _687);
        float2 _1558 = float2(_1549.zw * _694);
        half4 _1583 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1523] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1523] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1526] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1526] >> 16u)).x)));
        float2 _1586 = float2(_1583.xy * _723);
        float2 _1593 = float2(_1583.zw * _731);
        float _1597 = (_1593.x + _1593.y) + ((_1586.x + _1586.y) + ((_1558.x + _1558.y) + (_1552.x + _1552.y)));
        float _1598 = spvQuadSwap(_1597, 0u);
        float _1599 = _1597 + _1598;
        float _1600 = spvQuadSwap(_1599, 1u);
        uint _1603 = (_652 + 352u) >> 2u;
        uint _1606 = _1603 + 1u;
        uint _1609 = _1603 + 2u;
        uint _1612 = _1603 + 3u;
        half4 _1635 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1603] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1603] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1606] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1606] >> 16u)).x)));
        float2 _1638 = float2(_1635.xy * _687);
        float2 _1644 = float2(_1635.zw * _694);
        half4 _1669 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1609] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1609] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1612] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1612] >> 16u)).x)));
        float2 _1672 = float2(_1669.xy * _723);
        float2 _1679 = float2(_1669.zw * _731);
        float _1683 = (_1679.x + _1679.y) + ((_1672.x + _1672.y) + ((_1644.x + _1644.y) + (_1638.x + _1638.y)));
        float _1684 = spvQuadSwap(_1683, 0u);
        float _1685 = _1683 + _1684;
        float _1686 = spvQuadSwap(_1685, 1u);
        uint _1689 = (_652 + 384u) >> 2u;
        uint _1692 = _1689 + 1u;
        uint _1695 = _1689 + 2u;
        uint _1698 = _1689 + 3u;
        half4 _1721 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1689] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1689] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1692] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1692] >> 16u)).x)));
        float2 _1724 = float2(_1721.xy * _687);
        float2 _1730 = float2(_1721.zw * _694);
        half4 _1755 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1695] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1695] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1698] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1698] >> 16u)).x)));
        float2 _1758 = float2(_1755.xy * _723);
        float2 _1765 = float2(_1755.zw * _731);
        float _1769 = (_1765.x + _1765.y) + ((_1758.x + _1758.y) + ((_1730.x + _1730.y) + (_1724.x + _1724.y)));
        float _1770 = spvQuadSwap(_1769, 0u);
        float _1771 = _1769 + _1770;
        float _1772 = spvQuadSwap(_1771, 1u);
        uint _1775 = (_652 + 416u) >> 2u;
        uint _1778 = _1775 + 1u;
        uint _1781 = _1775 + 2u;
        uint _1784 = _1775 + 3u;
        half4 _1807 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1775] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1775] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1778] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1778] >> 16u)).x)));
        float2 _1810 = float2(_1807.xy * _687);
        float2 _1816 = float2(_1807.zw * _694);
        half4 _1841 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1781] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1781] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1784] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1784] >> 16u)).x)));
        float2 _1844 = float2(_1841.xy * _723);
        float2 _1851 = float2(_1841.zw * _731);
        float _1855 = (_1851.x + _1851.y) + ((_1844.x + _1844.y) + ((_1816.x + _1816.y) + (_1810.x + _1810.y)));
        float _1856 = spvQuadSwap(_1855, 0u);
        float _1857 = _1855 + _1856;
        float _1858 = spvQuadSwap(_1857, 1u);
        uint _1861 = (_652 + 448u) >> 2u;
        uint _1864 = _1861 + 1u;
        uint _1867 = _1861 + 2u;
        uint _1870 = _1861 + 3u;
        half4 _1893 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1861] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1861] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1864] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1864] >> 16u)).x)));
        float2 _1896 = float2(_1893.xy * _687);
        float2 _1902 = float2(_1893.zw * _694);
        half4 _1927 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1867] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1867] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1870] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1870] >> 16u)).x)));
        float2 _1930 = float2(_1927.xy * _723);
        float2 _1937 = float2(_1927.zw * _731);
        float _1941 = (_1937.x + _1937.y) + ((_1930.x + _1930.y) + ((_1902.x + _1902.y) + (_1896.x + _1896.y)));
        float _1942 = spvQuadSwap(_1941, 0u);
        float _1943 = _1941 + _1942;
        float _1944 = spvQuadSwap(_1943, 1u);
        uint _1947 = (_652 + 480u) >> 2u;
        uint _1950 = _1947 + 1u;
        uint _1953 = _1947 + 2u;
        uint _1956 = _1947 + 3u;
        half4 _1979 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1947] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1947] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1950] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1950] >> 16u)).x)));
        float2 _1982 = float2(_1979.xy * _687);
        float2 _1988 = float2(_1979.zw * _694);
        half4 _2013 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1953] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1953] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1956] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1956] >> 16u)).x)));
        float2 _2016 = float2(_2013.xy * _723);
        float2 _2023 = float2(_2013.zw * _731);
        float _2027 = (_2023.x + _2023.y) + ((_2016.x + _2016.y) + ((_1988.x + _1988.y) + (_1982.x + _1982.y)));
        float _2028 = spvQuadSwap(_2027, 0u);
        float _2029 = _2027 + _2028;
        float _2030 = spvQuadSwap(_2029, 1u);
        if (all(_647 == uint2(0u)))
        {
            int4 _2077 = int4(rint((float4(_739 + _740, _825 + _826, _911 + _912, _997 + _998) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2105 = int4(rint((float4(_1083 + _1084, _1169 + _1170, _1255 + _1256, _1341 + _1342) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2133 = int4(rint((float4(_1427 + _1428, _1513 + _1514, _1599 + _1600, _1685 + _1686) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2161 = int4(rint((float4(_1771 + _1772, _1857 + _1858, _1943 + _1944, _2029 + _2030) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2189 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_176 / uint2(2u));
            uint4 _2195 = uint4(uint(_2189.x), uint(_2189.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2206 = ((((16u * _2195.x) + (61472u * _2195.y)) + _2195.z) + (132902464u * _2195.w)) >> 2u;
            ScratchBuffer._m0[_2206] = (((uint(clamp(_2077.x, -128, 127)) & 255u) | ((uint(clamp(_2077.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2077.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2077.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2206 + 1u] = (((uint(clamp(_2105.x, -128, 127)) & 255u) | ((uint(clamp(_2105.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2105.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2105.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2206 + 2u] = (((uint(clamp(_2133.x, -128, 127)) & 255u) | ((uint(clamp(_2133.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2133.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2133.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2206 + 3u] = (((uint(clamp(_2161.x, -128, 127)) & 255u) | ((uint(clamp(_2161.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2161.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2161.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

