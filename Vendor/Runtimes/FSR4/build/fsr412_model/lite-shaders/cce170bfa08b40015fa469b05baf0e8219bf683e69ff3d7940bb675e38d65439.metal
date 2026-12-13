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
        float3 _247 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_227, _228)), int2(0), _239))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
        uint _261 = uint(_224);
        float3 _271 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_261, _228)), int2(0), _239))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
        uint _285 = uint(_226);
        float3 _295 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_227, _285)), int2(0), _239))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
        float3 _318 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_261, _285)), int2(0), _239))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
        float _333 = _220.x;
        float _338 = MLSR_Optimized_Constants.scale.x * abs(float(_223) - _333);
        float _341 = exp((_338 * _338) * (-2.2634675502777099609375));
        float _345 = MLSR_Optimized_Constants.scale.x * abs(float(_224) - _333);
        float _348 = exp((_345 * _345) * (-2.2634675502777099609375));
        float _350 = _220.y;
        float _355 = MLSR_Optimized_Constants.scale.y * abs(float(_225) - _350);
        float _358 = exp((_355 * _355) * (-2.2634675502777099609375));
        float _362 = MLSR_Optimized_Constants.scale.y * abs(float(_226) - _350);
        float _365 = exp((_362 * _362) * (-2.2634675502777099609375));
        float _366 = _341 * _358;
        float _367 = _348 * _358;
        float _368 = _341 * _365;
        float _369 = _348 * _365;
        float _375 = precise::max(precise::max(precise::max(_366, _367), _368), _369);
        float3 _384 = ((((precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_247 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_247 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _366) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_271 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_271 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _367)) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_295 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_295 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _368)) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_318 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_318 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _369)) / float3(((_366 + _367) + _368) + _369);
        float4 _388 = float4(_384, _375);
        float _389 = _375 * 0.100000001490116119384765625;
        float2 _398 = (r_velocity.read(uint2(_197), 0u).xy * MLSR_Optimized_Constants.mv_scale) - MLSR_Optimized_Constants.fMotionVectorJitterCancellation;
        float2 _417;
        bool _418;
        do
        {
            bool _408;
            if (!any(isnan(_398)))
            {
                _408 = any(isinf(_398));
            }
            else
            {
                _408 = true;
            }
            bool _414;
            if (!_408)
            {
                _414 = any(_398 > float2(1000000.0));
            }
            else
            {
                _414 = true;
            }
            if (_414)
            {
                _417 = float2(0.0);
                _418 = true;
                break;
            }
            _417 = _398;
            _418 = false;
            break;
        } while(false);
        float3 _441;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _441 = _388.xyz;
        }
        else
        {
            _441 = float3(0.0);
        }
        bool _451;
        if (!_418)
        {
            _451 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _451 = false;
        }
        float4 _651;
        float3 _652;
        if (_451)
        {
            float2 _455 = _215 + (float2((abs(_417.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _417.x, (abs(_417.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _417.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _456 = _455 + float2(0.5);
            float _460 = _455.x;
            bool _467;
            if (0.0 <= _460)
            {
                _467 = _460 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _467 = false;
            }
            bool _472;
            if (_467)
            {
                _472 = 0.0 <= _455.y;
            }
            else
            {
                _472 = false;
            }
            bool _479;
            if (_472)
            {
                _479 = _455.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _479 = false;
            }
            float4 _612;
            float3 _613;
            if (_479)
            {
                float2 _482 = floor(_455);
                float2 _483 = _482 + float2(0.5);
                float2 _484 = _456 - _483;
                float2 _485 = _484 * 0.5;
                float2 _489 = _484 * (float2(-0.5) + (_484 * (float2(1.0) - _485)));
                float2 _490 = _484 * _484;
                float2 _491 = _484 * 1.5;
                float2 _498 = _484 * (float2(0.5) + (_484 * (float2(2.0) - _491)));
                float2 _500 = _490 * (float2(-0.5) + _485);
                float2 _501 = (float2(1.0) + (_490 * (float2(-2.5) + _491))) + _498;
                float2 _506 = (_482 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _507 = (_482 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _508 = (_483 + (_498 / _501)) / MLSR_Optimized_Constants.tex_size;
                float _511 = _506.x;
                float _512 = _506.y;
                float _517 = _489.x;
                float _519 = _489.y;
                float _529 = _501.x;
                float _535 = _507.x;
                float _541 = _500.x;
                float _554 = _501.y;
                float _578 = _507.y;
                float _585 = _500.y;
                float3 _606 = (((((((((float3(r_history_color.sample(g_history_sampler, _506, level(0.0)).xyz) * _517) * _519) + ((float3(r_history_color.sample(g_history_sampler, float2(_508.x, _512), level(0.0)).xyz) * _529) * _519)) + ((float3(r_history_color.sample(g_history_sampler, float2(_535, _512), level(0.0)).xyz) * _541) * _519)) + ((float3(r_history_color.sample(g_history_sampler, float2(_511, _508.y), level(0.0)).xyz) * _517) * _554)) + ((float3(r_history_color.sample(g_history_sampler, _508, level(0.0)).xyz) * _529) * _554)) + ((float3(r_history_color.sample(g_history_sampler, float2(_535, _508.y), level(0.0)).xyz) * _541) * _554)) + ((float3(r_history_color.sample(g_history_sampler, float2(_511, _578), level(0.0)).xyz) * _517) * _585)) + ((float3(r_history_color.sample(g_history_sampler, float2(_508.x, _578), level(0.0)).xyz) * _529) * _585)) + ((float3(r_history_color.sample(g_history_sampler, _507, level(0.0)).xyz) * _541) * _585);
                _612 = float4(r_recurrent_0.sample(g_history_sampler, (_456 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _613 = _606;
            }
            else
            {
                _612 = float4(0.0);
                _613 = _441;
            }
            float3 _622 = powr(precise::max(precise::max((exp(precise::max(_613, float3(0.0)) * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0)) * 0.02999999932944774627685546875, float3(1.0000000133514319600180897396058e-10)), float3(0.1593017578125));
            float3 _632 = powr(fast::clamp(precise::max(powr((float3(0.8359375) + (_622 * 18.8515625)) / (float3(1.0) + (_622 * 18.6875)), float3(78.84375)), float3(0.0)) * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
            _651 = _612;
            _652 = (_388.xyz * _389) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_632 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_632 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * (1.0 - _389));
        }
        else
        {
            _651 = float4(0.0);
            _652 = _441;
        }
        rw_reprojected_color.write(half3(_652).xyzz, uint2(_197));
        float _659 = ((_384.x * 0.2125999927520751953125) + (_384.y * 0.715200006961822509765625)) + (_384.z * 0.072200000286102294921875);
        float _669 = ((_652.x * 0.2125999927520751953125) + (_652.y * 0.715200006961822509765625)) + (_652.z * 0.072200000286102294921875);
        half4 _692 = half4((half(2.0) * half(_659)) - half(1.0), (half(2.0) * half(_669)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_384.z - _659) - (_652.z - _669)), 2.0) + powr(0.635001242160797119140625 * ((_384.x - _659) - (_652.x - _669)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_651.x)) - half(1.0));
        half4 _705 = half4((half(2.0) * half(_651.y)) - half(1.0), (half(2.0) * half(_651.z)) - half(1.0), (half(2.0) * half(_651.w)) - half(1.0), half(0.0));
        uint2 _706 = _189 % uint2(2u);
        uint _711 = (16u * _706.x) + (512u * _706.y);
        uint _712 = _711 >> 2u;
        uint _715 = _712 + 1u;
        uint _718 = _712 + 2u;
        uint _721 = _712 + 3u;
        half4 _744 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_712] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_712] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_715] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_715] >> 16u)).x)));
        half2 _746 = _692.xy;
        float2 _748 = float2(_744.xy * _746);
        half2 _753 = _692.zw;
        float2 _755 = float2(_744.zw * _753);
        half4 _780 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_718] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_718] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_721] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_721] >> 16u)).x)));
        half2 _782 = _705.xy;
        float2 _784 = float2(_780.xy * _782);
        half2 _790 = _705.zw;
        float2 _792 = float2(_780.zw * _790);
        float _796 = (_792.x + _792.y) + ((_784.x + _784.y) + ((_755.x + _755.y) + (_748.x + _748.y)));
        float _797 = spvQuadSwap(_796, 0u);
        float _798 = _796 + _797;
        float _799 = spvQuadSwap(_798, 1u);
        uint _802 = (_711 + 32u) >> 2u;
        uint _805 = _802 + 1u;
        uint _808 = _802 + 2u;
        uint _811 = _802 + 3u;
        half4 _834 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_802] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_802] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_805] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_805] >> 16u)).x)));
        float2 _837 = float2(_834.xy * _746);
        float2 _843 = float2(_834.zw * _753);
        half4 _868 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_808] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_808] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_811] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_811] >> 16u)).x)));
        float2 _871 = float2(_868.xy * _782);
        float2 _878 = float2(_868.zw * _790);
        float _882 = (_878.x + _878.y) + ((_871.x + _871.y) + ((_843.x + _843.y) + (_837.x + _837.y)));
        float _883 = spvQuadSwap(_882, 0u);
        float _884 = _882 + _883;
        float _885 = spvQuadSwap(_884, 1u);
        uint _888 = (_711 + 64u) >> 2u;
        uint _891 = _888 + 1u;
        uint _894 = _888 + 2u;
        uint _897 = _888 + 3u;
        half4 _920 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_888] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_888] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_891] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_891] >> 16u)).x)));
        float2 _923 = float2(_920.xy * _746);
        float2 _929 = float2(_920.zw * _753);
        half4 _954 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_894] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_894] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_897] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_897] >> 16u)).x)));
        float2 _957 = float2(_954.xy * _782);
        float2 _964 = float2(_954.zw * _790);
        float _968 = (_964.x + _964.y) + ((_957.x + _957.y) + ((_929.x + _929.y) + (_923.x + _923.y)));
        float _969 = spvQuadSwap(_968, 0u);
        float _970 = _968 + _969;
        float _971 = spvQuadSwap(_970, 1u);
        uint _974 = (_711 + 96u) >> 2u;
        uint _977 = _974 + 1u;
        uint _980 = _974 + 2u;
        uint _983 = _974 + 3u;
        half4 _1006 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_974] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_974] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_977] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_977] >> 16u)).x)));
        float2 _1009 = float2(_1006.xy * _746);
        float2 _1015 = float2(_1006.zw * _753);
        half4 _1040 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_980] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_980] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_983] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_983] >> 16u)).x)));
        float2 _1043 = float2(_1040.xy * _782);
        float2 _1050 = float2(_1040.zw * _790);
        float _1054 = (_1050.x + _1050.y) + ((_1043.x + _1043.y) + ((_1015.x + _1015.y) + (_1009.x + _1009.y)));
        float _1055 = spvQuadSwap(_1054, 0u);
        float _1056 = _1054 + _1055;
        float _1057 = spvQuadSwap(_1056, 1u);
        uint _1060 = (_711 + 128u) >> 2u;
        uint _1063 = _1060 + 1u;
        uint _1066 = _1060 + 2u;
        uint _1069 = _1060 + 3u;
        half4 _1092 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1060] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1060] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1063] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1063] >> 16u)).x)));
        float2 _1095 = float2(_1092.xy * _746);
        float2 _1101 = float2(_1092.zw * _753);
        half4 _1126 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1066] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1066] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1069] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1069] >> 16u)).x)));
        float2 _1129 = float2(_1126.xy * _782);
        float2 _1136 = float2(_1126.zw * _790);
        float _1140 = (_1136.x + _1136.y) + ((_1129.x + _1129.y) + ((_1101.x + _1101.y) + (_1095.x + _1095.y)));
        float _1141 = spvQuadSwap(_1140, 0u);
        float _1142 = _1140 + _1141;
        float _1143 = spvQuadSwap(_1142, 1u);
        uint _1146 = (_711 + 160u) >> 2u;
        uint _1149 = _1146 + 1u;
        uint _1152 = _1146 + 2u;
        uint _1155 = _1146 + 3u;
        half4 _1178 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1146] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1146] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1149] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1149] >> 16u)).x)));
        float2 _1181 = float2(_1178.xy * _746);
        float2 _1187 = float2(_1178.zw * _753);
        half4 _1212 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1152] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1152] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1155] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1155] >> 16u)).x)));
        float2 _1215 = float2(_1212.xy * _782);
        float2 _1222 = float2(_1212.zw * _790);
        float _1226 = (_1222.x + _1222.y) + ((_1215.x + _1215.y) + ((_1187.x + _1187.y) + (_1181.x + _1181.y)));
        float _1227 = spvQuadSwap(_1226, 0u);
        float _1228 = _1226 + _1227;
        float _1229 = spvQuadSwap(_1228, 1u);
        uint _1232 = (_711 + 192u) >> 2u;
        uint _1235 = _1232 + 1u;
        uint _1238 = _1232 + 2u;
        uint _1241 = _1232 + 3u;
        half4 _1264 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1232] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1232] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1235] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1235] >> 16u)).x)));
        float2 _1267 = float2(_1264.xy * _746);
        float2 _1273 = float2(_1264.zw * _753);
        half4 _1298 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1238] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1238] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1241] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1241] >> 16u)).x)));
        float2 _1301 = float2(_1298.xy * _782);
        float2 _1308 = float2(_1298.zw * _790);
        float _1312 = (_1308.x + _1308.y) + ((_1301.x + _1301.y) + ((_1273.x + _1273.y) + (_1267.x + _1267.y)));
        float _1313 = spvQuadSwap(_1312, 0u);
        float _1314 = _1312 + _1313;
        float _1315 = spvQuadSwap(_1314, 1u);
        uint _1318 = (_711 + 224u) >> 2u;
        uint _1321 = _1318 + 1u;
        uint _1324 = _1318 + 2u;
        uint _1327 = _1318 + 3u;
        half4 _1350 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1318] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1318] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1321] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1321] >> 16u)).x)));
        float2 _1353 = float2(_1350.xy * _746);
        float2 _1359 = float2(_1350.zw * _753);
        half4 _1384 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1324] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1324] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1327] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1327] >> 16u)).x)));
        float2 _1387 = float2(_1384.xy * _782);
        float2 _1394 = float2(_1384.zw * _790);
        float _1398 = (_1394.x + _1394.y) + ((_1387.x + _1387.y) + ((_1359.x + _1359.y) + (_1353.x + _1353.y)));
        float _1399 = spvQuadSwap(_1398, 0u);
        float _1400 = _1398 + _1399;
        float _1401 = spvQuadSwap(_1400, 1u);
        uint _1404 = (_711 + 256u) >> 2u;
        uint _1407 = _1404 + 1u;
        uint _1410 = _1404 + 2u;
        uint _1413 = _1404 + 3u;
        half4 _1436 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1404] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1404] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1407] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1407] >> 16u)).x)));
        float2 _1439 = float2(_1436.xy * _746);
        float2 _1445 = float2(_1436.zw * _753);
        half4 _1470 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1410] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1410] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1413] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1413] >> 16u)).x)));
        float2 _1473 = float2(_1470.xy * _782);
        float2 _1480 = float2(_1470.zw * _790);
        float _1484 = (_1480.x + _1480.y) + ((_1473.x + _1473.y) + ((_1445.x + _1445.y) + (_1439.x + _1439.y)));
        float _1485 = spvQuadSwap(_1484, 0u);
        float _1486 = _1484 + _1485;
        float _1487 = spvQuadSwap(_1486, 1u);
        uint _1490 = (_711 + 288u) >> 2u;
        uint _1493 = _1490 + 1u;
        uint _1496 = _1490 + 2u;
        uint _1499 = _1490 + 3u;
        half4 _1522 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1490] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1490] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1493] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1493] >> 16u)).x)));
        float2 _1525 = float2(_1522.xy * _746);
        float2 _1531 = float2(_1522.zw * _753);
        half4 _1556 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1496] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1496] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1499] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1499] >> 16u)).x)));
        float2 _1559 = float2(_1556.xy * _782);
        float2 _1566 = float2(_1556.zw * _790);
        float _1570 = (_1566.x + _1566.y) + ((_1559.x + _1559.y) + ((_1531.x + _1531.y) + (_1525.x + _1525.y)));
        float _1571 = spvQuadSwap(_1570, 0u);
        float _1572 = _1570 + _1571;
        float _1573 = spvQuadSwap(_1572, 1u);
        uint _1576 = (_711 + 320u) >> 2u;
        uint _1579 = _1576 + 1u;
        uint _1582 = _1576 + 2u;
        uint _1585 = _1576 + 3u;
        half4 _1608 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1576] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1576] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1579] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1579] >> 16u)).x)));
        float2 _1611 = float2(_1608.xy * _746);
        float2 _1617 = float2(_1608.zw * _753);
        half4 _1642 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1582] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1582] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1585] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1585] >> 16u)).x)));
        float2 _1645 = float2(_1642.xy * _782);
        float2 _1652 = float2(_1642.zw * _790);
        float _1656 = (_1652.x + _1652.y) + ((_1645.x + _1645.y) + ((_1617.x + _1617.y) + (_1611.x + _1611.y)));
        float _1657 = spvQuadSwap(_1656, 0u);
        float _1658 = _1656 + _1657;
        float _1659 = spvQuadSwap(_1658, 1u);
        uint _1662 = (_711 + 352u) >> 2u;
        uint _1665 = _1662 + 1u;
        uint _1668 = _1662 + 2u;
        uint _1671 = _1662 + 3u;
        half4 _1694 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1662] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1662] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1665] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1665] >> 16u)).x)));
        float2 _1697 = float2(_1694.xy * _746);
        float2 _1703 = float2(_1694.zw * _753);
        half4 _1728 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1668] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1668] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1671] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1671] >> 16u)).x)));
        float2 _1731 = float2(_1728.xy * _782);
        float2 _1738 = float2(_1728.zw * _790);
        float _1742 = (_1738.x + _1738.y) + ((_1731.x + _1731.y) + ((_1703.x + _1703.y) + (_1697.x + _1697.y)));
        float _1743 = spvQuadSwap(_1742, 0u);
        float _1744 = _1742 + _1743;
        float _1745 = spvQuadSwap(_1744, 1u);
        uint _1748 = (_711 + 384u) >> 2u;
        uint _1751 = _1748 + 1u;
        uint _1754 = _1748 + 2u;
        uint _1757 = _1748 + 3u;
        half4 _1780 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1748] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1748] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1751] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1751] >> 16u)).x)));
        float2 _1783 = float2(_1780.xy * _746);
        float2 _1789 = float2(_1780.zw * _753);
        half4 _1814 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1754] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1754] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1757] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1757] >> 16u)).x)));
        float2 _1817 = float2(_1814.xy * _782);
        float2 _1824 = float2(_1814.zw * _790);
        float _1828 = (_1824.x + _1824.y) + ((_1817.x + _1817.y) + ((_1789.x + _1789.y) + (_1783.x + _1783.y)));
        float _1829 = spvQuadSwap(_1828, 0u);
        float _1830 = _1828 + _1829;
        float _1831 = spvQuadSwap(_1830, 1u);
        uint _1834 = (_711 + 416u) >> 2u;
        uint _1837 = _1834 + 1u;
        uint _1840 = _1834 + 2u;
        uint _1843 = _1834 + 3u;
        half4 _1866 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1834] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1834] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1837] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1837] >> 16u)).x)));
        float2 _1869 = float2(_1866.xy * _746);
        float2 _1875 = float2(_1866.zw * _753);
        half4 _1900 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1840] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1840] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1843] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1843] >> 16u)).x)));
        float2 _1903 = float2(_1900.xy * _782);
        float2 _1910 = float2(_1900.zw * _790);
        float _1914 = (_1910.x + _1910.y) + ((_1903.x + _1903.y) + ((_1875.x + _1875.y) + (_1869.x + _1869.y)));
        float _1915 = spvQuadSwap(_1914, 0u);
        float _1916 = _1914 + _1915;
        float _1917 = spvQuadSwap(_1916, 1u);
        uint _1920 = (_711 + 448u) >> 2u;
        uint _1923 = _1920 + 1u;
        uint _1926 = _1920 + 2u;
        uint _1929 = _1920 + 3u;
        half4 _1952 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1920] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1920] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1923] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1923] >> 16u)).x)));
        float2 _1955 = float2(_1952.xy * _746);
        float2 _1961 = float2(_1952.zw * _753);
        half4 _1986 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1926] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1926] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1929] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1929] >> 16u)).x)));
        float2 _1989 = float2(_1986.xy * _782);
        float2 _1996 = float2(_1986.zw * _790);
        float _2000 = (_1996.x + _1996.y) + ((_1989.x + _1989.y) + ((_1961.x + _1961.y) + (_1955.x + _1955.y)));
        float _2001 = spvQuadSwap(_2000, 0u);
        float _2002 = _2000 + _2001;
        float _2003 = spvQuadSwap(_2002, 1u);
        uint _2006 = (_711 + 480u) >> 2u;
        uint _2009 = _2006 + 1u;
        uint _2012 = _2006 + 2u;
        uint _2015 = _2006 + 3u;
        half4 _2038 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2006] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2006] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2009] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2009] >> 16u)).x)));
        float2 _2041 = float2(_2038.xy * _746);
        float2 _2047 = float2(_2038.zw * _753);
        half4 _2072 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2012] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2012] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2015] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2015] >> 16u)).x)));
        float2 _2075 = float2(_2072.xy * _782);
        float2 _2082 = float2(_2072.zw * _790);
        float _2086 = (_2082.x + _2082.y) + ((_2075.x + _2075.y) + ((_2047.x + _2047.y) + (_2041.x + _2041.y)));
        float _2087 = spvQuadSwap(_2086, 0u);
        float _2088 = _2086 + _2087;
        float _2089 = spvQuadSwap(_2088, 1u);
        if (all(_706 == uint2(0u)))
        {
            int4 _2136 = int4(rint((float4(_798 + _799, _884 + _885, _970 + _971, _1056 + _1057) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2164 = int4(rint((float4(_1142 + _1143, _1228 + _1229, _1314 + _1315, _1400 + _1401) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2192 = int4(rint((float4(_1486 + _1487, _1572 + _1573, _1658 + _1659, _1744 + _1745) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2220 = int4(rint((float4(_1830 + _1831, _1916 + _1917, _2002 + _2003, _2088 + _2089) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2248 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_189 / uint2(2u));
            uint4 _2254 = uint4(uint(_2248.x), uint(_2248.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2265 = ((((16u * _2254.x) + (61472u * _2254.y)) + _2254.z) + (132902464u * _2254.w)) >> 2u;
            ScratchBuffer._m0[_2265] = (((uint(clamp(_2136.x, -128, 127)) & 255u) | ((uint(clamp(_2136.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2136.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2136.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2265 + 1u] = (((uint(clamp(_2164.x, -128, 127)) & 255u) | ((uint(clamp(_2164.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2164.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2164.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2265 + 2u] = (((uint(clamp(_2192.x, -128, 127)) & 255u) | ((uint(clamp(_2192.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2192.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2192.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2265 + 3u] = (((uint(clamp(_2220.x, -128, 127)) & 255u) | ((uint(clamp(_2220.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2220.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2220.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

