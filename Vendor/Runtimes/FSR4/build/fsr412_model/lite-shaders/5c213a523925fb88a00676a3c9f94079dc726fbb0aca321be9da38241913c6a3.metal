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
        float3 _246 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_226, _227)), int2(0), _238))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
        uint _260 = uint(_223);
        float3 _270 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_260, _227)), int2(0), _238))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
        uint _284 = uint(_225);
        float3 _294 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_226, _284)), int2(0), _238))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
        float3 _317 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_260, _284)), int2(0), _238))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
        float _332 = _219.x;
        float _337 = MLSR_Optimized_Constants.scale.x * abs(float(_222) - _332);
        float _340 = exp((_337 * _337) * (-2.2634675502777099609375));
        float _344 = MLSR_Optimized_Constants.scale.x * abs(float(_223) - _332);
        float _347 = exp((_344 * _344) * (-2.2634675502777099609375));
        float _349 = _219.y;
        float _354 = MLSR_Optimized_Constants.scale.y * abs(float(_224) - _349);
        float _357 = exp((_354 * _354) * (-2.2634675502777099609375));
        float _361 = MLSR_Optimized_Constants.scale.y * abs(float(_225) - _349);
        float _364 = exp((_361 * _361) * (-2.2634675502777099609375));
        float _365 = _340 * _357;
        float _366 = _347 * _357;
        float _367 = _340 * _364;
        float _368 = _347 * _364;
        float _374 = precise::max(precise::max(precise::max(_365, _366), _367), _368);
        float3 _383 = ((((precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_246 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_246 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _365) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_270 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_270 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _366)) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_294 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_294 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _367)) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_317 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_317 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _368)) / float3(((_365 + _366) + _367) + _368);
        float4 _387 = float4(_383, _374);
        float _388 = _374 * 0.100000001490116119384765625;
        float2 _394 = r_velocity.read(uint2(_196), 0u).xy * MLSR_Optimized_Constants.mv_scale;
        float2 _413;
        bool _414;
        do
        {
            bool _404;
            if (!any(isnan(_394)))
            {
                _404 = any(isinf(_394));
            }
            else
            {
                _404 = true;
            }
            bool _410;
            if (!_404)
            {
                _410 = any(_394 > float2(1000000.0));
            }
            else
            {
                _410 = true;
            }
            if (_410)
            {
                _413 = float2(0.0);
                _414 = true;
                break;
            }
            _413 = _394;
            _414 = false;
            break;
        } while(false);
        float3 _437;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _437 = _387.xyz;
        }
        else
        {
            _437 = float3(0.0);
        }
        bool _447;
        if (!_414)
        {
            _447 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _447 = false;
        }
        float4 _647;
        float3 _648;
        if (_447)
        {
            float2 _451 = _214 + (float2((abs(_413.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _413.x, (abs(_413.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _413.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _452 = _451 + float2(0.5);
            float _456 = _451.x;
            bool _463;
            if (0.0 <= _456)
            {
                _463 = _456 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _463 = false;
            }
            bool _468;
            if (_463)
            {
                _468 = 0.0 <= _451.y;
            }
            else
            {
                _468 = false;
            }
            bool _475;
            if (_468)
            {
                _475 = _451.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _475 = false;
            }
            float4 _608;
            float3 _609;
            if (_475)
            {
                float2 _478 = floor(_451);
                float2 _479 = _478 + float2(0.5);
                float2 _480 = _452 - _479;
                float2 _481 = _480 * 0.5;
                float2 _485 = _480 * (float2(-0.5) + (_480 * (float2(1.0) - _481)));
                float2 _486 = _480 * _480;
                float2 _487 = _480 * 1.5;
                float2 _494 = _480 * (float2(0.5) + (_480 * (float2(2.0) - _487)));
                float2 _496 = _486 * (float2(-0.5) + _481);
                float2 _497 = (float2(1.0) + (_486 * (float2(-2.5) + _487))) + _494;
                float2 _502 = (_478 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _503 = (_478 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _504 = (_479 + (_494 / _497)) / MLSR_Optimized_Constants.tex_size;
                float _507 = _502.x;
                float _508 = _502.y;
                float _513 = _485.x;
                float _515 = _485.y;
                float _525 = _497.x;
                float _531 = _503.x;
                float _537 = _496.x;
                float _550 = _497.y;
                float _574 = _503.y;
                float _581 = _496.y;
                float3 _602 = (((((((((float3(r_history_color.sample(g_history_sampler, _502, level(0.0)).xyz) * _513) * _515) + ((float3(r_history_color.sample(g_history_sampler, float2(_504.x, _508), level(0.0)).xyz) * _525) * _515)) + ((float3(r_history_color.sample(g_history_sampler, float2(_531, _508), level(0.0)).xyz) * _537) * _515)) + ((float3(r_history_color.sample(g_history_sampler, float2(_507, _504.y), level(0.0)).xyz) * _513) * _550)) + ((float3(r_history_color.sample(g_history_sampler, _504, level(0.0)).xyz) * _525) * _550)) + ((float3(r_history_color.sample(g_history_sampler, float2(_531, _504.y), level(0.0)).xyz) * _537) * _550)) + ((float3(r_history_color.sample(g_history_sampler, float2(_507, _574), level(0.0)).xyz) * _513) * _581)) + ((float3(r_history_color.sample(g_history_sampler, float2(_504.x, _574), level(0.0)).xyz) * _525) * _581)) + ((float3(r_history_color.sample(g_history_sampler, _503, level(0.0)).xyz) * _537) * _581);
                _608 = float4(r_recurrent_0.sample(g_history_sampler, (_452 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _609 = _602;
            }
            else
            {
                _608 = float4(0.0);
                _609 = _437;
            }
            float3 _618 = powr(precise::max(precise::max((exp(precise::max(_609, float3(0.0)) * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0)) * 0.02999999932944774627685546875, float3(1.0000000133514319600180897396058e-10)), float3(0.1593017578125));
            float3 _628 = powr(fast::clamp(precise::max(powr((float3(0.8359375) + (_618 * 18.8515625)) / (float3(1.0) + (_618 * 18.6875)), float3(78.84375)), float3(0.0)) * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
            _647 = _608;
            _648 = (_387.xyz * _388) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_628 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_628 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * (1.0 - _388));
        }
        else
        {
            _647 = float4(0.0);
            _648 = _437;
        }
        rw_reprojected_color.write(half3(_648).xyzz, uint2(_196));
        float _655 = ((_383.x * 0.2125999927520751953125) + (_383.y * 0.715200006961822509765625)) + (_383.z * 0.072200000286102294921875);
        float _665 = ((_648.x * 0.2125999927520751953125) + (_648.y * 0.715200006961822509765625)) + (_648.z * 0.072200000286102294921875);
        half4 _688 = half4((half(2.0) * half(_655)) - half(1.0), (half(2.0) * half(_665)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_383.z - _655) - (_648.z - _665)), 2.0) + powr(0.635001242160797119140625 * ((_383.x - _655) - (_648.x - _665)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_647.x)) - half(1.0));
        half4 _701 = half4((half(2.0) * half(_647.y)) - half(1.0), (half(2.0) * half(_647.z)) - half(1.0), (half(2.0) * half(_647.w)) - half(1.0), half(0.0));
        uint2 _702 = _188 % uint2(2u);
        uint _707 = (16u * _702.x) + (512u * _702.y);
        uint _708 = _707 >> 2u;
        uint _711 = _708 + 1u;
        uint _714 = _708 + 2u;
        uint _717 = _708 + 3u;
        half4 _740 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_708] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_708] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_711] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_711] >> 16u)).x)));
        half2 _742 = _688.xy;
        float2 _744 = float2(_740.xy * _742);
        half2 _749 = _688.zw;
        float2 _751 = float2(_740.zw * _749);
        half4 _776 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_714] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_714] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_717] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_717] >> 16u)).x)));
        half2 _778 = _701.xy;
        float2 _780 = float2(_776.xy * _778);
        half2 _786 = _701.zw;
        float2 _788 = float2(_776.zw * _786);
        float _792 = (_788.x + _788.y) + ((_780.x + _780.y) + ((_751.x + _751.y) + (_744.x + _744.y)));
        float _793 = spvQuadSwap(_792, 0u);
        float _794 = _792 + _793;
        float _795 = spvQuadSwap(_794, 1u);
        uint _798 = (_707 + 32u) >> 2u;
        uint _801 = _798 + 1u;
        uint _804 = _798 + 2u;
        uint _807 = _798 + 3u;
        half4 _830 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_798] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_798] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_801] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_801] >> 16u)).x)));
        float2 _833 = float2(_830.xy * _742);
        float2 _839 = float2(_830.zw * _749);
        half4 _864 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_804] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_804] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_807] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_807] >> 16u)).x)));
        float2 _867 = float2(_864.xy * _778);
        float2 _874 = float2(_864.zw * _786);
        float _878 = (_874.x + _874.y) + ((_867.x + _867.y) + ((_839.x + _839.y) + (_833.x + _833.y)));
        float _879 = spvQuadSwap(_878, 0u);
        float _880 = _878 + _879;
        float _881 = spvQuadSwap(_880, 1u);
        uint _884 = (_707 + 64u) >> 2u;
        uint _887 = _884 + 1u;
        uint _890 = _884 + 2u;
        uint _893 = _884 + 3u;
        half4 _916 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_884] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_884] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_887] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_887] >> 16u)).x)));
        float2 _919 = float2(_916.xy * _742);
        float2 _925 = float2(_916.zw * _749);
        half4 _950 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_890] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_890] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_893] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_893] >> 16u)).x)));
        float2 _953 = float2(_950.xy * _778);
        float2 _960 = float2(_950.zw * _786);
        float _964 = (_960.x + _960.y) + ((_953.x + _953.y) + ((_925.x + _925.y) + (_919.x + _919.y)));
        float _965 = spvQuadSwap(_964, 0u);
        float _966 = _964 + _965;
        float _967 = spvQuadSwap(_966, 1u);
        uint _970 = (_707 + 96u) >> 2u;
        uint _973 = _970 + 1u;
        uint _976 = _970 + 2u;
        uint _979 = _970 + 3u;
        half4 _1002 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_970] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_970] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_973] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_973] >> 16u)).x)));
        float2 _1005 = float2(_1002.xy * _742);
        float2 _1011 = float2(_1002.zw * _749);
        half4 _1036 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_976] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_976] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_979] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_979] >> 16u)).x)));
        float2 _1039 = float2(_1036.xy * _778);
        float2 _1046 = float2(_1036.zw * _786);
        float _1050 = (_1046.x + _1046.y) + ((_1039.x + _1039.y) + ((_1011.x + _1011.y) + (_1005.x + _1005.y)));
        float _1051 = spvQuadSwap(_1050, 0u);
        float _1052 = _1050 + _1051;
        float _1053 = spvQuadSwap(_1052, 1u);
        uint _1056 = (_707 + 128u) >> 2u;
        uint _1059 = _1056 + 1u;
        uint _1062 = _1056 + 2u;
        uint _1065 = _1056 + 3u;
        half4 _1088 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1056] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1056] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1059] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1059] >> 16u)).x)));
        float2 _1091 = float2(_1088.xy * _742);
        float2 _1097 = float2(_1088.zw * _749);
        half4 _1122 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1062] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1062] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1065] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1065] >> 16u)).x)));
        float2 _1125 = float2(_1122.xy * _778);
        float2 _1132 = float2(_1122.zw * _786);
        float _1136 = (_1132.x + _1132.y) + ((_1125.x + _1125.y) + ((_1097.x + _1097.y) + (_1091.x + _1091.y)));
        float _1137 = spvQuadSwap(_1136, 0u);
        float _1138 = _1136 + _1137;
        float _1139 = spvQuadSwap(_1138, 1u);
        uint _1142 = (_707 + 160u) >> 2u;
        uint _1145 = _1142 + 1u;
        uint _1148 = _1142 + 2u;
        uint _1151 = _1142 + 3u;
        half4 _1174 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1142] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1142] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1145] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1145] >> 16u)).x)));
        float2 _1177 = float2(_1174.xy * _742);
        float2 _1183 = float2(_1174.zw * _749);
        half4 _1208 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1148] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1148] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1151] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1151] >> 16u)).x)));
        float2 _1211 = float2(_1208.xy * _778);
        float2 _1218 = float2(_1208.zw * _786);
        float _1222 = (_1218.x + _1218.y) + ((_1211.x + _1211.y) + ((_1183.x + _1183.y) + (_1177.x + _1177.y)));
        float _1223 = spvQuadSwap(_1222, 0u);
        float _1224 = _1222 + _1223;
        float _1225 = spvQuadSwap(_1224, 1u);
        uint _1228 = (_707 + 192u) >> 2u;
        uint _1231 = _1228 + 1u;
        uint _1234 = _1228 + 2u;
        uint _1237 = _1228 + 3u;
        half4 _1260 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1228] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1228] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1231] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1231] >> 16u)).x)));
        float2 _1263 = float2(_1260.xy * _742);
        float2 _1269 = float2(_1260.zw * _749);
        half4 _1294 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1234] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1234] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1237] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1237] >> 16u)).x)));
        float2 _1297 = float2(_1294.xy * _778);
        float2 _1304 = float2(_1294.zw * _786);
        float _1308 = (_1304.x + _1304.y) + ((_1297.x + _1297.y) + ((_1269.x + _1269.y) + (_1263.x + _1263.y)));
        float _1309 = spvQuadSwap(_1308, 0u);
        float _1310 = _1308 + _1309;
        float _1311 = spvQuadSwap(_1310, 1u);
        uint _1314 = (_707 + 224u) >> 2u;
        uint _1317 = _1314 + 1u;
        uint _1320 = _1314 + 2u;
        uint _1323 = _1314 + 3u;
        half4 _1346 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1314] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1314] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1317] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1317] >> 16u)).x)));
        float2 _1349 = float2(_1346.xy * _742);
        float2 _1355 = float2(_1346.zw * _749);
        half4 _1380 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1320] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1320] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1323] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1323] >> 16u)).x)));
        float2 _1383 = float2(_1380.xy * _778);
        float2 _1390 = float2(_1380.zw * _786);
        float _1394 = (_1390.x + _1390.y) + ((_1383.x + _1383.y) + ((_1355.x + _1355.y) + (_1349.x + _1349.y)));
        float _1395 = spvQuadSwap(_1394, 0u);
        float _1396 = _1394 + _1395;
        float _1397 = spvQuadSwap(_1396, 1u);
        uint _1400 = (_707 + 256u) >> 2u;
        uint _1403 = _1400 + 1u;
        uint _1406 = _1400 + 2u;
        uint _1409 = _1400 + 3u;
        half4 _1432 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1400] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1400] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1403] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1403] >> 16u)).x)));
        float2 _1435 = float2(_1432.xy * _742);
        float2 _1441 = float2(_1432.zw * _749);
        half4 _1466 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1406] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1406] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1409] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1409] >> 16u)).x)));
        float2 _1469 = float2(_1466.xy * _778);
        float2 _1476 = float2(_1466.zw * _786);
        float _1480 = (_1476.x + _1476.y) + ((_1469.x + _1469.y) + ((_1441.x + _1441.y) + (_1435.x + _1435.y)));
        float _1481 = spvQuadSwap(_1480, 0u);
        float _1482 = _1480 + _1481;
        float _1483 = spvQuadSwap(_1482, 1u);
        uint _1486 = (_707 + 288u) >> 2u;
        uint _1489 = _1486 + 1u;
        uint _1492 = _1486 + 2u;
        uint _1495 = _1486 + 3u;
        half4 _1518 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1486] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1486] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1489] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1489] >> 16u)).x)));
        float2 _1521 = float2(_1518.xy * _742);
        float2 _1527 = float2(_1518.zw * _749);
        half4 _1552 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1492] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1492] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1495] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1495] >> 16u)).x)));
        float2 _1555 = float2(_1552.xy * _778);
        float2 _1562 = float2(_1552.zw * _786);
        float _1566 = (_1562.x + _1562.y) + ((_1555.x + _1555.y) + ((_1527.x + _1527.y) + (_1521.x + _1521.y)));
        float _1567 = spvQuadSwap(_1566, 0u);
        float _1568 = _1566 + _1567;
        float _1569 = spvQuadSwap(_1568, 1u);
        uint _1572 = (_707 + 320u) >> 2u;
        uint _1575 = _1572 + 1u;
        uint _1578 = _1572 + 2u;
        uint _1581 = _1572 + 3u;
        half4 _1604 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1572] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1572] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1575] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1575] >> 16u)).x)));
        float2 _1607 = float2(_1604.xy * _742);
        float2 _1613 = float2(_1604.zw * _749);
        half4 _1638 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1578] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1578] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1581] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1581] >> 16u)).x)));
        float2 _1641 = float2(_1638.xy * _778);
        float2 _1648 = float2(_1638.zw * _786);
        float _1652 = (_1648.x + _1648.y) + ((_1641.x + _1641.y) + ((_1613.x + _1613.y) + (_1607.x + _1607.y)));
        float _1653 = spvQuadSwap(_1652, 0u);
        float _1654 = _1652 + _1653;
        float _1655 = spvQuadSwap(_1654, 1u);
        uint _1658 = (_707 + 352u) >> 2u;
        uint _1661 = _1658 + 1u;
        uint _1664 = _1658 + 2u;
        uint _1667 = _1658 + 3u;
        half4 _1690 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1658] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1658] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1661] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1661] >> 16u)).x)));
        float2 _1693 = float2(_1690.xy * _742);
        float2 _1699 = float2(_1690.zw * _749);
        half4 _1724 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1664] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1664] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1667] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1667] >> 16u)).x)));
        float2 _1727 = float2(_1724.xy * _778);
        float2 _1734 = float2(_1724.zw * _786);
        float _1738 = (_1734.x + _1734.y) + ((_1727.x + _1727.y) + ((_1699.x + _1699.y) + (_1693.x + _1693.y)));
        float _1739 = spvQuadSwap(_1738, 0u);
        float _1740 = _1738 + _1739;
        float _1741 = spvQuadSwap(_1740, 1u);
        uint _1744 = (_707 + 384u) >> 2u;
        uint _1747 = _1744 + 1u;
        uint _1750 = _1744 + 2u;
        uint _1753 = _1744 + 3u;
        half4 _1776 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1744] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1744] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1747] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1747] >> 16u)).x)));
        float2 _1779 = float2(_1776.xy * _742);
        float2 _1785 = float2(_1776.zw * _749);
        half4 _1810 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1750] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1750] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1753] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1753] >> 16u)).x)));
        float2 _1813 = float2(_1810.xy * _778);
        float2 _1820 = float2(_1810.zw * _786);
        float _1824 = (_1820.x + _1820.y) + ((_1813.x + _1813.y) + ((_1785.x + _1785.y) + (_1779.x + _1779.y)));
        float _1825 = spvQuadSwap(_1824, 0u);
        float _1826 = _1824 + _1825;
        float _1827 = spvQuadSwap(_1826, 1u);
        uint _1830 = (_707 + 416u) >> 2u;
        uint _1833 = _1830 + 1u;
        uint _1836 = _1830 + 2u;
        uint _1839 = _1830 + 3u;
        half4 _1862 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1830] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1830] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1833] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1833] >> 16u)).x)));
        float2 _1865 = float2(_1862.xy * _742);
        float2 _1871 = float2(_1862.zw * _749);
        half4 _1896 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1836] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1836] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1839] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1839] >> 16u)).x)));
        float2 _1899 = float2(_1896.xy * _778);
        float2 _1906 = float2(_1896.zw * _786);
        float _1910 = (_1906.x + _1906.y) + ((_1899.x + _1899.y) + ((_1871.x + _1871.y) + (_1865.x + _1865.y)));
        float _1911 = spvQuadSwap(_1910, 0u);
        float _1912 = _1910 + _1911;
        float _1913 = spvQuadSwap(_1912, 1u);
        uint _1916 = (_707 + 448u) >> 2u;
        uint _1919 = _1916 + 1u;
        uint _1922 = _1916 + 2u;
        uint _1925 = _1916 + 3u;
        half4 _1948 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1916] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1916] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1919] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1919] >> 16u)).x)));
        float2 _1951 = float2(_1948.xy * _742);
        float2 _1957 = float2(_1948.zw * _749);
        half4 _1982 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1922] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1922] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1925] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1925] >> 16u)).x)));
        float2 _1985 = float2(_1982.xy * _778);
        float2 _1992 = float2(_1982.zw * _786);
        float _1996 = (_1992.x + _1992.y) + ((_1985.x + _1985.y) + ((_1957.x + _1957.y) + (_1951.x + _1951.y)));
        float _1997 = spvQuadSwap(_1996, 0u);
        float _1998 = _1996 + _1997;
        float _1999 = spvQuadSwap(_1998, 1u);
        uint _2002 = (_707 + 480u) >> 2u;
        uint _2005 = _2002 + 1u;
        uint _2008 = _2002 + 2u;
        uint _2011 = _2002 + 3u;
        half4 _2034 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2002] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2002] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2005] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2005] >> 16u)).x)));
        float2 _2037 = float2(_2034.xy * _742);
        float2 _2043 = float2(_2034.zw * _749);
        half4 _2068 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2008] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2008] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2011] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2011] >> 16u)).x)));
        float2 _2071 = float2(_2068.xy * _778);
        float2 _2078 = float2(_2068.zw * _786);
        float _2082 = (_2078.x + _2078.y) + ((_2071.x + _2071.y) + ((_2043.x + _2043.y) + (_2037.x + _2037.y)));
        float _2083 = spvQuadSwap(_2082, 0u);
        float _2084 = _2082 + _2083;
        float _2085 = spvQuadSwap(_2084, 1u);
        if (all(_702 == uint2(0u)))
        {
            int4 _2132 = int4(rint((float4(_794 + _795, _880 + _881, _966 + _967, _1052 + _1053) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2160 = int4(rint((float4(_1138 + _1139, _1224 + _1225, _1310 + _1311, _1396 + _1397) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2188 = int4(rint((float4(_1482 + _1483, _1568 + _1569, _1654 + _1655, _1740 + _1741) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2216 = int4(rint((float4(_1826 + _1827, _1912 + _1913, _1998 + _1999, _2084 + _2085) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2244 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_188 / uint2(2u));
            uint4 _2250 = uint4(uint(_2244.x), uint(_2244.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2261 = ((((16u * _2250.x) + (61472u * _2250.y)) + _2250.z) + (132902464u * _2250.w)) >> 2u;
            ScratchBuffer._m0[_2261] = (((uint(clamp(_2132.x, -128, 127)) & 255u) | ((uint(clamp(_2132.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2132.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2132.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2261 + 1u] = (((uint(clamp(_2160.x, -128, 127)) & 255u) | ((uint(clamp(_2160.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2160.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2160.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2261 + 2u] = (((uint(clamp(_2188.x, -128, 127)) & 255u) | ((uint(clamp(_2188.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2188.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2188.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2261 + 3u] = (((uint(clamp(_2216.x, -128, 127)) & 255u) | ((uint(clamp(_2216.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2216.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2216.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

