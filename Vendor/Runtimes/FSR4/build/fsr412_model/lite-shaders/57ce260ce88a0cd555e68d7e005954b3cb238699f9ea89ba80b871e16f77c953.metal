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

kernel void fsr4_model_v07_fp8_no_scale_prepass(device type_RWByteAddressBuffer& ScratchBuffer [[buffer(0)]], device type_ByteAddressBuffer& InitializerBuffer [[buffer(1)]], constant type_MLSR_Optimized_Constants& MLSR_Optimized_Constants [[buffer(2)]], texture2d<half> r_history_color [[texture(0)]], texture2d<float> r_velocity [[texture(1)]], texture2d<float> r_depth [[texture(2)]], texture2d<float> r_input_color [[texture(3)]], texture2d<half> r_recurrent_0 [[texture(4)]], texture2d<float> r_auto_exposure_texture [[texture(5)]], texture2d<half, access::write> rw_reprojected_color [[texture(6)]], sampler g_history_sampler [[sampler(0)]], uint3 gl_WorkGroupID [[threadgroup_position_in_grid]], uint3 gl_LocalInvocationID [[thread_position_in_threadgroup]])
{
    do
    {
        uint _174 = gl_LocalInvocationID.x >> 2u;
        uint2 _184 = uint2(((_174 % 8u) << 1u) | (gl_LocalInvocationID.x & 1u), ((_174 / 8u) << 1u) | ((gl_LocalInvocationID.x & 3u) >> 1u));
        uint2 _192 = _184 + uint2(gl_WorkGroupID.x * 16u, gl_WorkGroupID.y * 16u);
        bool _203;
        if (_192.x < MLSR_Optimized_Constants.width)
        {
            _203 = _192.y >= MLSR_Optimized_Constants.height;
        }
        else
        {
            _203 = true;
        }
        if (_203)
        {
            break;
        }
        float _211 = r_auto_exposure_texture.read(uint2(uint2(0u)), 0u).x / MLSR_Optimized_Constants.preExposure;
        float2 _215 = (MLSR_Optimized_Constants.inv_scale * 0.5) - float2(0.5);
        float2 _218 = float2(_192);
        float2 _219 = _218 * MLSR_Optimized_Constants.inv_scale;
        float2 _223 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + _219) + MLSR_Optimized_Constants.jitter;
        int2 _225 = int2(floor(_223));
        int _226 = _225.x;
        int _227 = _226 + 1;
        int _228 = _225.y;
        int _229 = _228 + 1;
        uint _230 = uint(_226);
        uint _231 = uint(_228);
        int2 _242 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
        uint _254 = uint(_227);
        uint _268 = uint(_229);
        float _296 = _223.x;
        float _301 = MLSR_Optimized_Constants.scale.x * abs(float(_226) - _296);
        float _304 = exp((_301 * _301) * (-2.2634675502777099609375));
        float _308 = MLSR_Optimized_Constants.scale.x * abs(float(_227) - _296);
        float _311 = exp((_308 * _308) * (-2.2634675502777099609375));
        float _313 = _223.y;
        float _318 = MLSR_Optimized_Constants.scale.y * abs(float(_228) - _313);
        float _321 = exp((_318 * _318) * (-2.2634675502777099609375));
        float _325 = MLSR_Optimized_Constants.scale.y * abs(float(_229) - _313);
        float _328 = exp((_325 * _325) * (-2.2634675502777099609375));
        float _329 = _304 * _321;
        float _330 = _311 * _321;
        float _331 = _304 * _328;
        float _332 = _311 * _328;
        float _338 = precise::max(precise::max(precise::max(_329, _330), _331), _332);
        float3 _347 = ((((precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_230, _231)), int2(0), _242))), 0u).xyz * _211) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _329) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_254, _231)), int2(0), _242))), 0u).xyz * _211) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _330)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_230, _268)), int2(0), _242))), 0u).xyz * _211) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _331)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_254, _268)), int2(0), _242))), 0u).xyz * _211) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _332)) / float3(((_329 + _330) + _331) + _332);
        float4 _351 = float4(_347, _338);
        float _352 = _338 * 0.100000001490116119384765625;
        int2 _356 = int2(rint(_219 + _215));
        float4 _358 = r_depth.read(uint2(uint2(_356)), 0u);
        float _359 = _358.x;
        int2 _364 = int2(rint(((_218 + float2(-1.0)) * MLSR_Optimized_Constants.inv_scale) + _215));
        float4 _366 = r_depth.read(uint2(uint2(_364)), 0u);
        float _367 = _366.x;
        bool _368 = _367 < _359;
        float _369 = _368 ? _367 : _359;
        int2 _376 = int2(rint(((_218 + float2(-1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _215));
        float4 _378 = r_depth.read(uint2(uint2(_376)), 0u);
        float _379 = _378.x;
        bool _380 = _379 < _369;
        float _381 = _380 ? _379 : _369;
        int2 _388 = int2(rint(((_218 + float2(-1.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _215));
        float4 _390 = r_depth.read(uint2(uint2(_388)), 0u);
        float _391 = _390.x;
        bool _392 = _391 < _381;
        float _393 = _392 ? _391 : _381;
        int2 _400 = int2(rint(((_218 + float2(0.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _215));
        float4 _402 = r_depth.read(uint2(uint2(_400)), 0u);
        float _403 = _402.x;
        bool _404 = _403 < _393;
        float _405 = _404 ? _403 : _393;
        int2 _412 = int2(rint(((_218 + float2(0.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _215));
        float4 _414 = r_depth.read(uint2(uint2(_412)), 0u);
        float _415 = _414.x;
        bool _416 = _415 < _405;
        float _417 = _416 ? _415 : _405;
        int2 _424 = int2(rint(((_218 + float2(1.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _215));
        float4 _426 = r_depth.read(uint2(uint2(_424)), 0u);
        float _427 = _426.x;
        bool _428 = _427 < _417;
        float _429 = _428 ? _427 : _417;
        int2 _436 = int2(rint(((_218 + float2(1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _215));
        float4 _438 = r_depth.read(uint2(uint2(_436)), 0u);
        float _439 = _438.x;
        bool _440 = _439 < _429;
        int2 _448 = int2(rint(((_218 + float2(1.0)) * MLSR_Optimized_Constants.inv_scale) + _215));
        float2 _461 = r_velocity.read(uint2(uint2(select(select(select(select(select(select(select(select(_356, _364, bool2(_368)), _376, bool2(_380)), _388, bool2(_392)), _400, bool2(_404)), _412, bool2(_416)), _424, bool2(_428)), _436, bool2(_440)), _448, bool2(r_depth.read(uint2(uint2(_448)), 0u).x < (_440 ? _439 : _429))))), 0u).xy * MLSR_Optimized_Constants.mv_scale;
        float2 _480;
        bool _481;
        do
        {
            bool _471;
            if (!any(isnan(_461)))
            {
                _471 = any(isinf(_461));
            }
            else
            {
                _471 = true;
            }
            bool _477;
            if (!_471)
            {
                _477 = any(_461 > float2(1000000.0));
            }
            else
            {
                _477 = true;
            }
            if (_477)
            {
                _480 = float2(0.0);
                _481 = true;
                break;
            }
            _480 = _461;
            _481 = false;
            break;
        } while(false);
        float3 _504;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _504 = _351.xyz;
        }
        else
        {
            _504 = float3(0.0);
        }
        bool _514;
        if (!_481)
        {
            _514 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _514 = false;
        }
        float4 _702;
        float3 _703;
        if (_514)
        {
            float2 _518 = _218 + (float2((abs(_480.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _480.x, (abs(_480.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _480.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _519 = _518 + float2(0.5);
            float _523 = _518.x;
            bool _530;
            if (0.0 <= _523)
            {
                _530 = _523 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _530 = false;
            }
            bool _535;
            if (_530)
            {
                _535 = 0.0 <= _518.y;
            }
            else
            {
                _535 = false;
            }
            bool _542;
            if (_535)
            {
                _542 = _518.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _542 = false;
            }
            float4 _675;
            float3 _676;
            if (_542)
            {
                float2 _545 = floor(_518);
                float2 _546 = _545 + float2(0.5);
                float2 _547 = _519 - _546;
                float2 _548 = _547 * 0.5;
                float2 _552 = _547 * (float2(-0.5) + (_547 * (float2(1.0) - _548)));
                float2 _553 = _547 * _547;
                float2 _554 = _547 * 1.5;
                float2 _561 = _547 * (float2(0.5) + (_547 * (float2(2.0) - _554)));
                float2 _563 = _553 * (float2(-0.5) + _548);
                float2 _564 = (float2(1.0) + (_553 * (float2(-2.5) + _554))) + _561;
                float2 _569 = (_545 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _570 = (_545 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _571 = (_546 + (_561 / _564)) / MLSR_Optimized_Constants.tex_size;
                float _574 = _569.x;
                float _575 = _569.y;
                float _580 = _552.x;
                float _582 = _552.y;
                float _592 = _564.x;
                float _598 = _570.x;
                float _604 = _563.x;
                float _617 = _564.y;
                float _641 = _570.y;
                float _648 = _563.y;
                float3 _669 = (((((((((float3(r_history_color.sample(g_history_sampler, _569, level(0.0)).xyz) * _580) * _582) + ((float3(r_history_color.sample(g_history_sampler, float2(_571.x, _575), level(0.0)).xyz) * _592) * _582)) + ((float3(r_history_color.sample(g_history_sampler, float2(_598, _575), level(0.0)).xyz) * _604) * _582)) + ((float3(r_history_color.sample(g_history_sampler, float2(_574, _571.y), level(0.0)).xyz) * _580) * _617)) + ((float3(r_history_color.sample(g_history_sampler, _571, level(0.0)).xyz) * _592) * _617)) + ((float3(r_history_color.sample(g_history_sampler, float2(_598, _571.y), level(0.0)).xyz) * _604) * _617)) + ((float3(r_history_color.sample(g_history_sampler, float2(_574, _641), level(0.0)).xyz) * _580) * _648)) + ((float3(r_history_color.sample(g_history_sampler, float2(_571.x, _641), level(0.0)).xyz) * _592) * _648)) + ((float3(r_history_color.sample(g_history_sampler, _570, level(0.0)).xyz) * _604) * _648);
                _675 = float4(r_recurrent_0.sample(g_history_sampler, (_519 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _676 = _669;
            }
            else
            {
                _675 = float4(0.0);
                _676 = _504;
            }
            _702 = _675;
            _703 = (_351.xyz * _352) + (precise::max(log(float3(1.0) + (((precise::max((exp(precise::max(_676, float3(0.0)) * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0)) / float3(r_auto_exposure_texture.read(uint2(uint2(1u, 0u)), 0u).x / MLSR_Optimized_Constants.previous_preExposure)) * _211) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * (1.0 - _352));
        }
        else
        {
            _702 = float4(0.0);
            _703 = _504;
        }
        rw_reprojected_color.write(half3(_703).xyzz, uint2(_192));
        float _710 = ((_347.x * 0.2125999927520751953125) + (_347.y * 0.715200006961822509765625)) + (_347.z * 0.072200000286102294921875);
        float _720 = ((_703.x * 0.2125999927520751953125) + (_703.y * 0.715200006961822509765625)) + (_703.z * 0.072200000286102294921875);
        half4 _743 = half4((half(2.0) * half(_710)) - half(1.0), (half(2.0) * half(_720)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_347.z - _710) - (_703.z - _720)), 2.0) + powr(0.635001242160797119140625 * ((_347.x - _710) - (_703.x - _720)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_702.x)) - half(1.0));
        half4 _756 = half4((half(2.0) * half(_702.y)) - half(1.0), (half(2.0) * half(_702.z)) - half(1.0), (half(2.0) * half(_702.w)) - half(1.0), half(0.0));
        uint2 _757 = _184 % uint2(2u);
        uint _762 = (16u * _757.x) + (512u * _757.y);
        uint _763 = _762 >> 2u;
        uint _766 = _763 + 1u;
        uint _769 = _763 + 2u;
        uint _772 = _763 + 3u;
        half4 _795 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_763] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_763] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_766] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_766] >> 16u)).x)));
        half2 _797 = _743.xy;
        float2 _799 = float2(_795.xy * _797);
        half2 _804 = _743.zw;
        float2 _806 = float2(_795.zw * _804);
        half4 _831 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_769] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_769] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_772] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_772] >> 16u)).x)));
        half2 _833 = _756.xy;
        float2 _835 = float2(_831.xy * _833);
        half2 _841 = _756.zw;
        float2 _843 = float2(_831.zw * _841);
        float _847 = (_843.x + _843.y) + ((_835.x + _835.y) + ((_806.x + _806.y) + (_799.x + _799.y)));
        float _848 = spvQuadSwap(_847, 0u);
        float _849 = _847 + _848;
        float _850 = spvQuadSwap(_849, 1u);
        uint _853 = (_762 + 32u) >> 2u;
        uint _856 = _853 + 1u;
        uint _859 = _853 + 2u;
        uint _862 = _853 + 3u;
        half4 _885 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_853] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_853] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_856] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_856] >> 16u)).x)));
        float2 _888 = float2(_885.xy * _797);
        float2 _894 = float2(_885.zw * _804);
        half4 _919 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_859] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_859] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_862] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_862] >> 16u)).x)));
        float2 _922 = float2(_919.xy * _833);
        float2 _929 = float2(_919.zw * _841);
        float _933 = (_929.x + _929.y) + ((_922.x + _922.y) + ((_894.x + _894.y) + (_888.x + _888.y)));
        float _934 = spvQuadSwap(_933, 0u);
        float _935 = _933 + _934;
        float _936 = spvQuadSwap(_935, 1u);
        uint _939 = (_762 + 64u) >> 2u;
        uint _942 = _939 + 1u;
        uint _945 = _939 + 2u;
        uint _948 = _939 + 3u;
        half4 _971 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_939] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_939] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_942] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_942] >> 16u)).x)));
        float2 _974 = float2(_971.xy * _797);
        float2 _980 = float2(_971.zw * _804);
        half4 _1005 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_945] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_945] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_948] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_948] >> 16u)).x)));
        float2 _1008 = float2(_1005.xy * _833);
        float2 _1015 = float2(_1005.zw * _841);
        float _1019 = (_1015.x + _1015.y) + ((_1008.x + _1008.y) + ((_980.x + _980.y) + (_974.x + _974.y)));
        float _1020 = spvQuadSwap(_1019, 0u);
        float _1021 = _1019 + _1020;
        float _1022 = spvQuadSwap(_1021, 1u);
        uint _1025 = (_762 + 96u) >> 2u;
        uint _1028 = _1025 + 1u;
        uint _1031 = _1025 + 2u;
        uint _1034 = _1025 + 3u;
        half4 _1057 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1025] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1025] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1028] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1028] >> 16u)).x)));
        float2 _1060 = float2(_1057.xy * _797);
        float2 _1066 = float2(_1057.zw * _804);
        half4 _1091 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1031] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1031] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1034] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1034] >> 16u)).x)));
        float2 _1094 = float2(_1091.xy * _833);
        float2 _1101 = float2(_1091.zw * _841);
        float _1105 = (_1101.x + _1101.y) + ((_1094.x + _1094.y) + ((_1066.x + _1066.y) + (_1060.x + _1060.y)));
        float _1106 = spvQuadSwap(_1105, 0u);
        float _1107 = _1105 + _1106;
        float _1108 = spvQuadSwap(_1107, 1u);
        uint _1111 = (_762 + 128u) >> 2u;
        uint _1114 = _1111 + 1u;
        uint _1117 = _1111 + 2u;
        uint _1120 = _1111 + 3u;
        half4 _1143 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1111] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1111] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1114] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1114] >> 16u)).x)));
        float2 _1146 = float2(_1143.xy * _797);
        float2 _1152 = float2(_1143.zw * _804);
        half4 _1177 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1117] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1117] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1120] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1120] >> 16u)).x)));
        float2 _1180 = float2(_1177.xy * _833);
        float2 _1187 = float2(_1177.zw * _841);
        float _1191 = (_1187.x + _1187.y) + ((_1180.x + _1180.y) + ((_1152.x + _1152.y) + (_1146.x + _1146.y)));
        float _1192 = spvQuadSwap(_1191, 0u);
        float _1193 = _1191 + _1192;
        float _1194 = spvQuadSwap(_1193, 1u);
        uint _1197 = (_762 + 160u) >> 2u;
        uint _1200 = _1197 + 1u;
        uint _1203 = _1197 + 2u;
        uint _1206 = _1197 + 3u;
        half4 _1229 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1197] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1197] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1200] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1200] >> 16u)).x)));
        float2 _1232 = float2(_1229.xy * _797);
        float2 _1238 = float2(_1229.zw * _804);
        half4 _1263 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1203] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1203] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1206] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1206] >> 16u)).x)));
        float2 _1266 = float2(_1263.xy * _833);
        float2 _1273 = float2(_1263.zw * _841);
        float _1277 = (_1273.x + _1273.y) + ((_1266.x + _1266.y) + ((_1238.x + _1238.y) + (_1232.x + _1232.y)));
        float _1278 = spvQuadSwap(_1277, 0u);
        float _1279 = _1277 + _1278;
        float _1280 = spvQuadSwap(_1279, 1u);
        uint _1283 = (_762 + 192u) >> 2u;
        uint _1286 = _1283 + 1u;
        uint _1289 = _1283 + 2u;
        uint _1292 = _1283 + 3u;
        half4 _1315 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1283] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1283] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1286] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1286] >> 16u)).x)));
        float2 _1318 = float2(_1315.xy * _797);
        float2 _1324 = float2(_1315.zw * _804);
        half4 _1349 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1289] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1289] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1292] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1292] >> 16u)).x)));
        float2 _1352 = float2(_1349.xy * _833);
        float2 _1359 = float2(_1349.zw * _841);
        float _1363 = (_1359.x + _1359.y) + ((_1352.x + _1352.y) + ((_1324.x + _1324.y) + (_1318.x + _1318.y)));
        float _1364 = spvQuadSwap(_1363, 0u);
        float _1365 = _1363 + _1364;
        float _1366 = spvQuadSwap(_1365, 1u);
        uint _1369 = (_762 + 224u) >> 2u;
        uint _1372 = _1369 + 1u;
        uint _1375 = _1369 + 2u;
        uint _1378 = _1369 + 3u;
        half4 _1401 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1369] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1369] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1372] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1372] >> 16u)).x)));
        float2 _1404 = float2(_1401.xy * _797);
        float2 _1410 = float2(_1401.zw * _804);
        half4 _1435 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1375] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1375] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1378] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1378] >> 16u)).x)));
        float2 _1438 = float2(_1435.xy * _833);
        float2 _1445 = float2(_1435.zw * _841);
        float _1449 = (_1445.x + _1445.y) + ((_1438.x + _1438.y) + ((_1410.x + _1410.y) + (_1404.x + _1404.y)));
        float _1450 = spvQuadSwap(_1449, 0u);
        float _1451 = _1449 + _1450;
        float _1452 = spvQuadSwap(_1451, 1u);
        uint _1455 = (_762 + 256u) >> 2u;
        uint _1458 = _1455 + 1u;
        uint _1461 = _1455 + 2u;
        uint _1464 = _1455 + 3u;
        half4 _1487 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1455] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1455] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1458] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1458] >> 16u)).x)));
        float2 _1490 = float2(_1487.xy * _797);
        float2 _1496 = float2(_1487.zw * _804);
        half4 _1521 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1461] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1461] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1464] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1464] >> 16u)).x)));
        float2 _1524 = float2(_1521.xy * _833);
        float2 _1531 = float2(_1521.zw * _841);
        float _1535 = (_1531.x + _1531.y) + ((_1524.x + _1524.y) + ((_1496.x + _1496.y) + (_1490.x + _1490.y)));
        float _1536 = spvQuadSwap(_1535, 0u);
        float _1537 = _1535 + _1536;
        float _1538 = spvQuadSwap(_1537, 1u);
        uint _1541 = (_762 + 288u) >> 2u;
        uint _1544 = _1541 + 1u;
        uint _1547 = _1541 + 2u;
        uint _1550 = _1541 + 3u;
        half4 _1573 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1541] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1541] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1544] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1544] >> 16u)).x)));
        float2 _1576 = float2(_1573.xy * _797);
        float2 _1582 = float2(_1573.zw * _804);
        half4 _1607 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1547] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1547] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1550] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1550] >> 16u)).x)));
        float2 _1610 = float2(_1607.xy * _833);
        float2 _1617 = float2(_1607.zw * _841);
        float _1621 = (_1617.x + _1617.y) + ((_1610.x + _1610.y) + ((_1582.x + _1582.y) + (_1576.x + _1576.y)));
        float _1622 = spvQuadSwap(_1621, 0u);
        float _1623 = _1621 + _1622;
        float _1624 = spvQuadSwap(_1623, 1u);
        uint _1627 = (_762 + 320u) >> 2u;
        uint _1630 = _1627 + 1u;
        uint _1633 = _1627 + 2u;
        uint _1636 = _1627 + 3u;
        half4 _1659 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1627] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1627] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1630] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1630] >> 16u)).x)));
        float2 _1662 = float2(_1659.xy * _797);
        float2 _1668 = float2(_1659.zw * _804);
        half4 _1693 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1633] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1633] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1636] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1636] >> 16u)).x)));
        float2 _1696 = float2(_1693.xy * _833);
        float2 _1703 = float2(_1693.zw * _841);
        float _1707 = (_1703.x + _1703.y) + ((_1696.x + _1696.y) + ((_1668.x + _1668.y) + (_1662.x + _1662.y)));
        float _1708 = spvQuadSwap(_1707, 0u);
        float _1709 = _1707 + _1708;
        float _1710 = spvQuadSwap(_1709, 1u);
        uint _1713 = (_762 + 352u) >> 2u;
        uint _1716 = _1713 + 1u;
        uint _1719 = _1713 + 2u;
        uint _1722 = _1713 + 3u;
        half4 _1745 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1713] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1713] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1716] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1716] >> 16u)).x)));
        float2 _1748 = float2(_1745.xy * _797);
        float2 _1754 = float2(_1745.zw * _804);
        half4 _1779 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1719] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1719] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1722] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1722] >> 16u)).x)));
        float2 _1782 = float2(_1779.xy * _833);
        float2 _1789 = float2(_1779.zw * _841);
        float _1793 = (_1789.x + _1789.y) + ((_1782.x + _1782.y) + ((_1754.x + _1754.y) + (_1748.x + _1748.y)));
        float _1794 = spvQuadSwap(_1793, 0u);
        float _1795 = _1793 + _1794;
        float _1796 = spvQuadSwap(_1795, 1u);
        uint _1799 = (_762 + 384u) >> 2u;
        uint _1802 = _1799 + 1u;
        uint _1805 = _1799 + 2u;
        uint _1808 = _1799 + 3u;
        half4 _1831 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1799] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1799] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1802] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1802] >> 16u)).x)));
        float2 _1834 = float2(_1831.xy * _797);
        float2 _1840 = float2(_1831.zw * _804);
        half4 _1865 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1805] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1805] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1808] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1808] >> 16u)).x)));
        float2 _1868 = float2(_1865.xy * _833);
        float2 _1875 = float2(_1865.zw * _841);
        float _1879 = (_1875.x + _1875.y) + ((_1868.x + _1868.y) + ((_1840.x + _1840.y) + (_1834.x + _1834.y)));
        float _1880 = spvQuadSwap(_1879, 0u);
        float _1881 = _1879 + _1880;
        float _1882 = spvQuadSwap(_1881, 1u);
        uint _1885 = (_762 + 416u) >> 2u;
        uint _1888 = _1885 + 1u;
        uint _1891 = _1885 + 2u;
        uint _1894 = _1885 + 3u;
        half4 _1917 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1885] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1885] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1888] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1888] >> 16u)).x)));
        float2 _1920 = float2(_1917.xy * _797);
        float2 _1926 = float2(_1917.zw * _804);
        half4 _1951 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1891] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1891] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1894] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1894] >> 16u)).x)));
        float2 _1954 = float2(_1951.xy * _833);
        float2 _1961 = float2(_1951.zw * _841);
        float _1965 = (_1961.x + _1961.y) + ((_1954.x + _1954.y) + ((_1926.x + _1926.y) + (_1920.x + _1920.y)));
        float _1966 = spvQuadSwap(_1965, 0u);
        float _1967 = _1965 + _1966;
        float _1968 = spvQuadSwap(_1967, 1u);
        uint _1971 = (_762 + 448u) >> 2u;
        uint _1974 = _1971 + 1u;
        uint _1977 = _1971 + 2u;
        uint _1980 = _1971 + 3u;
        half4 _2003 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1971] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1971] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1974] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1974] >> 16u)).x)));
        float2 _2006 = float2(_2003.xy * _797);
        float2 _2012 = float2(_2003.zw * _804);
        half4 _2037 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1977] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1977] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1980] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1980] >> 16u)).x)));
        float2 _2040 = float2(_2037.xy * _833);
        float2 _2047 = float2(_2037.zw * _841);
        float _2051 = (_2047.x + _2047.y) + ((_2040.x + _2040.y) + ((_2012.x + _2012.y) + (_2006.x + _2006.y)));
        float _2052 = spvQuadSwap(_2051, 0u);
        float _2053 = _2051 + _2052;
        float _2054 = spvQuadSwap(_2053, 1u);
        uint _2057 = (_762 + 480u) >> 2u;
        uint _2060 = _2057 + 1u;
        uint _2063 = _2057 + 2u;
        uint _2066 = _2057 + 3u;
        half4 _2089 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2057] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2057] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2060] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2060] >> 16u)).x)));
        float2 _2092 = float2(_2089.xy * _797);
        float2 _2098 = float2(_2089.zw * _804);
        half4 _2123 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2063] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2063] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2066] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2066] >> 16u)).x)));
        float2 _2126 = float2(_2123.xy * _833);
        float2 _2133 = float2(_2123.zw * _841);
        float _2137 = (_2133.x + _2133.y) + ((_2126.x + _2126.y) + ((_2098.x + _2098.y) + (_2092.x + _2092.y)));
        float _2138 = spvQuadSwap(_2137, 0u);
        float _2139 = _2137 + _2138;
        float _2140 = spvQuadSwap(_2139, 1u);
        if (all(_757 == uint2(0u)))
        {
            int4 _2187 = int4(rint((float4(_849 + _850, _935 + _936, _1021 + _1022, _1107 + _1108) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2215 = int4(rint((float4(_1193 + _1194, _1279 + _1280, _1365 + _1366, _1451 + _1452) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2243 = int4(rint((float4(_1537 + _1538, _1623 + _1624, _1709 + _1710, _1795 + _1796) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2271 = int4(rint((float4(_1881 + _1882, _1967 + _1968, _2053 + _2054, _2139 + _2140) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2299 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_184 / uint2(2u));
            uint4 _2305 = uint4(uint(_2299.x), uint(_2299.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2316 = ((((16u * _2305.x) + (61472u * _2305.y)) + _2305.z) + (132902464u * _2305.w)) >> 2u;
            ScratchBuffer._m0[_2316] = (((uint(clamp(_2187.x, -128, 127)) & 255u) | ((uint(clamp(_2187.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2187.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2187.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2316 + 1u] = (((uint(clamp(_2215.x, -128, 127)) & 255u) | ((uint(clamp(_2215.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2215.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2215.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2316 + 2u] = (((uint(clamp(_2243.x, -128, 127)) & 255u) | ((uint(clamp(_2243.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2243.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2243.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2316 + 3u] = (((uint(clamp(_2271.x, -128, 127)) & 255u) | ((uint(clamp(_2271.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2271.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2271.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

