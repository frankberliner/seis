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
        float3 _257 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_237, _238)), int2(0), _249))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
        uint _271 = uint(_234);
        float3 _281 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_271, _238)), int2(0), _249))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
        uint _295 = uint(_236);
        float3 _305 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_237, _295)), int2(0), _249))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
        float3 _328 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_271, _295)), int2(0), _249))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
        float _343 = _230.x;
        float _348 = MLSR_Optimized_Constants.scale.x * abs(float(_233) - _343);
        float _351 = exp((_348 * _348) * (-2.2634675502777099609375));
        float _355 = MLSR_Optimized_Constants.scale.x * abs(float(_234) - _343);
        float _358 = exp((_355 * _355) * (-2.2634675502777099609375));
        float _360 = _230.y;
        float _365 = MLSR_Optimized_Constants.scale.y * abs(float(_235) - _360);
        float _368 = exp((_365 * _365) * (-2.2634675502777099609375));
        float _372 = MLSR_Optimized_Constants.scale.y * abs(float(_236) - _360);
        float _375 = exp((_372 * _372) * (-2.2634675502777099609375));
        float _376 = _351 * _368;
        float _377 = _358 * _368;
        float _378 = _351 * _375;
        float _379 = _358 * _375;
        float _385 = precise::max(precise::max(precise::max(_376, _377), _378), _379);
        float3 _394 = ((((precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_257 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_257 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _376) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_281 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_281 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _377)) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_305 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_305 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _378)) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_328 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_328 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _379)) / float3(((_376 + _377) + _378) + _379);
        float4 _398 = float4(_394, _385);
        float _399 = _385 * 0.100000001490116119384765625;
        int2 _403 = int2(rint(_226 + _222));
        float4 _405 = r_depth.read(uint2(uint2(_403)), 0u);
        float _406 = _405.x;
        int2 _411 = int2(rint(((_225 + float2(-1.0)) * MLSR_Optimized_Constants.inv_scale) + _222));
        float4 _413 = r_depth.read(uint2(uint2(_411)), 0u);
        float _414 = _413.x;
        bool _415 = _414 < _406;
        float _416 = _415 ? _414 : _406;
        int2 _423 = int2(rint(((_225 + float2(-1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _222));
        float4 _425 = r_depth.read(uint2(uint2(_423)), 0u);
        float _426 = _425.x;
        bool _427 = _426 < _416;
        float _428 = _427 ? _426 : _416;
        int2 _435 = int2(rint(((_225 + float2(-1.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _222));
        float4 _437 = r_depth.read(uint2(uint2(_435)), 0u);
        float _438 = _437.x;
        bool _439 = _438 < _428;
        float _440 = _439 ? _438 : _428;
        int2 _447 = int2(rint(((_225 + float2(0.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _222));
        float4 _449 = r_depth.read(uint2(uint2(_447)), 0u);
        float _450 = _449.x;
        bool _451 = _450 < _440;
        float _452 = _451 ? _450 : _440;
        int2 _459 = int2(rint(((_225 + float2(0.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _222));
        float4 _461 = r_depth.read(uint2(uint2(_459)), 0u);
        float _462 = _461.x;
        bool _463 = _462 < _452;
        float _464 = _463 ? _462 : _452;
        int2 _471 = int2(rint(((_225 + float2(1.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _222));
        float4 _473 = r_depth.read(uint2(uint2(_471)), 0u);
        float _474 = _473.x;
        bool _475 = _474 < _464;
        float _476 = _475 ? _474 : _464;
        int2 _483 = int2(rint(((_225 + float2(1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _222));
        float4 _485 = r_depth.read(uint2(uint2(_483)), 0u);
        float _486 = _485.x;
        bool _487 = _486 < _476;
        int2 _495 = int2(rint(((_225 + float2(1.0)) * MLSR_Optimized_Constants.inv_scale) + _222));
        float2 _508 = r_velocity.read(uint2(uint2(select(select(select(select(select(select(select(select(_403, _411, bool2(_415)), _423, bool2(_427)), _435, bool2(_439)), _447, bool2(_451)), _459, bool2(_463)), _471, bool2(_475)), _483, bool2(_487)), _495, bool2(r_depth.read(uint2(uint2(_495)), 0u).x < (_487 ? _486 : _476))))), 0u).xy * MLSR_Optimized_Constants.mv_scale;
        float2 _527;
        bool _528;
        do
        {
            bool _518;
            if (!any(isnan(_508)))
            {
                _518 = any(isinf(_508));
            }
            else
            {
                _518 = true;
            }
            bool _524;
            if (!_518)
            {
                _524 = any(_508 > float2(1000000.0));
            }
            else
            {
                _524 = true;
            }
            if (_524)
            {
                _527 = float2(0.0);
                _528 = true;
                break;
            }
            _527 = _508;
            _528 = false;
            break;
        } while(false);
        float3 _551;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _551 = _398.xyz;
        }
        else
        {
            _551 = float3(0.0);
        }
        bool _561;
        if (!_528)
        {
            _561 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _561 = false;
        }
        float4 _761;
        float3 _762;
        if (_561)
        {
            float2 _565 = _225 + (float2((abs(_527.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _527.x, (abs(_527.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _527.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _566 = _565 + float2(0.5);
            float _570 = _565.x;
            bool _577;
            if (0.0 <= _570)
            {
                _577 = _570 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _577 = false;
            }
            bool _582;
            if (_577)
            {
                _582 = 0.0 <= _565.y;
            }
            else
            {
                _582 = false;
            }
            bool _589;
            if (_582)
            {
                _589 = _565.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _589 = false;
            }
            float4 _722;
            float3 _723;
            if (_589)
            {
                float2 _592 = floor(_565);
                float2 _593 = _592 + float2(0.5);
                float2 _594 = _566 - _593;
                float2 _595 = _594 * 0.5;
                float2 _599 = _594 * (float2(-0.5) + (_594 * (float2(1.0) - _595)));
                float2 _600 = _594 * _594;
                float2 _601 = _594 * 1.5;
                float2 _608 = _594 * (float2(0.5) + (_594 * (float2(2.0) - _601)));
                float2 _610 = _600 * (float2(-0.5) + _595);
                float2 _611 = (float2(1.0) + (_600 * (float2(-2.5) + _601))) + _608;
                float2 _616 = (_592 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _617 = (_592 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _618 = (_593 + (_608 / _611)) / MLSR_Optimized_Constants.tex_size;
                float _621 = _616.x;
                float _622 = _616.y;
                float _627 = _599.x;
                float _629 = _599.y;
                float _639 = _611.x;
                float _645 = _617.x;
                float _651 = _610.x;
                float _664 = _611.y;
                float _688 = _617.y;
                float _695 = _610.y;
                float3 _716 = (((((((((float3(r_history_color.sample(g_history_sampler, _616, level(0.0)).xyz) * _627) * _629) + ((float3(r_history_color.sample(g_history_sampler, float2(_618.x, _622), level(0.0)).xyz) * _639) * _629)) + ((float3(r_history_color.sample(g_history_sampler, float2(_645, _622), level(0.0)).xyz) * _651) * _629)) + ((float3(r_history_color.sample(g_history_sampler, float2(_621, _618.y), level(0.0)).xyz) * _627) * _664)) + ((float3(r_history_color.sample(g_history_sampler, _618, level(0.0)).xyz) * _639) * _664)) + ((float3(r_history_color.sample(g_history_sampler, float2(_645, _618.y), level(0.0)).xyz) * _651) * _664)) + ((float3(r_history_color.sample(g_history_sampler, float2(_621, _688), level(0.0)).xyz) * _627) * _695)) + ((float3(r_history_color.sample(g_history_sampler, float2(_618.x, _688), level(0.0)).xyz) * _639) * _695)) + ((float3(r_history_color.sample(g_history_sampler, _617, level(0.0)).xyz) * _651) * _695);
                _722 = float4(r_recurrent_0.sample(g_history_sampler, (_566 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _723 = _716;
            }
            else
            {
                _722 = float4(0.0);
                _723 = _551;
            }
            float3 _732 = powr(precise::max(precise::max((exp(precise::max(_723, float3(0.0)) * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0)) * 0.02999999932944774627685546875, float3(1.0000000133514319600180897396058e-10)), float3(0.1593017578125));
            float3 _742 = powr(fast::clamp(precise::max(powr((float3(0.8359375) + (_732 * 18.8515625)) / (float3(1.0) + (_732 * 18.6875)), float3(78.84375)), float3(0.0)) * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
            _761 = _722;
            _762 = (_398.xyz * _399) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_742 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_742 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * (1.0 - _399));
        }
        else
        {
            _761 = float4(0.0);
            _762 = _551;
        }
        rw_reprojected_color.write(half3(_762).xyzz, uint2(_205));
        float _769 = ((_394.x * 0.2125999927520751953125) + (_394.y * 0.715200006961822509765625)) + (_394.z * 0.072200000286102294921875);
        float _779 = ((_762.x * 0.2125999927520751953125) + (_762.y * 0.715200006961822509765625)) + (_762.z * 0.072200000286102294921875);
        half4 _802 = half4((half(2.0) * half(_769)) - half(1.0), (half(2.0) * half(_779)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_394.z - _769) - (_762.z - _779)), 2.0) + powr(0.635001242160797119140625 * ((_394.x - _769) - (_762.x - _779)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_761.x)) - half(1.0));
        half4 _815 = half4((half(2.0) * half(_761.y)) - half(1.0), (half(2.0) * half(_761.z)) - half(1.0), (half(2.0) * half(_761.w)) - half(1.0), half(0.0));
        uint2 _816 = _197 % uint2(2u);
        uint _821 = (16u * _816.x) + (512u * _816.y);
        uint _822 = _821 >> 2u;
        uint _825 = _822 + 1u;
        uint _828 = _822 + 2u;
        uint _831 = _822 + 3u;
        half4 _854 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_822] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_822] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_825] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_825] >> 16u)).x)));
        half2 _856 = _802.xy;
        float2 _858 = float2(_854.xy * _856);
        half2 _863 = _802.zw;
        float2 _865 = float2(_854.zw * _863);
        half4 _890 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_828] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_828] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_831] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_831] >> 16u)).x)));
        half2 _892 = _815.xy;
        float2 _894 = float2(_890.xy * _892);
        half2 _900 = _815.zw;
        float2 _902 = float2(_890.zw * _900);
        float _906 = (_902.x + _902.y) + ((_894.x + _894.y) + ((_865.x + _865.y) + (_858.x + _858.y)));
        float _907 = spvQuadSwap(_906, 0u);
        float _908 = _906 + _907;
        float _909 = spvQuadSwap(_908, 1u);
        uint _912 = (_821 + 32u) >> 2u;
        uint _915 = _912 + 1u;
        uint _918 = _912 + 2u;
        uint _921 = _912 + 3u;
        half4 _944 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_912] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_912] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_915] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_915] >> 16u)).x)));
        float2 _947 = float2(_944.xy * _856);
        float2 _953 = float2(_944.zw * _863);
        half4 _978 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_918] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_918] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_921] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_921] >> 16u)).x)));
        float2 _981 = float2(_978.xy * _892);
        float2 _988 = float2(_978.zw * _900);
        float _992 = (_988.x + _988.y) + ((_981.x + _981.y) + ((_953.x + _953.y) + (_947.x + _947.y)));
        float _993 = spvQuadSwap(_992, 0u);
        float _994 = _992 + _993;
        float _995 = spvQuadSwap(_994, 1u);
        uint _998 = (_821 + 64u) >> 2u;
        uint _1001 = _998 + 1u;
        uint _1004 = _998 + 2u;
        uint _1007 = _998 + 3u;
        half4 _1030 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_998] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_998] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1001] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1001] >> 16u)).x)));
        float2 _1033 = float2(_1030.xy * _856);
        float2 _1039 = float2(_1030.zw * _863);
        half4 _1064 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1004] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1004] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1007] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1007] >> 16u)).x)));
        float2 _1067 = float2(_1064.xy * _892);
        float2 _1074 = float2(_1064.zw * _900);
        float _1078 = (_1074.x + _1074.y) + ((_1067.x + _1067.y) + ((_1039.x + _1039.y) + (_1033.x + _1033.y)));
        float _1079 = spvQuadSwap(_1078, 0u);
        float _1080 = _1078 + _1079;
        float _1081 = spvQuadSwap(_1080, 1u);
        uint _1084 = (_821 + 96u) >> 2u;
        uint _1087 = _1084 + 1u;
        uint _1090 = _1084 + 2u;
        uint _1093 = _1084 + 3u;
        half4 _1116 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1084] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1084] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1087] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1087] >> 16u)).x)));
        float2 _1119 = float2(_1116.xy * _856);
        float2 _1125 = float2(_1116.zw * _863);
        half4 _1150 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1090] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1090] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1093] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1093] >> 16u)).x)));
        float2 _1153 = float2(_1150.xy * _892);
        float2 _1160 = float2(_1150.zw * _900);
        float _1164 = (_1160.x + _1160.y) + ((_1153.x + _1153.y) + ((_1125.x + _1125.y) + (_1119.x + _1119.y)));
        float _1165 = spvQuadSwap(_1164, 0u);
        float _1166 = _1164 + _1165;
        float _1167 = spvQuadSwap(_1166, 1u);
        uint _1170 = (_821 + 128u) >> 2u;
        uint _1173 = _1170 + 1u;
        uint _1176 = _1170 + 2u;
        uint _1179 = _1170 + 3u;
        half4 _1202 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1170] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1170] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1173] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1173] >> 16u)).x)));
        float2 _1205 = float2(_1202.xy * _856);
        float2 _1211 = float2(_1202.zw * _863);
        half4 _1236 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1176] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1176] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1179] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1179] >> 16u)).x)));
        float2 _1239 = float2(_1236.xy * _892);
        float2 _1246 = float2(_1236.zw * _900);
        float _1250 = (_1246.x + _1246.y) + ((_1239.x + _1239.y) + ((_1211.x + _1211.y) + (_1205.x + _1205.y)));
        float _1251 = spvQuadSwap(_1250, 0u);
        float _1252 = _1250 + _1251;
        float _1253 = spvQuadSwap(_1252, 1u);
        uint _1256 = (_821 + 160u) >> 2u;
        uint _1259 = _1256 + 1u;
        uint _1262 = _1256 + 2u;
        uint _1265 = _1256 + 3u;
        half4 _1288 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1256] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1256] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1259] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1259] >> 16u)).x)));
        float2 _1291 = float2(_1288.xy * _856);
        float2 _1297 = float2(_1288.zw * _863);
        half4 _1322 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1262] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1262] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1265] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1265] >> 16u)).x)));
        float2 _1325 = float2(_1322.xy * _892);
        float2 _1332 = float2(_1322.zw * _900);
        float _1336 = (_1332.x + _1332.y) + ((_1325.x + _1325.y) + ((_1297.x + _1297.y) + (_1291.x + _1291.y)));
        float _1337 = spvQuadSwap(_1336, 0u);
        float _1338 = _1336 + _1337;
        float _1339 = spvQuadSwap(_1338, 1u);
        uint _1342 = (_821 + 192u) >> 2u;
        uint _1345 = _1342 + 1u;
        uint _1348 = _1342 + 2u;
        uint _1351 = _1342 + 3u;
        half4 _1374 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1342] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1342] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1345] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1345] >> 16u)).x)));
        float2 _1377 = float2(_1374.xy * _856);
        float2 _1383 = float2(_1374.zw * _863);
        half4 _1408 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1348] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1348] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1351] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1351] >> 16u)).x)));
        float2 _1411 = float2(_1408.xy * _892);
        float2 _1418 = float2(_1408.zw * _900);
        float _1422 = (_1418.x + _1418.y) + ((_1411.x + _1411.y) + ((_1383.x + _1383.y) + (_1377.x + _1377.y)));
        float _1423 = spvQuadSwap(_1422, 0u);
        float _1424 = _1422 + _1423;
        float _1425 = spvQuadSwap(_1424, 1u);
        uint _1428 = (_821 + 224u) >> 2u;
        uint _1431 = _1428 + 1u;
        uint _1434 = _1428 + 2u;
        uint _1437 = _1428 + 3u;
        half4 _1460 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1428] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1428] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1431] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1431] >> 16u)).x)));
        float2 _1463 = float2(_1460.xy * _856);
        float2 _1469 = float2(_1460.zw * _863);
        half4 _1494 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1434] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1434] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1437] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1437] >> 16u)).x)));
        float2 _1497 = float2(_1494.xy * _892);
        float2 _1504 = float2(_1494.zw * _900);
        float _1508 = (_1504.x + _1504.y) + ((_1497.x + _1497.y) + ((_1469.x + _1469.y) + (_1463.x + _1463.y)));
        float _1509 = spvQuadSwap(_1508, 0u);
        float _1510 = _1508 + _1509;
        float _1511 = spvQuadSwap(_1510, 1u);
        uint _1514 = (_821 + 256u) >> 2u;
        uint _1517 = _1514 + 1u;
        uint _1520 = _1514 + 2u;
        uint _1523 = _1514 + 3u;
        half4 _1546 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1514] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1514] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1517] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1517] >> 16u)).x)));
        float2 _1549 = float2(_1546.xy * _856);
        float2 _1555 = float2(_1546.zw * _863);
        half4 _1580 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1520] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1520] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1523] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1523] >> 16u)).x)));
        float2 _1583 = float2(_1580.xy * _892);
        float2 _1590 = float2(_1580.zw * _900);
        float _1594 = (_1590.x + _1590.y) + ((_1583.x + _1583.y) + ((_1555.x + _1555.y) + (_1549.x + _1549.y)));
        float _1595 = spvQuadSwap(_1594, 0u);
        float _1596 = _1594 + _1595;
        float _1597 = spvQuadSwap(_1596, 1u);
        uint _1600 = (_821 + 288u) >> 2u;
        uint _1603 = _1600 + 1u;
        uint _1606 = _1600 + 2u;
        uint _1609 = _1600 + 3u;
        half4 _1632 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1600] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1600] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1603] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1603] >> 16u)).x)));
        float2 _1635 = float2(_1632.xy * _856);
        float2 _1641 = float2(_1632.zw * _863);
        half4 _1666 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1606] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1606] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1609] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1609] >> 16u)).x)));
        float2 _1669 = float2(_1666.xy * _892);
        float2 _1676 = float2(_1666.zw * _900);
        float _1680 = (_1676.x + _1676.y) + ((_1669.x + _1669.y) + ((_1641.x + _1641.y) + (_1635.x + _1635.y)));
        float _1681 = spvQuadSwap(_1680, 0u);
        float _1682 = _1680 + _1681;
        float _1683 = spvQuadSwap(_1682, 1u);
        uint _1686 = (_821 + 320u) >> 2u;
        uint _1689 = _1686 + 1u;
        uint _1692 = _1686 + 2u;
        uint _1695 = _1686 + 3u;
        half4 _1718 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1686] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1686] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1689] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1689] >> 16u)).x)));
        float2 _1721 = float2(_1718.xy * _856);
        float2 _1727 = float2(_1718.zw * _863);
        half4 _1752 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1692] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1692] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1695] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1695] >> 16u)).x)));
        float2 _1755 = float2(_1752.xy * _892);
        float2 _1762 = float2(_1752.zw * _900);
        float _1766 = (_1762.x + _1762.y) + ((_1755.x + _1755.y) + ((_1727.x + _1727.y) + (_1721.x + _1721.y)));
        float _1767 = spvQuadSwap(_1766, 0u);
        float _1768 = _1766 + _1767;
        float _1769 = spvQuadSwap(_1768, 1u);
        uint _1772 = (_821 + 352u) >> 2u;
        uint _1775 = _1772 + 1u;
        uint _1778 = _1772 + 2u;
        uint _1781 = _1772 + 3u;
        half4 _1804 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1772] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1772] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1775] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1775] >> 16u)).x)));
        float2 _1807 = float2(_1804.xy * _856);
        float2 _1813 = float2(_1804.zw * _863);
        half4 _1838 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1778] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1778] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1781] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1781] >> 16u)).x)));
        float2 _1841 = float2(_1838.xy * _892);
        float2 _1848 = float2(_1838.zw * _900);
        float _1852 = (_1848.x + _1848.y) + ((_1841.x + _1841.y) + ((_1813.x + _1813.y) + (_1807.x + _1807.y)));
        float _1853 = spvQuadSwap(_1852, 0u);
        float _1854 = _1852 + _1853;
        float _1855 = spvQuadSwap(_1854, 1u);
        uint _1858 = (_821 + 384u) >> 2u;
        uint _1861 = _1858 + 1u;
        uint _1864 = _1858 + 2u;
        uint _1867 = _1858 + 3u;
        half4 _1890 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1858] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1858] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1861] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1861] >> 16u)).x)));
        float2 _1893 = float2(_1890.xy * _856);
        float2 _1899 = float2(_1890.zw * _863);
        half4 _1924 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1864] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1864] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1867] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1867] >> 16u)).x)));
        float2 _1927 = float2(_1924.xy * _892);
        float2 _1934 = float2(_1924.zw * _900);
        float _1938 = (_1934.x + _1934.y) + ((_1927.x + _1927.y) + ((_1899.x + _1899.y) + (_1893.x + _1893.y)));
        float _1939 = spvQuadSwap(_1938, 0u);
        float _1940 = _1938 + _1939;
        float _1941 = spvQuadSwap(_1940, 1u);
        uint _1944 = (_821 + 416u) >> 2u;
        uint _1947 = _1944 + 1u;
        uint _1950 = _1944 + 2u;
        uint _1953 = _1944 + 3u;
        half4 _1976 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1944] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1944] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1947] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1947] >> 16u)).x)));
        float2 _1979 = float2(_1976.xy * _856);
        float2 _1985 = float2(_1976.zw * _863);
        half4 _2010 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1950] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1950] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1953] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1953] >> 16u)).x)));
        float2 _2013 = float2(_2010.xy * _892);
        float2 _2020 = float2(_2010.zw * _900);
        float _2024 = (_2020.x + _2020.y) + ((_2013.x + _2013.y) + ((_1985.x + _1985.y) + (_1979.x + _1979.y)));
        float _2025 = spvQuadSwap(_2024, 0u);
        float _2026 = _2024 + _2025;
        float _2027 = spvQuadSwap(_2026, 1u);
        uint _2030 = (_821 + 448u) >> 2u;
        uint _2033 = _2030 + 1u;
        uint _2036 = _2030 + 2u;
        uint _2039 = _2030 + 3u;
        half4 _2062 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2030] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2030] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2033] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2033] >> 16u)).x)));
        float2 _2065 = float2(_2062.xy * _856);
        float2 _2071 = float2(_2062.zw * _863);
        half4 _2096 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2036] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2036] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2039] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2039] >> 16u)).x)));
        float2 _2099 = float2(_2096.xy * _892);
        float2 _2106 = float2(_2096.zw * _900);
        float _2110 = (_2106.x + _2106.y) + ((_2099.x + _2099.y) + ((_2071.x + _2071.y) + (_2065.x + _2065.y)));
        float _2111 = spvQuadSwap(_2110, 0u);
        float _2112 = _2110 + _2111;
        float _2113 = spvQuadSwap(_2112, 1u);
        uint _2116 = (_821 + 480u) >> 2u;
        uint _2119 = _2116 + 1u;
        uint _2122 = _2116 + 2u;
        uint _2125 = _2116 + 3u;
        half4 _2148 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2116] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2116] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2119] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2119] >> 16u)).x)));
        float2 _2151 = float2(_2148.xy * _856);
        float2 _2157 = float2(_2148.zw * _863);
        half4 _2182 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2122] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2122] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2125] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2125] >> 16u)).x)));
        float2 _2185 = float2(_2182.xy * _892);
        float2 _2192 = float2(_2182.zw * _900);
        float _2196 = (_2192.x + _2192.y) + ((_2185.x + _2185.y) + ((_2157.x + _2157.y) + (_2151.x + _2151.y)));
        float _2197 = spvQuadSwap(_2196, 0u);
        float _2198 = _2196 + _2197;
        float _2199 = spvQuadSwap(_2198, 1u);
        if (all(_816 == uint2(0u)))
        {
            int4 _2246 = int4(rint((float4(_908 + _909, _994 + _995, _1080 + _1081, _1166 + _1167) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2274 = int4(rint((float4(_1252 + _1253, _1338 + _1339, _1424 + _1425, _1510 + _1511) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2302 = int4(rint((float4(_1596 + _1597, _1682 + _1683, _1768 + _1769, _1854 + _1855) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2330 = int4(rint((float4(_1940 + _1941, _2026 + _2027, _2112 + _2113, _2198 + _2199) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2358 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_197 / uint2(2u));
            uint4 _2364 = uint4(uint(_2358.x), uint(_2358.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2375 = ((((16u * _2364.x) + (61472u * _2364.y)) + _2364.z) + (132902464u * _2364.w)) >> 2u;
            ScratchBuffer._m0[_2375] = (((uint(clamp(_2246.x, -128, 127)) & 255u) | ((uint(clamp(_2246.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2246.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2246.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2375 + 1u] = (((uint(clamp(_2274.x, -128, 127)) & 255u) | ((uint(clamp(_2274.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2274.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2274.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2375 + 2u] = (((uint(clamp(_2302.x, -128, 127)) & 255u) | ((uint(clamp(_2302.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2302.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2302.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2375 + 3u] = (((uint(clamp(_2330.x, -128, 127)) & 255u) | ((uint(clamp(_2330.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2330.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2330.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

