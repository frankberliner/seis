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
        float3 _258 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_238, _239)), int2(0), _250))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
        uint _272 = uint(_235);
        float3 _282 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_272, _239)), int2(0), _250))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
        uint _296 = uint(_237);
        float3 _306 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_238, _296)), int2(0), _250))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
        float3 _329 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_272, _296)), int2(0), _250))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
        float _344 = _231.x;
        float _349 = MLSR_Optimized_Constants.scale.x * abs(float(_234) - _344);
        float _352 = exp((_349 * _349) * (-2.2634675502777099609375));
        float _356 = MLSR_Optimized_Constants.scale.x * abs(float(_235) - _344);
        float _359 = exp((_356 * _356) * (-2.2634675502777099609375));
        float _361 = _231.y;
        float _366 = MLSR_Optimized_Constants.scale.y * abs(float(_236) - _361);
        float _369 = exp((_366 * _366) * (-2.2634675502777099609375));
        float _373 = MLSR_Optimized_Constants.scale.y * abs(float(_237) - _361);
        float _376 = exp((_373 * _373) * (-2.2634675502777099609375));
        float _377 = _352 * _369;
        float _378 = _359 * _369;
        float _379 = _352 * _376;
        float _380 = _359 * _376;
        float _386 = precise::max(precise::max(precise::max(_377, _378), _379), _380);
        float3 _395 = ((((precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_258 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_258 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _377) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_282 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_282 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _378)) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_306 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_306 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _379)) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_329 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_329 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _380)) / float3(((_377 + _378) + _379) + _380);
        float4 _399 = float4(_395, _386);
        float _400 = _386 * 0.100000001490116119384765625;
        int2 _404 = int2(rint(_227 + _223));
        float4 _406 = r_depth.read(uint2(uint2(_404)), 0u);
        float _407 = _406.x;
        int2 _412 = int2(rint(((_226 + float2(-1.0)) * MLSR_Optimized_Constants.inv_scale) + _223));
        float4 _414 = r_depth.read(uint2(uint2(_412)), 0u);
        float _415 = _414.x;
        bool _416 = _415 > _407;
        float _417 = _416 ? _415 : _407;
        int2 _424 = int2(rint(((_226 + float2(-1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _223));
        float4 _426 = r_depth.read(uint2(uint2(_424)), 0u);
        float _427 = _426.x;
        bool _428 = _427 > _417;
        float _429 = _428 ? _427 : _417;
        int2 _436 = int2(rint(((_226 + float2(-1.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _223));
        float4 _438 = r_depth.read(uint2(uint2(_436)), 0u);
        float _439 = _438.x;
        bool _440 = _439 > _429;
        float _441 = _440 ? _439 : _429;
        int2 _448 = int2(rint(((_226 + float2(0.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _223));
        float4 _450 = r_depth.read(uint2(uint2(_448)), 0u);
        float _451 = _450.x;
        bool _452 = _451 > _441;
        float _453 = _452 ? _451 : _441;
        int2 _460 = int2(rint(((_226 + float2(0.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _223));
        float4 _462 = r_depth.read(uint2(uint2(_460)), 0u);
        float _463 = _462.x;
        bool _464 = _463 > _453;
        float _465 = _464 ? _463 : _453;
        int2 _472 = int2(rint(((_226 + float2(1.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _223));
        float4 _474 = r_depth.read(uint2(uint2(_472)), 0u);
        float _475 = _474.x;
        bool _476 = _475 > _465;
        float _477 = _476 ? _475 : _465;
        int2 _484 = int2(rint(((_226 + float2(1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _223));
        float4 _486 = r_depth.read(uint2(uint2(_484)), 0u);
        float _487 = _486.x;
        bool _488 = _487 > _477;
        int2 _496 = int2(rint(((_226 + float2(1.0)) * MLSR_Optimized_Constants.inv_scale) + _223));
        float2 _512 = (r_velocity.read(uint2(uint2(select(select(select(select(select(select(select(select(_404, _412, bool2(_416)), _424, bool2(_428)), _436, bool2(_440)), _448, bool2(_452)), _460, bool2(_464)), _472, bool2(_476)), _484, bool2(_488)), _496, bool2(r_depth.read(uint2(uint2(_496)), 0u).x > (_488 ? _487 : _477))))), 0u).xy * MLSR_Optimized_Constants.mv_scale) - MLSR_Optimized_Constants.fMotionVectorJitterCancellation;
        float2 _531;
        bool _532;
        do
        {
            bool _522;
            if (!any(isnan(_512)))
            {
                _522 = any(isinf(_512));
            }
            else
            {
                _522 = true;
            }
            bool _528;
            if (!_522)
            {
                _528 = any(_512 > float2(1000000.0));
            }
            else
            {
                _528 = true;
            }
            if (_528)
            {
                _531 = float2(0.0);
                _532 = true;
                break;
            }
            _531 = _512;
            _532 = false;
            break;
        } while(false);
        float3 _555;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _555 = _399.xyz;
        }
        else
        {
            _555 = float3(0.0);
        }
        bool _565;
        if (!_532)
        {
            _565 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _565 = false;
        }
        float4 _765;
        float3 _766;
        if (_565)
        {
            float2 _569 = _226 + (float2((abs(_531.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _531.x, (abs(_531.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _531.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _570 = _569 + float2(0.5);
            float _574 = _569.x;
            bool _581;
            if (0.0 <= _574)
            {
                _581 = _574 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _581 = false;
            }
            bool _586;
            if (_581)
            {
                _586 = 0.0 <= _569.y;
            }
            else
            {
                _586 = false;
            }
            bool _593;
            if (_586)
            {
                _593 = _569.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _593 = false;
            }
            float4 _726;
            float3 _727;
            if (_593)
            {
                float2 _596 = floor(_569);
                float2 _597 = _596 + float2(0.5);
                float2 _598 = _570 - _597;
                float2 _599 = _598 * 0.5;
                float2 _603 = _598 * (float2(-0.5) + (_598 * (float2(1.0) - _599)));
                float2 _604 = _598 * _598;
                float2 _605 = _598 * 1.5;
                float2 _612 = _598 * (float2(0.5) + (_598 * (float2(2.0) - _605)));
                float2 _614 = _604 * (float2(-0.5) + _599);
                float2 _615 = (float2(1.0) + (_604 * (float2(-2.5) + _605))) + _612;
                float2 _620 = (_596 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _621 = (_596 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _622 = (_597 + (_612 / _615)) / MLSR_Optimized_Constants.tex_size;
                float _625 = _620.x;
                float _626 = _620.y;
                float _631 = _603.x;
                float _633 = _603.y;
                float _643 = _615.x;
                float _649 = _621.x;
                float _655 = _614.x;
                float _668 = _615.y;
                float _692 = _621.y;
                float _699 = _614.y;
                float3 _720 = (((((((((float3(r_history_color.sample(g_history_sampler, _620, level(0.0)).xyz) * _631) * _633) + ((float3(r_history_color.sample(g_history_sampler, float2(_622.x, _626), level(0.0)).xyz) * _643) * _633)) + ((float3(r_history_color.sample(g_history_sampler, float2(_649, _626), level(0.0)).xyz) * _655) * _633)) + ((float3(r_history_color.sample(g_history_sampler, float2(_625, _622.y), level(0.0)).xyz) * _631) * _668)) + ((float3(r_history_color.sample(g_history_sampler, _622, level(0.0)).xyz) * _643) * _668)) + ((float3(r_history_color.sample(g_history_sampler, float2(_649, _622.y), level(0.0)).xyz) * _655) * _668)) + ((float3(r_history_color.sample(g_history_sampler, float2(_625, _692), level(0.0)).xyz) * _631) * _699)) + ((float3(r_history_color.sample(g_history_sampler, float2(_622.x, _692), level(0.0)).xyz) * _643) * _699)) + ((float3(r_history_color.sample(g_history_sampler, _621, level(0.0)).xyz) * _655) * _699);
                _726 = float4(r_recurrent_0.sample(g_history_sampler, (_570 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _727 = _720;
            }
            else
            {
                _726 = float4(0.0);
                _727 = _555;
            }
            float3 _736 = powr(precise::max(precise::max((exp(precise::max(_727, float3(0.0)) * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0)) * 0.02999999932944774627685546875, float3(1.0000000133514319600180897396058e-10)), float3(0.1593017578125));
            float3 _746 = powr(fast::clamp(precise::max(powr((float3(0.8359375) + (_736 * 18.8515625)) / (float3(1.0) + (_736 * 18.6875)), float3(78.84375)), float3(0.0)) * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
            _765 = _726;
            _766 = (_399.xyz * _400) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_746 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_746 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * (1.0 - _400));
        }
        else
        {
            _765 = float4(0.0);
            _766 = _555;
        }
        rw_reprojected_color.write(half3(_766).xyzz, uint2(_206));
        float _773 = ((_395.x * 0.2125999927520751953125) + (_395.y * 0.715200006961822509765625)) + (_395.z * 0.072200000286102294921875);
        float _783 = ((_766.x * 0.2125999927520751953125) + (_766.y * 0.715200006961822509765625)) + (_766.z * 0.072200000286102294921875);
        half4 _806 = half4((half(2.0) * half(_773)) - half(1.0), (half(2.0) * half(_783)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_395.z - _773) - (_766.z - _783)), 2.0) + powr(0.635001242160797119140625 * ((_395.x - _773) - (_766.x - _783)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_765.x)) - half(1.0));
        half4 _819 = half4((half(2.0) * half(_765.y)) - half(1.0), (half(2.0) * half(_765.z)) - half(1.0), (half(2.0) * half(_765.w)) - half(1.0), half(0.0));
        uint2 _820 = _198 % uint2(2u);
        uint _825 = (16u * _820.x) + (512u * _820.y);
        uint _826 = _825 >> 2u;
        uint _829 = _826 + 1u;
        uint _832 = _826 + 2u;
        uint _835 = _826 + 3u;
        half4 _858 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_826] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_826] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_829] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_829] >> 16u)).x)));
        half2 _860 = _806.xy;
        float2 _862 = float2(_858.xy * _860);
        half2 _867 = _806.zw;
        float2 _869 = float2(_858.zw * _867);
        half4 _894 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_832] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_832] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_835] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_835] >> 16u)).x)));
        half2 _896 = _819.xy;
        float2 _898 = float2(_894.xy * _896);
        half2 _904 = _819.zw;
        float2 _906 = float2(_894.zw * _904);
        float _910 = (_906.x + _906.y) + ((_898.x + _898.y) + ((_869.x + _869.y) + (_862.x + _862.y)));
        float _911 = spvQuadSwap(_910, 0u);
        float _912 = _910 + _911;
        float _913 = spvQuadSwap(_912, 1u);
        uint _916 = (_825 + 32u) >> 2u;
        uint _919 = _916 + 1u;
        uint _922 = _916 + 2u;
        uint _925 = _916 + 3u;
        half4 _948 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_916] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_916] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_919] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_919] >> 16u)).x)));
        float2 _951 = float2(_948.xy * _860);
        float2 _957 = float2(_948.zw * _867);
        half4 _982 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_922] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_922] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_925] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_925] >> 16u)).x)));
        float2 _985 = float2(_982.xy * _896);
        float2 _992 = float2(_982.zw * _904);
        float _996 = (_992.x + _992.y) + ((_985.x + _985.y) + ((_957.x + _957.y) + (_951.x + _951.y)));
        float _997 = spvQuadSwap(_996, 0u);
        float _998 = _996 + _997;
        float _999 = spvQuadSwap(_998, 1u);
        uint _1002 = (_825 + 64u) >> 2u;
        uint _1005 = _1002 + 1u;
        uint _1008 = _1002 + 2u;
        uint _1011 = _1002 + 3u;
        half4 _1034 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1002] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1002] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1005] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1005] >> 16u)).x)));
        float2 _1037 = float2(_1034.xy * _860);
        float2 _1043 = float2(_1034.zw * _867);
        half4 _1068 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1008] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1008] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1011] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1011] >> 16u)).x)));
        float2 _1071 = float2(_1068.xy * _896);
        float2 _1078 = float2(_1068.zw * _904);
        float _1082 = (_1078.x + _1078.y) + ((_1071.x + _1071.y) + ((_1043.x + _1043.y) + (_1037.x + _1037.y)));
        float _1083 = spvQuadSwap(_1082, 0u);
        float _1084 = _1082 + _1083;
        float _1085 = spvQuadSwap(_1084, 1u);
        uint _1088 = (_825 + 96u) >> 2u;
        uint _1091 = _1088 + 1u;
        uint _1094 = _1088 + 2u;
        uint _1097 = _1088 + 3u;
        half4 _1120 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1088] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1088] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1091] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1091] >> 16u)).x)));
        float2 _1123 = float2(_1120.xy * _860);
        float2 _1129 = float2(_1120.zw * _867);
        half4 _1154 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1094] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1094] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1097] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1097] >> 16u)).x)));
        float2 _1157 = float2(_1154.xy * _896);
        float2 _1164 = float2(_1154.zw * _904);
        float _1168 = (_1164.x + _1164.y) + ((_1157.x + _1157.y) + ((_1129.x + _1129.y) + (_1123.x + _1123.y)));
        float _1169 = spvQuadSwap(_1168, 0u);
        float _1170 = _1168 + _1169;
        float _1171 = spvQuadSwap(_1170, 1u);
        uint _1174 = (_825 + 128u) >> 2u;
        uint _1177 = _1174 + 1u;
        uint _1180 = _1174 + 2u;
        uint _1183 = _1174 + 3u;
        half4 _1206 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1174] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1174] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1177] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1177] >> 16u)).x)));
        float2 _1209 = float2(_1206.xy * _860);
        float2 _1215 = float2(_1206.zw * _867);
        half4 _1240 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1180] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1180] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1183] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1183] >> 16u)).x)));
        float2 _1243 = float2(_1240.xy * _896);
        float2 _1250 = float2(_1240.zw * _904);
        float _1254 = (_1250.x + _1250.y) + ((_1243.x + _1243.y) + ((_1215.x + _1215.y) + (_1209.x + _1209.y)));
        float _1255 = spvQuadSwap(_1254, 0u);
        float _1256 = _1254 + _1255;
        float _1257 = spvQuadSwap(_1256, 1u);
        uint _1260 = (_825 + 160u) >> 2u;
        uint _1263 = _1260 + 1u;
        uint _1266 = _1260 + 2u;
        uint _1269 = _1260 + 3u;
        half4 _1292 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1260] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1260] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1263] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1263] >> 16u)).x)));
        float2 _1295 = float2(_1292.xy * _860);
        float2 _1301 = float2(_1292.zw * _867);
        half4 _1326 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1266] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1266] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1269] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1269] >> 16u)).x)));
        float2 _1329 = float2(_1326.xy * _896);
        float2 _1336 = float2(_1326.zw * _904);
        float _1340 = (_1336.x + _1336.y) + ((_1329.x + _1329.y) + ((_1301.x + _1301.y) + (_1295.x + _1295.y)));
        float _1341 = spvQuadSwap(_1340, 0u);
        float _1342 = _1340 + _1341;
        float _1343 = spvQuadSwap(_1342, 1u);
        uint _1346 = (_825 + 192u) >> 2u;
        uint _1349 = _1346 + 1u;
        uint _1352 = _1346 + 2u;
        uint _1355 = _1346 + 3u;
        half4 _1378 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1346] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1346] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1349] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1349] >> 16u)).x)));
        float2 _1381 = float2(_1378.xy * _860);
        float2 _1387 = float2(_1378.zw * _867);
        half4 _1412 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1352] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1352] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1355] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1355] >> 16u)).x)));
        float2 _1415 = float2(_1412.xy * _896);
        float2 _1422 = float2(_1412.zw * _904);
        float _1426 = (_1422.x + _1422.y) + ((_1415.x + _1415.y) + ((_1387.x + _1387.y) + (_1381.x + _1381.y)));
        float _1427 = spvQuadSwap(_1426, 0u);
        float _1428 = _1426 + _1427;
        float _1429 = spvQuadSwap(_1428, 1u);
        uint _1432 = (_825 + 224u) >> 2u;
        uint _1435 = _1432 + 1u;
        uint _1438 = _1432 + 2u;
        uint _1441 = _1432 + 3u;
        half4 _1464 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1432] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1432] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1435] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1435] >> 16u)).x)));
        float2 _1467 = float2(_1464.xy * _860);
        float2 _1473 = float2(_1464.zw * _867);
        half4 _1498 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1438] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1438] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1441] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1441] >> 16u)).x)));
        float2 _1501 = float2(_1498.xy * _896);
        float2 _1508 = float2(_1498.zw * _904);
        float _1512 = (_1508.x + _1508.y) + ((_1501.x + _1501.y) + ((_1473.x + _1473.y) + (_1467.x + _1467.y)));
        float _1513 = spvQuadSwap(_1512, 0u);
        float _1514 = _1512 + _1513;
        float _1515 = spvQuadSwap(_1514, 1u);
        uint _1518 = (_825 + 256u) >> 2u;
        uint _1521 = _1518 + 1u;
        uint _1524 = _1518 + 2u;
        uint _1527 = _1518 + 3u;
        half4 _1550 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1518] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1518] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1521] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1521] >> 16u)).x)));
        float2 _1553 = float2(_1550.xy * _860);
        float2 _1559 = float2(_1550.zw * _867);
        half4 _1584 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1524] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1524] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1527] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1527] >> 16u)).x)));
        float2 _1587 = float2(_1584.xy * _896);
        float2 _1594 = float2(_1584.zw * _904);
        float _1598 = (_1594.x + _1594.y) + ((_1587.x + _1587.y) + ((_1559.x + _1559.y) + (_1553.x + _1553.y)));
        float _1599 = spvQuadSwap(_1598, 0u);
        float _1600 = _1598 + _1599;
        float _1601 = spvQuadSwap(_1600, 1u);
        uint _1604 = (_825 + 288u) >> 2u;
        uint _1607 = _1604 + 1u;
        uint _1610 = _1604 + 2u;
        uint _1613 = _1604 + 3u;
        half4 _1636 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1604] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1604] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1607] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1607] >> 16u)).x)));
        float2 _1639 = float2(_1636.xy * _860);
        float2 _1645 = float2(_1636.zw * _867);
        half4 _1670 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1610] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1610] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1613] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1613] >> 16u)).x)));
        float2 _1673 = float2(_1670.xy * _896);
        float2 _1680 = float2(_1670.zw * _904);
        float _1684 = (_1680.x + _1680.y) + ((_1673.x + _1673.y) + ((_1645.x + _1645.y) + (_1639.x + _1639.y)));
        float _1685 = spvQuadSwap(_1684, 0u);
        float _1686 = _1684 + _1685;
        float _1687 = spvQuadSwap(_1686, 1u);
        uint _1690 = (_825 + 320u) >> 2u;
        uint _1693 = _1690 + 1u;
        uint _1696 = _1690 + 2u;
        uint _1699 = _1690 + 3u;
        half4 _1722 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1690] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1690] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1693] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1693] >> 16u)).x)));
        float2 _1725 = float2(_1722.xy * _860);
        float2 _1731 = float2(_1722.zw * _867);
        half4 _1756 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1696] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1696] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1699] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1699] >> 16u)).x)));
        float2 _1759 = float2(_1756.xy * _896);
        float2 _1766 = float2(_1756.zw * _904);
        float _1770 = (_1766.x + _1766.y) + ((_1759.x + _1759.y) + ((_1731.x + _1731.y) + (_1725.x + _1725.y)));
        float _1771 = spvQuadSwap(_1770, 0u);
        float _1772 = _1770 + _1771;
        float _1773 = spvQuadSwap(_1772, 1u);
        uint _1776 = (_825 + 352u) >> 2u;
        uint _1779 = _1776 + 1u;
        uint _1782 = _1776 + 2u;
        uint _1785 = _1776 + 3u;
        half4 _1808 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1776] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1776] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1779] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1779] >> 16u)).x)));
        float2 _1811 = float2(_1808.xy * _860);
        float2 _1817 = float2(_1808.zw * _867);
        half4 _1842 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1782] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1782] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1785] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1785] >> 16u)).x)));
        float2 _1845 = float2(_1842.xy * _896);
        float2 _1852 = float2(_1842.zw * _904);
        float _1856 = (_1852.x + _1852.y) + ((_1845.x + _1845.y) + ((_1817.x + _1817.y) + (_1811.x + _1811.y)));
        float _1857 = spvQuadSwap(_1856, 0u);
        float _1858 = _1856 + _1857;
        float _1859 = spvQuadSwap(_1858, 1u);
        uint _1862 = (_825 + 384u) >> 2u;
        uint _1865 = _1862 + 1u;
        uint _1868 = _1862 + 2u;
        uint _1871 = _1862 + 3u;
        half4 _1894 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1862] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1862] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1865] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1865] >> 16u)).x)));
        float2 _1897 = float2(_1894.xy * _860);
        float2 _1903 = float2(_1894.zw * _867);
        half4 _1928 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1868] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1868] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1871] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1871] >> 16u)).x)));
        float2 _1931 = float2(_1928.xy * _896);
        float2 _1938 = float2(_1928.zw * _904);
        float _1942 = (_1938.x + _1938.y) + ((_1931.x + _1931.y) + ((_1903.x + _1903.y) + (_1897.x + _1897.y)));
        float _1943 = spvQuadSwap(_1942, 0u);
        float _1944 = _1942 + _1943;
        float _1945 = spvQuadSwap(_1944, 1u);
        uint _1948 = (_825 + 416u) >> 2u;
        uint _1951 = _1948 + 1u;
        uint _1954 = _1948 + 2u;
        uint _1957 = _1948 + 3u;
        half4 _1980 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1948] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1948] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1951] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1951] >> 16u)).x)));
        float2 _1983 = float2(_1980.xy * _860);
        float2 _1989 = float2(_1980.zw * _867);
        half4 _2014 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1954] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1954] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1957] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1957] >> 16u)).x)));
        float2 _2017 = float2(_2014.xy * _896);
        float2 _2024 = float2(_2014.zw * _904);
        float _2028 = (_2024.x + _2024.y) + ((_2017.x + _2017.y) + ((_1989.x + _1989.y) + (_1983.x + _1983.y)));
        float _2029 = spvQuadSwap(_2028, 0u);
        float _2030 = _2028 + _2029;
        float _2031 = spvQuadSwap(_2030, 1u);
        uint _2034 = (_825 + 448u) >> 2u;
        uint _2037 = _2034 + 1u;
        uint _2040 = _2034 + 2u;
        uint _2043 = _2034 + 3u;
        half4 _2066 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2034] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2034] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2037] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2037] >> 16u)).x)));
        float2 _2069 = float2(_2066.xy * _860);
        float2 _2075 = float2(_2066.zw * _867);
        half4 _2100 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2040] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2040] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2043] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2043] >> 16u)).x)));
        float2 _2103 = float2(_2100.xy * _896);
        float2 _2110 = float2(_2100.zw * _904);
        float _2114 = (_2110.x + _2110.y) + ((_2103.x + _2103.y) + ((_2075.x + _2075.y) + (_2069.x + _2069.y)));
        float _2115 = spvQuadSwap(_2114, 0u);
        float _2116 = _2114 + _2115;
        float _2117 = spvQuadSwap(_2116, 1u);
        uint _2120 = (_825 + 480u) >> 2u;
        uint _2123 = _2120 + 1u;
        uint _2126 = _2120 + 2u;
        uint _2129 = _2120 + 3u;
        half4 _2152 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2120] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2120] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2123] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2123] >> 16u)).x)));
        float2 _2155 = float2(_2152.xy * _860);
        float2 _2161 = float2(_2152.zw * _867);
        half4 _2186 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2126] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2126] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2129] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2129] >> 16u)).x)));
        float2 _2189 = float2(_2186.xy * _896);
        float2 _2196 = float2(_2186.zw * _904);
        float _2200 = (_2196.x + _2196.y) + ((_2189.x + _2189.y) + ((_2161.x + _2161.y) + (_2155.x + _2155.y)));
        float _2201 = spvQuadSwap(_2200, 0u);
        float _2202 = _2200 + _2201;
        float _2203 = spvQuadSwap(_2202, 1u);
        if (all(_820 == uint2(0u)))
        {
            int4 _2250 = int4(rint((float4(_912 + _913, _998 + _999, _1084 + _1085, _1170 + _1171) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2278 = int4(rint((float4(_1256 + _1257, _1342 + _1343, _1428 + _1429, _1514 + _1515) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2306 = int4(rint((float4(_1600 + _1601, _1686 + _1687, _1772 + _1773, _1858 + _1859) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2334 = int4(rint((float4(_1944 + _1945, _2030 + _2031, _2116 + _2117, _2202 + _2203) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2362 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_198 / uint2(2u));
            uint4 _2368 = uint4(uint(_2362.x), uint(_2362.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2379 = ((((16u * _2368.x) + (61472u * _2368.y)) + _2368.z) + (132902464u * _2368.w)) >> 2u;
            ScratchBuffer._m0[_2379] = (((uint(clamp(_2250.x, -128, 127)) & 255u) | ((uint(clamp(_2250.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2250.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2250.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2379 + 1u] = (((uint(clamp(_2278.x, -128, 127)) & 255u) | ((uint(clamp(_2278.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2278.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2278.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2379 + 2u] = (((uint(clamp(_2306.x, -128, 127)) & 255u) | ((uint(clamp(_2306.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2306.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2306.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2379 + 3u] = (((uint(clamp(_2334.x, -128, 127)) & 255u) | ((uint(clamp(_2334.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2334.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2334.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

