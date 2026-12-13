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
        uint _164 = gl_LocalInvocationID.x >> 2u;
        uint2 _174 = uint2(((_164 % 8u) << 1u) | (gl_LocalInvocationID.x & 1u), ((_164 / 8u) << 1u) | ((gl_LocalInvocationID.x & 3u) >> 1u));
        uint2 _182 = _174 + uint2(gl_WorkGroupID.x * 16u, gl_WorkGroupID.y * 16u);
        bool _193;
        if (_182.x < MLSR_Optimized_Constants.width)
        {
            _193 = _182.y >= MLSR_Optimized_Constants.height;
        }
        else
        {
            _193 = true;
        }
        if (_193)
        {
            break;
        }
        float2 _199 = (MLSR_Optimized_Constants.inv_scale * 0.5) - float2(0.5);
        float2 _202 = float2(_182);
        float2 _203 = _202 * MLSR_Optimized_Constants.inv_scale;
        float2 _207 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + _203) + MLSR_Optimized_Constants.jitter;
        int2 _209 = int2(floor(_207));
        int _210 = _209.x;
        int _211 = _210 + 1;
        int _212 = _209.y;
        int _213 = _212 + 1;
        uint _214 = uint(_210);
        uint _215 = uint(_212);
        int2 _226 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
        uint _233 = uint(_211);
        uint _242 = uint(_213);
        float _260 = _207.x;
        float _265 = MLSR_Optimized_Constants.scale.x * abs(float(_210) - _260);
        float _268 = exp((_265 * _265) * (-2.2634675502777099609375));
        float _272 = MLSR_Optimized_Constants.scale.x * abs(float(_211) - _260);
        float _275 = exp((_272 * _272) * (-2.2634675502777099609375));
        float _277 = _207.y;
        float _282 = MLSR_Optimized_Constants.scale.y * abs(float(_212) - _277);
        float _285 = exp((_282 * _282) * (-2.2634675502777099609375));
        float _289 = MLSR_Optimized_Constants.scale.y * abs(float(_213) - _277);
        float _292 = exp((_289 * _289) * (-2.2634675502777099609375));
        float _293 = _268 * _285;
        float _294 = _275 * _285;
        float _295 = _268 * _292;
        float _296 = _275 * _292;
        float _302 = precise::max(precise::max(precise::max(_293, _294), _295), _296);
        float3 _311 = (((((r_input_color.read(uint2(uint2(clamp(int2(uint2(_214, _215)), int2(0), _226))), 0u).xyz * 1.0) * _293) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_233, _215)), int2(0), _226))), 0u).xyz * 1.0) * _294)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_214, _242)), int2(0), _226))), 0u).xyz * 1.0) * _295)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_233, _242)), int2(0), _226))), 0u).xyz * 1.0) * _296)) / float3(((_293 + _294) + _295) + _296);
        float _312 = _311.x;
        float _314 = _311.z;
        float4 _315 = float4(_312, _311.y, _314, _302);
        float _316 = _302 * 0.100000001490116119384765625;
        int2 _320 = int2(rint(_203 + _199));
        float4 _322 = r_depth.read(uint2(uint2(_320)), 0u);
        float _323 = _322.x;
        int2 _328 = int2(rint(((_202 + float2(-1.0)) * MLSR_Optimized_Constants.inv_scale) + _199));
        float4 _330 = r_depth.read(uint2(uint2(_328)), 0u);
        float _331 = _330.x;
        bool _332 = _331 > _323;
        float _333 = _332 ? _331 : _323;
        int2 _340 = int2(rint(((_202 + float2(-1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _199));
        float4 _342 = r_depth.read(uint2(uint2(_340)), 0u);
        float _343 = _342.x;
        bool _344 = _343 > _333;
        float _345 = _344 ? _343 : _333;
        int2 _352 = int2(rint(((_202 + float2(-1.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _199));
        float4 _354 = r_depth.read(uint2(uint2(_352)), 0u);
        float _355 = _354.x;
        bool _356 = _355 > _345;
        float _357 = _356 ? _355 : _345;
        int2 _364 = int2(rint(((_202 + float2(0.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _199));
        float4 _366 = r_depth.read(uint2(uint2(_364)), 0u);
        float _367 = _366.x;
        bool _368 = _367 > _357;
        float _369 = _368 ? _367 : _357;
        int2 _376 = int2(rint(((_202 + float2(0.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _199));
        float4 _378 = r_depth.read(uint2(uint2(_376)), 0u);
        float _379 = _378.x;
        bool _380 = _379 > _369;
        float _381 = _380 ? _379 : _369;
        int2 _388 = int2(rint(((_202 + float2(1.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _199));
        float4 _390 = r_depth.read(uint2(uint2(_388)), 0u);
        float _391 = _390.x;
        bool _392 = _391 > _381;
        float _393 = _392 ? _391 : _381;
        int2 _400 = int2(rint(((_202 + float2(1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _199));
        float4 _402 = r_depth.read(uint2(uint2(_400)), 0u);
        float _403 = _402.x;
        bool _404 = _403 > _393;
        int2 _412 = int2(rint(((_202 + float2(1.0)) * MLSR_Optimized_Constants.inv_scale) + _199));
        float2 _425 = r_velocity.read(uint2(uint2(select(select(select(select(select(select(select(select(_320, _328, bool2(_332)), _340, bool2(_344)), _352, bool2(_356)), _364, bool2(_368)), _376, bool2(_380)), _388, bool2(_392)), _400, bool2(_404)), _412, bool2(r_depth.read(uint2(uint2(_412)), 0u).x > (_404 ? _403 : _393))))), 0u).xy * MLSR_Optimized_Constants.mv_scale;
        float2 _444;
        bool _445;
        do
        {
            bool _435;
            if (!any(isnan(_425)))
            {
                _435 = any(isinf(_425));
            }
            else
            {
                _435 = true;
            }
            bool _441;
            if (!_435)
            {
                _441 = any(_425 > float2(1000000.0));
            }
            else
            {
                _441 = true;
            }
            if (_441)
            {
                _444 = float2(0.0);
                _445 = true;
                break;
            }
            _444 = _425;
            _445 = false;
            break;
        } while(false);
        float3 _468;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _468 = _315.xyz;
        }
        else
        {
            _468 = float3(0.0);
        }
        bool _478;
        if (!_445)
        {
            _478 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _478 = false;
        }
        float4 _648;
        float3 _649;
        if (_478)
        {
            float2 _482 = _202 + (float2((abs(_444.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _444.x, (abs(_444.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _444.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _483 = _482 + float2(0.5);
            float _487 = _482.x;
            bool _494;
            if (0.0 <= _487)
            {
                _494 = _487 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _494 = false;
            }
            bool _499;
            if (_494)
            {
                _499 = 0.0 <= _482.y;
            }
            else
            {
                _499 = false;
            }
            bool _506;
            if (_499)
            {
                _506 = _482.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _506 = false;
            }
            float4 _639;
            float3 _640;
            if (_506)
            {
                float2 _509 = floor(_482);
                float2 _510 = _509 + float2(0.5);
                float2 _511 = _483 - _510;
                float2 _512 = _511 * 0.5;
                float2 _516 = _511 * (float2(-0.5) + (_511 * (float2(1.0) - _512)));
                float2 _517 = _511 * _511;
                float2 _518 = _511 * 1.5;
                float2 _525 = _511 * (float2(0.5) + (_511 * (float2(2.0) - _518)));
                float2 _527 = _517 * (float2(-0.5) + _512);
                float2 _528 = (float2(1.0) + (_517 * (float2(-2.5) + _518))) + _525;
                float2 _533 = (_509 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _534 = (_509 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _535 = (_510 + (_525 / _528)) / MLSR_Optimized_Constants.tex_size;
                float _538 = _533.x;
                float _539 = _533.y;
                float _544 = _516.x;
                float _546 = _516.y;
                float _556 = _528.x;
                float _562 = _534.x;
                float _568 = _527.x;
                float _581 = _528.y;
                float _605 = _534.y;
                float _612 = _527.y;
                float3 _633 = (((((((((float3(r_history_color.sample(g_history_sampler, _533, level(0.0)).xyz) * _544) * _546) + ((float3(r_history_color.sample(g_history_sampler, float2(_535.x, _539), level(0.0)).xyz) * _556) * _546)) + ((float3(r_history_color.sample(g_history_sampler, float2(_562, _539), level(0.0)).xyz) * _568) * _546)) + ((float3(r_history_color.sample(g_history_sampler, float2(_538, _535.y), level(0.0)).xyz) * _544) * _581)) + ((float3(r_history_color.sample(g_history_sampler, _535, level(0.0)).xyz) * _556) * _581)) + ((float3(r_history_color.sample(g_history_sampler, float2(_562, _535.y), level(0.0)).xyz) * _568) * _581)) + ((float3(r_history_color.sample(g_history_sampler, float2(_538, _605), level(0.0)).xyz) * _544) * _612)) + ((float3(r_history_color.sample(g_history_sampler, float2(_535.x, _605), level(0.0)).xyz) * _556) * _612)) + ((float3(r_history_color.sample(g_history_sampler, _534, level(0.0)).xyz) * _568) * _612);
                _639 = float4(r_recurrent_0.sample(g_history_sampler, (_483 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _640 = _633;
            }
            else
            {
                _639 = float4(0.0);
                _640 = _468;
            }
            _648 = _639;
            _649 = (_315.xyz * _316) + ((precise::max(_640, float3(0.0)) * 1.0) * (1.0 - _316));
        }
        else
        {
            _648 = float4(0.0);
            _649 = _468;
        }
        rw_reprojected_color.write(half3(_649).xyzz, uint2(_182));
        float _656 = ((_312 * 0.2125999927520751953125) + (_311.y * 0.715200006961822509765625)) + (_314 * 0.072200000286102294921875);
        float _666 = ((_649.x * 0.2125999927520751953125) + (_649.y * 0.715200006961822509765625)) + (_649.z * 0.072200000286102294921875);
        half4 _689 = half4((half(2.0) * half(_656)) - half(1.0), (half(2.0) * half(_666)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_314 - _656) - (_649.z - _666)), 2.0) + powr(0.635001242160797119140625 * ((_312 - _656) - (_649.x - _666)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_648.x)) - half(1.0));
        half4 _702 = half4((half(2.0) * half(_648.y)) - half(1.0), (half(2.0) * half(_648.z)) - half(1.0), (half(2.0) * half(_648.w)) - half(1.0), half(0.0));
        uint2 _703 = _174 % uint2(2u);
        uint _708 = (16u * _703.x) + (512u * _703.y);
        uint _709 = _708 >> 2u;
        uint _712 = _709 + 1u;
        uint _715 = _709 + 2u;
        uint _718 = _709 + 3u;
        half4 _741 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_709] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_709] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_712] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_712] >> 16u)).x)));
        half2 _743 = _689.xy;
        float2 _745 = float2(_741.xy * _743);
        half2 _750 = _689.zw;
        float2 _752 = float2(_741.zw * _750);
        half4 _777 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_715] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_715] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_718] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_718] >> 16u)).x)));
        half2 _779 = _702.xy;
        float2 _781 = float2(_777.xy * _779);
        half2 _787 = _702.zw;
        float2 _789 = float2(_777.zw * _787);
        float _793 = (_789.x + _789.y) + ((_781.x + _781.y) + ((_752.x + _752.y) + (_745.x + _745.y)));
        float _794 = spvQuadSwap(_793, 0u);
        float _795 = _793 + _794;
        float _796 = spvQuadSwap(_795, 1u);
        uint _799 = (_708 + 32u) >> 2u;
        uint _802 = _799 + 1u;
        uint _805 = _799 + 2u;
        uint _808 = _799 + 3u;
        half4 _831 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_799] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_799] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_802] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_802] >> 16u)).x)));
        float2 _834 = float2(_831.xy * _743);
        float2 _840 = float2(_831.zw * _750);
        half4 _865 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_805] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_805] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_808] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_808] >> 16u)).x)));
        float2 _868 = float2(_865.xy * _779);
        float2 _875 = float2(_865.zw * _787);
        float _879 = (_875.x + _875.y) + ((_868.x + _868.y) + ((_840.x + _840.y) + (_834.x + _834.y)));
        float _880 = spvQuadSwap(_879, 0u);
        float _881 = _879 + _880;
        float _882 = spvQuadSwap(_881, 1u);
        uint _885 = (_708 + 64u) >> 2u;
        uint _888 = _885 + 1u;
        uint _891 = _885 + 2u;
        uint _894 = _885 + 3u;
        half4 _917 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_885] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_885] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_888] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_888] >> 16u)).x)));
        float2 _920 = float2(_917.xy * _743);
        float2 _926 = float2(_917.zw * _750);
        half4 _951 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_891] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_891] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_894] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_894] >> 16u)).x)));
        float2 _954 = float2(_951.xy * _779);
        float2 _961 = float2(_951.zw * _787);
        float _965 = (_961.x + _961.y) + ((_954.x + _954.y) + ((_926.x + _926.y) + (_920.x + _920.y)));
        float _966 = spvQuadSwap(_965, 0u);
        float _967 = _965 + _966;
        float _968 = spvQuadSwap(_967, 1u);
        uint _971 = (_708 + 96u) >> 2u;
        uint _974 = _971 + 1u;
        uint _977 = _971 + 2u;
        uint _980 = _971 + 3u;
        half4 _1003 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_971] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_971] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_974] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_974] >> 16u)).x)));
        float2 _1006 = float2(_1003.xy * _743);
        float2 _1012 = float2(_1003.zw * _750);
        half4 _1037 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_977] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_977] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_980] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_980] >> 16u)).x)));
        float2 _1040 = float2(_1037.xy * _779);
        float2 _1047 = float2(_1037.zw * _787);
        float _1051 = (_1047.x + _1047.y) + ((_1040.x + _1040.y) + ((_1012.x + _1012.y) + (_1006.x + _1006.y)));
        float _1052 = spvQuadSwap(_1051, 0u);
        float _1053 = _1051 + _1052;
        float _1054 = spvQuadSwap(_1053, 1u);
        uint _1057 = (_708 + 128u) >> 2u;
        uint _1060 = _1057 + 1u;
        uint _1063 = _1057 + 2u;
        uint _1066 = _1057 + 3u;
        half4 _1089 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1057] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1057] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1060] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1060] >> 16u)).x)));
        float2 _1092 = float2(_1089.xy * _743);
        float2 _1098 = float2(_1089.zw * _750);
        half4 _1123 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1063] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1063] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1066] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1066] >> 16u)).x)));
        float2 _1126 = float2(_1123.xy * _779);
        float2 _1133 = float2(_1123.zw * _787);
        float _1137 = (_1133.x + _1133.y) + ((_1126.x + _1126.y) + ((_1098.x + _1098.y) + (_1092.x + _1092.y)));
        float _1138 = spvQuadSwap(_1137, 0u);
        float _1139 = _1137 + _1138;
        float _1140 = spvQuadSwap(_1139, 1u);
        uint _1143 = (_708 + 160u) >> 2u;
        uint _1146 = _1143 + 1u;
        uint _1149 = _1143 + 2u;
        uint _1152 = _1143 + 3u;
        half4 _1175 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1143] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1143] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1146] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1146] >> 16u)).x)));
        float2 _1178 = float2(_1175.xy * _743);
        float2 _1184 = float2(_1175.zw * _750);
        half4 _1209 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1149] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1149] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1152] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1152] >> 16u)).x)));
        float2 _1212 = float2(_1209.xy * _779);
        float2 _1219 = float2(_1209.zw * _787);
        float _1223 = (_1219.x + _1219.y) + ((_1212.x + _1212.y) + ((_1184.x + _1184.y) + (_1178.x + _1178.y)));
        float _1224 = spvQuadSwap(_1223, 0u);
        float _1225 = _1223 + _1224;
        float _1226 = spvQuadSwap(_1225, 1u);
        uint _1229 = (_708 + 192u) >> 2u;
        uint _1232 = _1229 + 1u;
        uint _1235 = _1229 + 2u;
        uint _1238 = _1229 + 3u;
        half4 _1261 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1229] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1229] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1232] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1232] >> 16u)).x)));
        float2 _1264 = float2(_1261.xy * _743);
        float2 _1270 = float2(_1261.zw * _750);
        half4 _1295 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1235] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1235] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1238] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1238] >> 16u)).x)));
        float2 _1298 = float2(_1295.xy * _779);
        float2 _1305 = float2(_1295.zw * _787);
        float _1309 = (_1305.x + _1305.y) + ((_1298.x + _1298.y) + ((_1270.x + _1270.y) + (_1264.x + _1264.y)));
        float _1310 = spvQuadSwap(_1309, 0u);
        float _1311 = _1309 + _1310;
        float _1312 = spvQuadSwap(_1311, 1u);
        uint _1315 = (_708 + 224u) >> 2u;
        uint _1318 = _1315 + 1u;
        uint _1321 = _1315 + 2u;
        uint _1324 = _1315 + 3u;
        half4 _1347 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1315] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1315] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1318] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1318] >> 16u)).x)));
        float2 _1350 = float2(_1347.xy * _743);
        float2 _1356 = float2(_1347.zw * _750);
        half4 _1381 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1321] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1321] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1324] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1324] >> 16u)).x)));
        float2 _1384 = float2(_1381.xy * _779);
        float2 _1391 = float2(_1381.zw * _787);
        float _1395 = (_1391.x + _1391.y) + ((_1384.x + _1384.y) + ((_1356.x + _1356.y) + (_1350.x + _1350.y)));
        float _1396 = spvQuadSwap(_1395, 0u);
        float _1397 = _1395 + _1396;
        float _1398 = spvQuadSwap(_1397, 1u);
        uint _1401 = (_708 + 256u) >> 2u;
        uint _1404 = _1401 + 1u;
        uint _1407 = _1401 + 2u;
        uint _1410 = _1401 + 3u;
        half4 _1433 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1401] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1401] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1404] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1404] >> 16u)).x)));
        float2 _1436 = float2(_1433.xy * _743);
        float2 _1442 = float2(_1433.zw * _750);
        half4 _1467 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1407] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1407] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1410] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1410] >> 16u)).x)));
        float2 _1470 = float2(_1467.xy * _779);
        float2 _1477 = float2(_1467.zw * _787);
        float _1481 = (_1477.x + _1477.y) + ((_1470.x + _1470.y) + ((_1442.x + _1442.y) + (_1436.x + _1436.y)));
        float _1482 = spvQuadSwap(_1481, 0u);
        float _1483 = _1481 + _1482;
        float _1484 = spvQuadSwap(_1483, 1u);
        uint _1487 = (_708 + 288u) >> 2u;
        uint _1490 = _1487 + 1u;
        uint _1493 = _1487 + 2u;
        uint _1496 = _1487 + 3u;
        half4 _1519 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1487] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1487] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1490] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1490] >> 16u)).x)));
        float2 _1522 = float2(_1519.xy * _743);
        float2 _1528 = float2(_1519.zw * _750);
        half4 _1553 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1493] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1493] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1496] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1496] >> 16u)).x)));
        float2 _1556 = float2(_1553.xy * _779);
        float2 _1563 = float2(_1553.zw * _787);
        float _1567 = (_1563.x + _1563.y) + ((_1556.x + _1556.y) + ((_1528.x + _1528.y) + (_1522.x + _1522.y)));
        float _1568 = spvQuadSwap(_1567, 0u);
        float _1569 = _1567 + _1568;
        float _1570 = spvQuadSwap(_1569, 1u);
        uint _1573 = (_708 + 320u) >> 2u;
        uint _1576 = _1573 + 1u;
        uint _1579 = _1573 + 2u;
        uint _1582 = _1573 + 3u;
        half4 _1605 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1573] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1573] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1576] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1576] >> 16u)).x)));
        float2 _1608 = float2(_1605.xy * _743);
        float2 _1614 = float2(_1605.zw * _750);
        half4 _1639 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1579] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1579] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1582] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1582] >> 16u)).x)));
        float2 _1642 = float2(_1639.xy * _779);
        float2 _1649 = float2(_1639.zw * _787);
        float _1653 = (_1649.x + _1649.y) + ((_1642.x + _1642.y) + ((_1614.x + _1614.y) + (_1608.x + _1608.y)));
        float _1654 = spvQuadSwap(_1653, 0u);
        float _1655 = _1653 + _1654;
        float _1656 = spvQuadSwap(_1655, 1u);
        uint _1659 = (_708 + 352u) >> 2u;
        uint _1662 = _1659 + 1u;
        uint _1665 = _1659 + 2u;
        uint _1668 = _1659 + 3u;
        half4 _1691 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1659] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1659] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1662] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1662] >> 16u)).x)));
        float2 _1694 = float2(_1691.xy * _743);
        float2 _1700 = float2(_1691.zw * _750);
        half4 _1725 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1665] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1665] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1668] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1668] >> 16u)).x)));
        float2 _1728 = float2(_1725.xy * _779);
        float2 _1735 = float2(_1725.zw * _787);
        float _1739 = (_1735.x + _1735.y) + ((_1728.x + _1728.y) + ((_1700.x + _1700.y) + (_1694.x + _1694.y)));
        float _1740 = spvQuadSwap(_1739, 0u);
        float _1741 = _1739 + _1740;
        float _1742 = spvQuadSwap(_1741, 1u);
        uint _1745 = (_708 + 384u) >> 2u;
        uint _1748 = _1745 + 1u;
        uint _1751 = _1745 + 2u;
        uint _1754 = _1745 + 3u;
        half4 _1777 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1745] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1745] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1748] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1748] >> 16u)).x)));
        float2 _1780 = float2(_1777.xy * _743);
        float2 _1786 = float2(_1777.zw * _750);
        half4 _1811 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1751] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1751] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1754] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1754] >> 16u)).x)));
        float2 _1814 = float2(_1811.xy * _779);
        float2 _1821 = float2(_1811.zw * _787);
        float _1825 = (_1821.x + _1821.y) + ((_1814.x + _1814.y) + ((_1786.x + _1786.y) + (_1780.x + _1780.y)));
        float _1826 = spvQuadSwap(_1825, 0u);
        float _1827 = _1825 + _1826;
        float _1828 = spvQuadSwap(_1827, 1u);
        uint _1831 = (_708 + 416u) >> 2u;
        uint _1834 = _1831 + 1u;
        uint _1837 = _1831 + 2u;
        uint _1840 = _1831 + 3u;
        half4 _1863 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1831] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1831] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1834] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1834] >> 16u)).x)));
        float2 _1866 = float2(_1863.xy * _743);
        float2 _1872 = float2(_1863.zw * _750);
        half4 _1897 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1837] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1837] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1840] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1840] >> 16u)).x)));
        float2 _1900 = float2(_1897.xy * _779);
        float2 _1907 = float2(_1897.zw * _787);
        float _1911 = (_1907.x + _1907.y) + ((_1900.x + _1900.y) + ((_1872.x + _1872.y) + (_1866.x + _1866.y)));
        float _1912 = spvQuadSwap(_1911, 0u);
        float _1913 = _1911 + _1912;
        float _1914 = spvQuadSwap(_1913, 1u);
        uint _1917 = (_708 + 448u) >> 2u;
        uint _1920 = _1917 + 1u;
        uint _1923 = _1917 + 2u;
        uint _1926 = _1917 + 3u;
        half4 _1949 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1917] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1917] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1920] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1920] >> 16u)).x)));
        float2 _1952 = float2(_1949.xy * _743);
        float2 _1958 = float2(_1949.zw * _750);
        half4 _1983 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1923] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1923] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1926] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1926] >> 16u)).x)));
        float2 _1986 = float2(_1983.xy * _779);
        float2 _1993 = float2(_1983.zw * _787);
        float _1997 = (_1993.x + _1993.y) + ((_1986.x + _1986.y) + ((_1958.x + _1958.y) + (_1952.x + _1952.y)));
        float _1998 = spvQuadSwap(_1997, 0u);
        float _1999 = _1997 + _1998;
        float _2000 = spvQuadSwap(_1999, 1u);
        uint _2003 = (_708 + 480u) >> 2u;
        uint _2006 = _2003 + 1u;
        uint _2009 = _2003 + 2u;
        uint _2012 = _2003 + 3u;
        half4 _2035 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2003] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2003] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2006] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2006] >> 16u)).x)));
        float2 _2038 = float2(_2035.xy * _743);
        float2 _2044 = float2(_2035.zw * _750);
        half4 _2069 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2009] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2009] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2012] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2012] >> 16u)).x)));
        float2 _2072 = float2(_2069.xy * _779);
        float2 _2079 = float2(_2069.zw * _787);
        float _2083 = (_2079.x + _2079.y) + ((_2072.x + _2072.y) + ((_2044.x + _2044.y) + (_2038.x + _2038.y)));
        float _2084 = spvQuadSwap(_2083, 0u);
        float _2085 = _2083 + _2084;
        float _2086 = spvQuadSwap(_2085, 1u);
        if (all(_703 == uint2(0u)))
        {
            int4 _2133 = int4(rint((float4(_795 + _796, _881 + _882, _967 + _968, _1053 + _1054) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2161 = int4(rint((float4(_1139 + _1140, _1225 + _1226, _1311 + _1312, _1397 + _1398) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2189 = int4(rint((float4(_1483 + _1484, _1569 + _1570, _1655 + _1656, _1741 + _1742) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2217 = int4(rint((float4(_1827 + _1828, _1913 + _1914, _1999 + _2000, _2085 + _2086) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2245 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_174 / uint2(2u));
            uint4 _2251 = uint4(uint(_2245.x), uint(_2245.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2262 = ((((16u * _2251.x) + (61472u * _2251.y)) + _2251.z) + (132902464u * _2251.w)) >> 2u;
            ScratchBuffer._m0[_2262] = (((uint(clamp(_2133.x, -128, 127)) & 255u) | ((uint(clamp(_2133.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2133.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2133.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2262 + 1u] = (((uint(clamp(_2161.x, -128, 127)) & 255u) | ((uint(clamp(_2161.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2161.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2161.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2262 + 2u] = (((uint(clamp(_2189.x, -128, 127)) & 255u) | ((uint(clamp(_2189.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2189.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2189.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2262 + 3u] = (((uint(clamp(_2217.x, -128, 127)) & 255u) | ((uint(clamp(_2217.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2217.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2217.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

