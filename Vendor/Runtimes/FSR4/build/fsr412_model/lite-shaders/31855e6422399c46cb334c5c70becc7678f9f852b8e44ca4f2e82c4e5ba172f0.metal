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
        float2 _200 = (MLSR_Optimized_Constants.inv_scale * 0.5) - float2(0.5);
        float2 _203 = float2(_183);
        float2 _204 = _203 * MLSR_Optimized_Constants.inv_scale;
        float2 _208 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + _204) + MLSR_Optimized_Constants.jitter;
        int2 _210 = int2(floor(_208));
        int _211 = _210.x;
        int _212 = _211 + 1;
        int _213 = _210.y;
        int _214 = _213 + 1;
        uint _215 = uint(_211);
        uint _216 = uint(_213);
        int2 _227 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
        uint _234 = uint(_212);
        uint _243 = uint(_214);
        float _261 = _208.x;
        float _266 = MLSR_Optimized_Constants.scale.x * abs(float(_211) - _261);
        float _269 = exp((_266 * _266) * (-2.2634675502777099609375));
        float _273 = MLSR_Optimized_Constants.scale.x * abs(float(_212) - _261);
        float _276 = exp((_273 * _273) * (-2.2634675502777099609375));
        float _278 = _208.y;
        float _283 = MLSR_Optimized_Constants.scale.y * abs(float(_213) - _278);
        float _286 = exp((_283 * _283) * (-2.2634675502777099609375));
        float _290 = MLSR_Optimized_Constants.scale.y * abs(float(_214) - _278);
        float _293 = exp((_290 * _290) * (-2.2634675502777099609375));
        float _294 = _269 * _286;
        float _295 = _276 * _286;
        float _296 = _269 * _293;
        float _297 = _276 * _293;
        float _303 = precise::max(precise::max(precise::max(_294, _295), _296), _297);
        float3 _312 = (((((r_input_color.read(uint2(uint2(clamp(int2(uint2(_215, _216)), int2(0), _227))), 0u).xyz * 1.0) * _294) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_234, _216)), int2(0), _227))), 0u).xyz * 1.0) * _295)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_215, _243)), int2(0), _227))), 0u).xyz * 1.0) * _296)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_234, _243)), int2(0), _227))), 0u).xyz * 1.0) * _297)) / float3(((_294 + _295) + _296) + _297);
        float _313 = _312.x;
        float _315 = _312.z;
        float4 _316 = float4(_313, _312.y, _315, _303);
        float _317 = _303 * 0.100000001490116119384765625;
        int2 _321 = int2(rint(_204 + _200));
        float4 _323 = r_depth.read(uint2(uint2(_321)), 0u);
        float _324 = _323.x;
        int2 _329 = int2(rint(((_203 + float2(-1.0)) * MLSR_Optimized_Constants.inv_scale) + _200));
        float4 _331 = r_depth.read(uint2(uint2(_329)), 0u);
        float _332 = _331.x;
        bool _333 = _332 > _324;
        float _334 = _333 ? _332 : _324;
        int2 _341 = int2(rint(((_203 + float2(-1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _200));
        float4 _343 = r_depth.read(uint2(uint2(_341)), 0u);
        float _344 = _343.x;
        bool _345 = _344 > _334;
        float _346 = _345 ? _344 : _334;
        int2 _353 = int2(rint(((_203 + float2(-1.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _200));
        float4 _355 = r_depth.read(uint2(uint2(_353)), 0u);
        float _356 = _355.x;
        bool _357 = _356 > _346;
        float _358 = _357 ? _356 : _346;
        int2 _365 = int2(rint(((_203 + float2(0.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _200));
        float4 _367 = r_depth.read(uint2(uint2(_365)), 0u);
        float _368 = _367.x;
        bool _369 = _368 > _358;
        float _370 = _369 ? _368 : _358;
        int2 _377 = int2(rint(((_203 + float2(0.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _200));
        float4 _379 = r_depth.read(uint2(uint2(_377)), 0u);
        float _380 = _379.x;
        bool _381 = _380 > _370;
        float _382 = _381 ? _380 : _370;
        int2 _389 = int2(rint(((_203 + float2(1.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _200));
        float4 _391 = r_depth.read(uint2(uint2(_389)), 0u);
        float _392 = _391.x;
        bool _393 = _392 > _382;
        float _394 = _393 ? _392 : _382;
        int2 _401 = int2(rint(((_203 + float2(1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _200));
        float4 _403 = r_depth.read(uint2(uint2(_401)), 0u);
        float _404 = _403.x;
        bool _405 = _404 > _394;
        int2 _413 = int2(rint(((_203 + float2(1.0)) * MLSR_Optimized_Constants.inv_scale) + _200));
        float2 _429 = (r_velocity.read(uint2(uint2(select(select(select(select(select(select(select(select(_321, _329, bool2(_333)), _341, bool2(_345)), _353, bool2(_357)), _365, bool2(_369)), _377, bool2(_381)), _389, bool2(_393)), _401, bool2(_405)), _413, bool2(r_depth.read(uint2(uint2(_413)), 0u).x > (_405 ? _404 : _394))))), 0u).xy * MLSR_Optimized_Constants.mv_scale) - MLSR_Optimized_Constants.fMotionVectorJitterCancellation;
        float2 _448;
        bool _449;
        do
        {
            bool _439;
            if (!any(isnan(_429)))
            {
                _439 = any(isinf(_429));
            }
            else
            {
                _439 = true;
            }
            bool _445;
            if (!_439)
            {
                _445 = any(_429 > float2(1000000.0));
            }
            else
            {
                _445 = true;
            }
            if (_445)
            {
                _448 = float2(0.0);
                _449 = true;
                break;
            }
            _448 = _429;
            _449 = false;
            break;
        } while(false);
        float3 _472;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _472 = _316.xyz;
        }
        else
        {
            _472 = float3(0.0);
        }
        bool _482;
        if (!_449)
        {
            _482 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _482 = false;
        }
        float4 _652;
        float3 _653;
        if (_482)
        {
            float2 _486 = _203 + (float2((abs(_448.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _448.x, (abs(_448.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _448.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _487 = _486 + float2(0.5);
            float _491 = _486.x;
            bool _498;
            if (0.0 <= _491)
            {
                _498 = _491 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _498 = false;
            }
            bool _503;
            if (_498)
            {
                _503 = 0.0 <= _486.y;
            }
            else
            {
                _503 = false;
            }
            bool _510;
            if (_503)
            {
                _510 = _486.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _510 = false;
            }
            float4 _643;
            float3 _644;
            if (_510)
            {
                float2 _513 = floor(_486);
                float2 _514 = _513 + float2(0.5);
                float2 _515 = _487 - _514;
                float2 _516 = _515 * 0.5;
                float2 _520 = _515 * (float2(-0.5) + (_515 * (float2(1.0) - _516)));
                float2 _521 = _515 * _515;
                float2 _522 = _515 * 1.5;
                float2 _529 = _515 * (float2(0.5) + (_515 * (float2(2.0) - _522)));
                float2 _531 = _521 * (float2(-0.5) + _516);
                float2 _532 = (float2(1.0) + (_521 * (float2(-2.5) + _522))) + _529;
                float2 _537 = (_513 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _538 = (_513 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _539 = (_514 + (_529 / _532)) / MLSR_Optimized_Constants.tex_size;
                float _542 = _537.x;
                float _543 = _537.y;
                float _548 = _520.x;
                float _550 = _520.y;
                float _560 = _532.x;
                float _566 = _538.x;
                float _572 = _531.x;
                float _585 = _532.y;
                float _609 = _538.y;
                float _616 = _531.y;
                float3 _637 = (((((((((float3(r_history_color.sample(g_history_sampler, _537, level(0.0)).xyz) * _548) * _550) + ((float3(r_history_color.sample(g_history_sampler, float2(_539.x, _543), level(0.0)).xyz) * _560) * _550)) + ((float3(r_history_color.sample(g_history_sampler, float2(_566, _543), level(0.0)).xyz) * _572) * _550)) + ((float3(r_history_color.sample(g_history_sampler, float2(_542, _539.y), level(0.0)).xyz) * _548) * _585)) + ((float3(r_history_color.sample(g_history_sampler, _539, level(0.0)).xyz) * _560) * _585)) + ((float3(r_history_color.sample(g_history_sampler, float2(_566, _539.y), level(0.0)).xyz) * _572) * _585)) + ((float3(r_history_color.sample(g_history_sampler, float2(_542, _609), level(0.0)).xyz) * _548) * _616)) + ((float3(r_history_color.sample(g_history_sampler, float2(_539.x, _609), level(0.0)).xyz) * _560) * _616)) + ((float3(r_history_color.sample(g_history_sampler, _538, level(0.0)).xyz) * _572) * _616);
                _643 = float4(r_recurrent_0.sample(g_history_sampler, (_487 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _644 = _637;
            }
            else
            {
                _643 = float4(0.0);
                _644 = _472;
            }
            _652 = _643;
            _653 = (_316.xyz * _317) + ((precise::max(_644, float3(0.0)) * 1.0) * (1.0 - _317));
        }
        else
        {
            _652 = float4(0.0);
            _653 = _472;
        }
        rw_reprojected_color.write(half3(_653).xyzz, uint2(_183));
        float _660 = ((_313 * 0.2125999927520751953125) + (_312.y * 0.715200006961822509765625)) + (_315 * 0.072200000286102294921875);
        float _670 = ((_653.x * 0.2125999927520751953125) + (_653.y * 0.715200006961822509765625)) + (_653.z * 0.072200000286102294921875);
        half4 _693 = half4((half(2.0) * half(_660)) - half(1.0), (half(2.0) * half(_670)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_315 - _660) - (_653.z - _670)), 2.0) + powr(0.635001242160797119140625 * ((_313 - _660) - (_653.x - _670)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_652.x)) - half(1.0));
        half4 _706 = half4((half(2.0) * half(_652.y)) - half(1.0), (half(2.0) * half(_652.z)) - half(1.0), (half(2.0) * half(_652.w)) - half(1.0), half(0.0));
        uint2 _707 = _175 % uint2(2u);
        uint _712 = (16u * _707.x) + (512u * _707.y);
        uint _713 = _712 >> 2u;
        uint _716 = _713 + 1u;
        uint _719 = _713 + 2u;
        uint _722 = _713 + 3u;
        half4 _745 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_713] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_713] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_716] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_716] >> 16u)).x)));
        half2 _747 = _693.xy;
        float2 _749 = float2(_745.xy * _747);
        half2 _754 = _693.zw;
        float2 _756 = float2(_745.zw * _754);
        half4 _781 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_719] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_719] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_722] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_722] >> 16u)).x)));
        half2 _783 = _706.xy;
        float2 _785 = float2(_781.xy * _783);
        half2 _791 = _706.zw;
        float2 _793 = float2(_781.zw * _791);
        float _797 = (_793.x + _793.y) + ((_785.x + _785.y) + ((_756.x + _756.y) + (_749.x + _749.y)));
        float _798 = spvQuadSwap(_797, 0u);
        float _799 = _797 + _798;
        float _800 = spvQuadSwap(_799, 1u);
        uint _803 = (_712 + 32u) >> 2u;
        uint _806 = _803 + 1u;
        uint _809 = _803 + 2u;
        uint _812 = _803 + 3u;
        half4 _835 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_803] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_803] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_806] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_806] >> 16u)).x)));
        float2 _838 = float2(_835.xy * _747);
        float2 _844 = float2(_835.zw * _754);
        half4 _869 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_809] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_809] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_812] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_812] >> 16u)).x)));
        float2 _872 = float2(_869.xy * _783);
        float2 _879 = float2(_869.zw * _791);
        float _883 = (_879.x + _879.y) + ((_872.x + _872.y) + ((_844.x + _844.y) + (_838.x + _838.y)));
        float _884 = spvQuadSwap(_883, 0u);
        float _885 = _883 + _884;
        float _886 = spvQuadSwap(_885, 1u);
        uint _889 = (_712 + 64u) >> 2u;
        uint _892 = _889 + 1u;
        uint _895 = _889 + 2u;
        uint _898 = _889 + 3u;
        half4 _921 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_889] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_889] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_892] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_892] >> 16u)).x)));
        float2 _924 = float2(_921.xy * _747);
        float2 _930 = float2(_921.zw * _754);
        half4 _955 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_895] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_895] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_898] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_898] >> 16u)).x)));
        float2 _958 = float2(_955.xy * _783);
        float2 _965 = float2(_955.zw * _791);
        float _969 = (_965.x + _965.y) + ((_958.x + _958.y) + ((_930.x + _930.y) + (_924.x + _924.y)));
        float _970 = spvQuadSwap(_969, 0u);
        float _971 = _969 + _970;
        float _972 = spvQuadSwap(_971, 1u);
        uint _975 = (_712 + 96u) >> 2u;
        uint _978 = _975 + 1u;
        uint _981 = _975 + 2u;
        uint _984 = _975 + 3u;
        half4 _1007 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_975] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_975] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_978] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_978] >> 16u)).x)));
        float2 _1010 = float2(_1007.xy * _747);
        float2 _1016 = float2(_1007.zw * _754);
        half4 _1041 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_981] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_981] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_984] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_984] >> 16u)).x)));
        float2 _1044 = float2(_1041.xy * _783);
        float2 _1051 = float2(_1041.zw * _791);
        float _1055 = (_1051.x + _1051.y) + ((_1044.x + _1044.y) + ((_1016.x + _1016.y) + (_1010.x + _1010.y)));
        float _1056 = spvQuadSwap(_1055, 0u);
        float _1057 = _1055 + _1056;
        float _1058 = spvQuadSwap(_1057, 1u);
        uint _1061 = (_712 + 128u) >> 2u;
        uint _1064 = _1061 + 1u;
        uint _1067 = _1061 + 2u;
        uint _1070 = _1061 + 3u;
        half4 _1093 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1061] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1061] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1064] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1064] >> 16u)).x)));
        float2 _1096 = float2(_1093.xy * _747);
        float2 _1102 = float2(_1093.zw * _754);
        half4 _1127 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1067] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1067] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1070] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1070] >> 16u)).x)));
        float2 _1130 = float2(_1127.xy * _783);
        float2 _1137 = float2(_1127.zw * _791);
        float _1141 = (_1137.x + _1137.y) + ((_1130.x + _1130.y) + ((_1102.x + _1102.y) + (_1096.x + _1096.y)));
        float _1142 = spvQuadSwap(_1141, 0u);
        float _1143 = _1141 + _1142;
        float _1144 = spvQuadSwap(_1143, 1u);
        uint _1147 = (_712 + 160u) >> 2u;
        uint _1150 = _1147 + 1u;
        uint _1153 = _1147 + 2u;
        uint _1156 = _1147 + 3u;
        half4 _1179 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1147] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1147] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1150] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1150] >> 16u)).x)));
        float2 _1182 = float2(_1179.xy * _747);
        float2 _1188 = float2(_1179.zw * _754);
        half4 _1213 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1153] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1153] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1156] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1156] >> 16u)).x)));
        float2 _1216 = float2(_1213.xy * _783);
        float2 _1223 = float2(_1213.zw * _791);
        float _1227 = (_1223.x + _1223.y) + ((_1216.x + _1216.y) + ((_1188.x + _1188.y) + (_1182.x + _1182.y)));
        float _1228 = spvQuadSwap(_1227, 0u);
        float _1229 = _1227 + _1228;
        float _1230 = spvQuadSwap(_1229, 1u);
        uint _1233 = (_712 + 192u) >> 2u;
        uint _1236 = _1233 + 1u;
        uint _1239 = _1233 + 2u;
        uint _1242 = _1233 + 3u;
        half4 _1265 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1233] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1233] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1236] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1236] >> 16u)).x)));
        float2 _1268 = float2(_1265.xy * _747);
        float2 _1274 = float2(_1265.zw * _754);
        half4 _1299 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1239] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1239] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1242] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1242] >> 16u)).x)));
        float2 _1302 = float2(_1299.xy * _783);
        float2 _1309 = float2(_1299.zw * _791);
        float _1313 = (_1309.x + _1309.y) + ((_1302.x + _1302.y) + ((_1274.x + _1274.y) + (_1268.x + _1268.y)));
        float _1314 = spvQuadSwap(_1313, 0u);
        float _1315 = _1313 + _1314;
        float _1316 = spvQuadSwap(_1315, 1u);
        uint _1319 = (_712 + 224u) >> 2u;
        uint _1322 = _1319 + 1u;
        uint _1325 = _1319 + 2u;
        uint _1328 = _1319 + 3u;
        half4 _1351 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1319] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1319] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1322] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1322] >> 16u)).x)));
        float2 _1354 = float2(_1351.xy * _747);
        float2 _1360 = float2(_1351.zw * _754);
        half4 _1385 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1325] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1325] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1328] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1328] >> 16u)).x)));
        float2 _1388 = float2(_1385.xy * _783);
        float2 _1395 = float2(_1385.zw * _791);
        float _1399 = (_1395.x + _1395.y) + ((_1388.x + _1388.y) + ((_1360.x + _1360.y) + (_1354.x + _1354.y)));
        float _1400 = spvQuadSwap(_1399, 0u);
        float _1401 = _1399 + _1400;
        float _1402 = spvQuadSwap(_1401, 1u);
        uint _1405 = (_712 + 256u) >> 2u;
        uint _1408 = _1405 + 1u;
        uint _1411 = _1405 + 2u;
        uint _1414 = _1405 + 3u;
        half4 _1437 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1405] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1405] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1408] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1408] >> 16u)).x)));
        float2 _1440 = float2(_1437.xy * _747);
        float2 _1446 = float2(_1437.zw * _754);
        half4 _1471 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1411] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1411] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1414] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1414] >> 16u)).x)));
        float2 _1474 = float2(_1471.xy * _783);
        float2 _1481 = float2(_1471.zw * _791);
        float _1485 = (_1481.x + _1481.y) + ((_1474.x + _1474.y) + ((_1446.x + _1446.y) + (_1440.x + _1440.y)));
        float _1486 = spvQuadSwap(_1485, 0u);
        float _1487 = _1485 + _1486;
        float _1488 = spvQuadSwap(_1487, 1u);
        uint _1491 = (_712 + 288u) >> 2u;
        uint _1494 = _1491 + 1u;
        uint _1497 = _1491 + 2u;
        uint _1500 = _1491 + 3u;
        half4 _1523 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1491] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1491] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1494] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1494] >> 16u)).x)));
        float2 _1526 = float2(_1523.xy * _747);
        float2 _1532 = float2(_1523.zw * _754);
        half4 _1557 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1497] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1497] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1500] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1500] >> 16u)).x)));
        float2 _1560 = float2(_1557.xy * _783);
        float2 _1567 = float2(_1557.zw * _791);
        float _1571 = (_1567.x + _1567.y) + ((_1560.x + _1560.y) + ((_1532.x + _1532.y) + (_1526.x + _1526.y)));
        float _1572 = spvQuadSwap(_1571, 0u);
        float _1573 = _1571 + _1572;
        float _1574 = spvQuadSwap(_1573, 1u);
        uint _1577 = (_712 + 320u) >> 2u;
        uint _1580 = _1577 + 1u;
        uint _1583 = _1577 + 2u;
        uint _1586 = _1577 + 3u;
        half4 _1609 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1577] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1577] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1580] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1580] >> 16u)).x)));
        float2 _1612 = float2(_1609.xy * _747);
        float2 _1618 = float2(_1609.zw * _754);
        half4 _1643 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1583] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1583] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1586] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1586] >> 16u)).x)));
        float2 _1646 = float2(_1643.xy * _783);
        float2 _1653 = float2(_1643.zw * _791);
        float _1657 = (_1653.x + _1653.y) + ((_1646.x + _1646.y) + ((_1618.x + _1618.y) + (_1612.x + _1612.y)));
        float _1658 = spvQuadSwap(_1657, 0u);
        float _1659 = _1657 + _1658;
        float _1660 = spvQuadSwap(_1659, 1u);
        uint _1663 = (_712 + 352u) >> 2u;
        uint _1666 = _1663 + 1u;
        uint _1669 = _1663 + 2u;
        uint _1672 = _1663 + 3u;
        half4 _1695 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1663] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1663] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1666] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1666] >> 16u)).x)));
        float2 _1698 = float2(_1695.xy * _747);
        float2 _1704 = float2(_1695.zw * _754);
        half4 _1729 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1669] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1669] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1672] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1672] >> 16u)).x)));
        float2 _1732 = float2(_1729.xy * _783);
        float2 _1739 = float2(_1729.zw * _791);
        float _1743 = (_1739.x + _1739.y) + ((_1732.x + _1732.y) + ((_1704.x + _1704.y) + (_1698.x + _1698.y)));
        float _1744 = spvQuadSwap(_1743, 0u);
        float _1745 = _1743 + _1744;
        float _1746 = spvQuadSwap(_1745, 1u);
        uint _1749 = (_712 + 384u) >> 2u;
        uint _1752 = _1749 + 1u;
        uint _1755 = _1749 + 2u;
        uint _1758 = _1749 + 3u;
        half4 _1781 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1749] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1749] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1752] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1752] >> 16u)).x)));
        float2 _1784 = float2(_1781.xy * _747);
        float2 _1790 = float2(_1781.zw * _754);
        half4 _1815 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1755] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1755] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1758] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1758] >> 16u)).x)));
        float2 _1818 = float2(_1815.xy * _783);
        float2 _1825 = float2(_1815.zw * _791);
        float _1829 = (_1825.x + _1825.y) + ((_1818.x + _1818.y) + ((_1790.x + _1790.y) + (_1784.x + _1784.y)));
        float _1830 = spvQuadSwap(_1829, 0u);
        float _1831 = _1829 + _1830;
        float _1832 = spvQuadSwap(_1831, 1u);
        uint _1835 = (_712 + 416u) >> 2u;
        uint _1838 = _1835 + 1u;
        uint _1841 = _1835 + 2u;
        uint _1844 = _1835 + 3u;
        half4 _1867 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1835] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1835] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1838] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1838] >> 16u)).x)));
        float2 _1870 = float2(_1867.xy * _747);
        float2 _1876 = float2(_1867.zw * _754);
        half4 _1901 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1841] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1841] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1844] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1844] >> 16u)).x)));
        float2 _1904 = float2(_1901.xy * _783);
        float2 _1911 = float2(_1901.zw * _791);
        float _1915 = (_1911.x + _1911.y) + ((_1904.x + _1904.y) + ((_1876.x + _1876.y) + (_1870.x + _1870.y)));
        float _1916 = spvQuadSwap(_1915, 0u);
        float _1917 = _1915 + _1916;
        float _1918 = spvQuadSwap(_1917, 1u);
        uint _1921 = (_712 + 448u) >> 2u;
        uint _1924 = _1921 + 1u;
        uint _1927 = _1921 + 2u;
        uint _1930 = _1921 + 3u;
        half4 _1953 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1921] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1921] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1924] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1924] >> 16u)).x)));
        float2 _1956 = float2(_1953.xy * _747);
        float2 _1962 = float2(_1953.zw * _754);
        half4 _1987 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1927] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1927] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1930] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1930] >> 16u)).x)));
        float2 _1990 = float2(_1987.xy * _783);
        float2 _1997 = float2(_1987.zw * _791);
        float _2001 = (_1997.x + _1997.y) + ((_1990.x + _1990.y) + ((_1962.x + _1962.y) + (_1956.x + _1956.y)));
        float _2002 = spvQuadSwap(_2001, 0u);
        float _2003 = _2001 + _2002;
        float _2004 = spvQuadSwap(_2003, 1u);
        uint _2007 = (_712 + 480u) >> 2u;
        uint _2010 = _2007 + 1u;
        uint _2013 = _2007 + 2u;
        uint _2016 = _2007 + 3u;
        half4 _2039 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2007] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2007] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2010] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2010] >> 16u)).x)));
        float2 _2042 = float2(_2039.xy * _747);
        float2 _2048 = float2(_2039.zw * _754);
        half4 _2073 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2013] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2013] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2016] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2016] >> 16u)).x)));
        float2 _2076 = float2(_2073.xy * _783);
        float2 _2083 = float2(_2073.zw * _791);
        float _2087 = (_2083.x + _2083.y) + ((_2076.x + _2076.y) + ((_2048.x + _2048.y) + (_2042.x + _2042.y)));
        float _2088 = spvQuadSwap(_2087, 0u);
        float _2089 = _2087 + _2088;
        float _2090 = spvQuadSwap(_2089, 1u);
        if (all(_707 == uint2(0u)))
        {
            int4 _2137 = int4(rint((float4(_799 + _800, _885 + _886, _971 + _972, _1057 + _1058) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2165 = int4(rint((float4(_1143 + _1144, _1229 + _1230, _1315 + _1316, _1401 + _1402) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2193 = int4(rint((float4(_1487 + _1488, _1573 + _1574, _1659 + _1660, _1745 + _1746) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2221 = int4(rint((float4(_1831 + _1832, _1917 + _1918, _2003 + _2004, _2089 + _2090) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2249 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_175 / uint2(2u));
            uint4 _2255 = uint4(uint(_2249.x), uint(_2249.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2266 = ((((16u * _2255.x) + (61472u * _2255.y)) + _2255.z) + (132902464u * _2255.w)) >> 2u;
            ScratchBuffer._m0[_2266] = (((uint(clamp(_2137.x, -128, 127)) & 255u) | ((uint(clamp(_2137.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2137.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2137.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2266 + 1u] = (((uint(clamp(_2165.x, -128, 127)) & 255u) | ((uint(clamp(_2165.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2165.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2165.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2266 + 2u] = (((uint(clamp(_2193.x, -128, 127)) & 255u) | ((uint(clamp(_2193.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2193.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2193.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2266 + 3u] = (((uint(clamp(_2221.x, -128, 127)) & 255u) | ((uint(clamp(_2221.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2221.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2221.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

