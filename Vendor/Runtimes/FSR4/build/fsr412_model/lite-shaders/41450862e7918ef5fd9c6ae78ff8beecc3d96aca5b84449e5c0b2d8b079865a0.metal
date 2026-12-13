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
        uint _155 = gl_LocalInvocationID.x >> 2u;
        uint2 _165 = uint2(((_155 % 8u) << 1u) | (gl_LocalInvocationID.x & 1u), ((_155 / 8u) << 1u) | ((gl_LocalInvocationID.x & 3u) >> 1u));
        uint2 _173 = _165 + uint2(gl_WorkGroupID.x * 16u, gl_WorkGroupID.y * 16u);
        bool _184;
        if (_173.x < MLSR_Optimized_Constants.width)
        {
            _184 = _173.y >= MLSR_Optimized_Constants.height;
        }
        else
        {
            _184 = true;
        }
        if (_184)
        {
            break;
        }
        float2 _191 = float2(_173);
        float2 _196 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + (_191 * MLSR_Optimized_Constants.inv_scale)) + MLSR_Optimized_Constants.jitter;
        int2 _198 = int2(floor(_196));
        int _199 = _198.x;
        int _200 = _199 + 1;
        int _201 = _198.y;
        int _202 = _201 + 1;
        uint _203 = uint(_199);
        uint _204 = uint(_201);
        int2 _215 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
        uint _222 = uint(_200);
        uint _231 = uint(_202);
        float _249 = _196.x;
        float _254 = MLSR_Optimized_Constants.scale.x * abs(float(_199) - _249);
        float _257 = exp((_254 * _254) * (-2.2634675502777099609375));
        float _261 = MLSR_Optimized_Constants.scale.x * abs(float(_200) - _249);
        float _264 = exp((_261 * _261) * (-2.2634675502777099609375));
        float _266 = _196.y;
        float _271 = MLSR_Optimized_Constants.scale.y * abs(float(_201) - _266);
        float _274 = exp((_271 * _271) * (-2.2634675502777099609375));
        float _278 = MLSR_Optimized_Constants.scale.y * abs(float(_202) - _266);
        float _281 = exp((_278 * _278) * (-2.2634675502777099609375));
        float _282 = _257 * _274;
        float _283 = _264 * _274;
        float _284 = _257 * _281;
        float _285 = _264 * _281;
        float _291 = precise::max(precise::max(precise::max(_282, _283), _284), _285);
        float3 _300 = (((((r_input_color.read(uint2(uint2(clamp(int2(uint2(_203, _204)), int2(0), _215))), 0u).xyz * 1.0) * _282) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_222, _204)), int2(0), _215))), 0u).xyz * 1.0) * _283)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_203, _231)), int2(0), _215))), 0u).xyz * 1.0) * _284)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_222, _231)), int2(0), _215))), 0u).xyz * 1.0) * _285)) / float3(((_282 + _283) + _284) + _285);
        float _301 = _300.x;
        float _303 = _300.z;
        float4 _304 = float4(_301, _300.y, _303, _291);
        float _305 = _291 * 0.100000001490116119384765625;
        float2 _311 = r_velocity.read(uint2(_173), 0u).xy * MLSR_Optimized_Constants.mv_scale;
        float2 _330;
        bool _331;
        do
        {
            bool _321;
            if (!any(isnan(_311)))
            {
                _321 = any(isinf(_311));
            }
            else
            {
                _321 = true;
            }
            bool _327;
            if (!_321)
            {
                _327 = any(_311 > float2(1000000.0));
            }
            else
            {
                _327 = true;
            }
            if (_327)
            {
                _330 = float2(0.0);
                _331 = true;
                break;
            }
            _330 = _311;
            _331 = false;
            break;
        } while(false);
        float3 _354;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _354 = _304.xyz;
        }
        else
        {
            _354 = float3(0.0);
        }
        bool _364;
        if (!_331)
        {
            _364 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _364 = false;
        }
        float4 _534;
        float3 _535;
        if (_364)
        {
            float2 _368 = _191 + (float2((abs(_330.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _330.x, (abs(_330.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _330.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _369 = _368 + float2(0.5);
            float _373 = _368.x;
            bool _380;
            if (0.0 <= _373)
            {
                _380 = _373 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _380 = false;
            }
            bool _385;
            if (_380)
            {
                _385 = 0.0 <= _368.y;
            }
            else
            {
                _385 = false;
            }
            bool _392;
            if (_385)
            {
                _392 = _368.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _392 = false;
            }
            float4 _525;
            float3 _526;
            if (_392)
            {
                float2 _395 = floor(_368);
                float2 _396 = _395 + float2(0.5);
                float2 _397 = _369 - _396;
                float2 _398 = _397 * 0.5;
                float2 _402 = _397 * (float2(-0.5) + (_397 * (float2(1.0) - _398)));
                float2 _403 = _397 * _397;
                float2 _404 = _397 * 1.5;
                float2 _411 = _397 * (float2(0.5) + (_397 * (float2(2.0) - _404)));
                float2 _413 = _403 * (float2(-0.5) + _398);
                float2 _414 = (float2(1.0) + (_403 * (float2(-2.5) + _404))) + _411;
                float2 _419 = (_395 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _420 = (_395 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _421 = (_396 + (_411 / _414)) / MLSR_Optimized_Constants.tex_size;
                float _424 = _419.x;
                float _425 = _419.y;
                float _430 = _402.x;
                float _432 = _402.y;
                float _442 = _414.x;
                float _448 = _420.x;
                float _454 = _413.x;
                float _467 = _414.y;
                float _491 = _420.y;
                float _498 = _413.y;
                float3 _519 = (((((((((float3(r_history_color.sample(g_history_sampler, _419, level(0.0)).xyz) * _430) * _432) + ((float3(r_history_color.sample(g_history_sampler, float2(_421.x, _425), level(0.0)).xyz) * _442) * _432)) + ((float3(r_history_color.sample(g_history_sampler, float2(_448, _425), level(0.0)).xyz) * _454) * _432)) + ((float3(r_history_color.sample(g_history_sampler, float2(_424, _421.y), level(0.0)).xyz) * _430) * _467)) + ((float3(r_history_color.sample(g_history_sampler, _421, level(0.0)).xyz) * _442) * _467)) + ((float3(r_history_color.sample(g_history_sampler, float2(_448, _421.y), level(0.0)).xyz) * _454) * _467)) + ((float3(r_history_color.sample(g_history_sampler, float2(_424, _491), level(0.0)).xyz) * _430) * _498)) + ((float3(r_history_color.sample(g_history_sampler, float2(_421.x, _491), level(0.0)).xyz) * _442) * _498)) + ((float3(r_history_color.sample(g_history_sampler, _420, level(0.0)).xyz) * _454) * _498);
                _525 = float4(r_recurrent_0.sample(g_history_sampler, (_369 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _526 = _519;
            }
            else
            {
                _525 = float4(0.0);
                _526 = _354;
            }
            _534 = _525;
            _535 = (_304.xyz * _305) + ((precise::max(_526, float3(0.0)) * 1.0) * (1.0 - _305));
        }
        else
        {
            _534 = float4(0.0);
            _535 = _354;
        }
        rw_reprojected_color.write(half3(_535).xyzz, uint2(_173));
        float _542 = ((_301 * 0.2125999927520751953125) + (_300.y * 0.715200006961822509765625)) + (_303 * 0.072200000286102294921875);
        float _552 = ((_535.x * 0.2125999927520751953125) + (_535.y * 0.715200006961822509765625)) + (_535.z * 0.072200000286102294921875);
        half4 _575 = half4((half(2.0) * half(_542)) - half(1.0), (half(2.0) * half(_552)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_303 - _542) - (_535.z - _552)), 2.0) + powr(0.635001242160797119140625 * ((_301 - _542) - (_535.x - _552)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_534.x)) - half(1.0));
        half4 _588 = half4((half(2.0) * half(_534.y)) - half(1.0), (half(2.0) * half(_534.z)) - half(1.0), (half(2.0) * half(_534.w)) - half(1.0), half(0.0));
        uint2 _589 = _165 % uint2(2u);
        uint _594 = (16u * _589.x) + (512u * _589.y);
        uint _595 = _594 >> 2u;
        uint _598 = _595 + 1u;
        uint _601 = _595 + 2u;
        uint _604 = _595 + 3u;
        half4 _627 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_595] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_595] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_598] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_598] >> 16u)).x)));
        half2 _629 = _575.xy;
        float2 _631 = float2(_627.xy * _629);
        half2 _636 = _575.zw;
        float2 _638 = float2(_627.zw * _636);
        half4 _663 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_601] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_601] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_604] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_604] >> 16u)).x)));
        half2 _665 = _588.xy;
        float2 _667 = float2(_663.xy * _665);
        half2 _673 = _588.zw;
        float2 _675 = float2(_663.zw * _673);
        float _679 = (_675.x + _675.y) + ((_667.x + _667.y) + ((_638.x + _638.y) + (_631.x + _631.y)));
        float _680 = spvQuadSwap(_679, 0u);
        float _681 = _679 + _680;
        float _682 = spvQuadSwap(_681, 1u);
        uint _685 = (_594 + 32u) >> 2u;
        uint _688 = _685 + 1u;
        uint _691 = _685 + 2u;
        uint _694 = _685 + 3u;
        half4 _717 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_685] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_685] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_688] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_688] >> 16u)).x)));
        float2 _720 = float2(_717.xy * _629);
        float2 _726 = float2(_717.zw * _636);
        half4 _751 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_691] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_691] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_694] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_694] >> 16u)).x)));
        float2 _754 = float2(_751.xy * _665);
        float2 _761 = float2(_751.zw * _673);
        float _765 = (_761.x + _761.y) + ((_754.x + _754.y) + ((_726.x + _726.y) + (_720.x + _720.y)));
        float _766 = spvQuadSwap(_765, 0u);
        float _767 = _765 + _766;
        float _768 = spvQuadSwap(_767, 1u);
        uint _771 = (_594 + 64u) >> 2u;
        uint _774 = _771 + 1u;
        uint _777 = _771 + 2u;
        uint _780 = _771 + 3u;
        half4 _803 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_771] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_771] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_774] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_774] >> 16u)).x)));
        float2 _806 = float2(_803.xy * _629);
        float2 _812 = float2(_803.zw * _636);
        half4 _837 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_777] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_777] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_780] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_780] >> 16u)).x)));
        float2 _840 = float2(_837.xy * _665);
        float2 _847 = float2(_837.zw * _673);
        float _851 = (_847.x + _847.y) + ((_840.x + _840.y) + ((_812.x + _812.y) + (_806.x + _806.y)));
        float _852 = spvQuadSwap(_851, 0u);
        float _853 = _851 + _852;
        float _854 = spvQuadSwap(_853, 1u);
        uint _857 = (_594 + 96u) >> 2u;
        uint _860 = _857 + 1u;
        uint _863 = _857 + 2u;
        uint _866 = _857 + 3u;
        half4 _889 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_857] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_857] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_860] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_860] >> 16u)).x)));
        float2 _892 = float2(_889.xy * _629);
        float2 _898 = float2(_889.zw * _636);
        half4 _923 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_863] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_863] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_866] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_866] >> 16u)).x)));
        float2 _926 = float2(_923.xy * _665);
        float2 _933 = float2(_923.zw * _673);
        float _937 = (_933.x + _933.y) + ((_926.x + _926.y) + ((_898.x + _898.y) + (_892.x + _892.y)));
        float _938 = spvQuadSwap(_937, 0u);
        float _939 = _937 + _938;
        float _940 = spvQuadSwap(_939, 1u);
        uint _943 = (_594 + 128u) >> 2u;
        uint _946 = _943 + 1u;
        uint _949 = _943 + 2u;
        uint _952 = _943 + 3u;
        half4 _975 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_943] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_943] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_946] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_946] >> 16u)).x)));
        float2 _978 = float2(_975.xy * _629);
        float2 _984 = float2(_975.zw * _636);
        half4 _1009 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_949] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_949] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_952] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_952] >> 16u)).x)));
        float2 _1012 = float2(_1009.xy * _665);
        float2 _1019 = float2(_1009.zw * _673);
        float _1023 = (_1019.x + _1019.y) + ((_1012.x + _1012.y) + ((_984.x + _984.y) + (_978.x + _978.y)));
        float _1024 = spvQuadSwap(_1023, 0u);
        float _1025 = _1023 + _1024;
        float _1026 = spvQuadSwap(_1025, 1u);
        uint _1029 = (_594 + 160u) >> 2u;
        uint _1032 = _1029 + 1u;
        uint _1035 = _1029 + 2u;
        uint _1038 = _1029 + 3u;
        half4 _1061 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1029] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1029] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1032] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1032] >> 16u)).x)));
        float2 _1064 = float2(_1061.xy * _629);
        float2 _1070 = float2(_1061.zw * _636);
        half4 _1095 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1035] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1035] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1038] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1038] >> 16u)).x)));
        float2 _1098 = float2(_1095.xy * _665);
        float2 _1105 = float2(_1095.zw * _673);
        float _1109 = (_1105.x + _1105.y) + ((_1098.x + _1098.y) + ((_1070.x + _1070.y) + (_1064.x + _1064.y)));
        float _1110 = spvQuadSwap(_1109, 0u);
        float _1111 = _1109 + _1110;
        float _1112 = spvQuadSwap(_1111, 1u);
        uint _1115 = (_594 + 192u) >> 2u;
        uint _1118 = _1115 + 1u;
        uint _1121 = _1115 + 2u;
        uint _1124 = _1115 + 3u;
        half4 _1147 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1115] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1115] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1118] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1118] >> 16u)).x)));
        float2 _1150 = float2(_1147.xy * _629);
        float2 _1156 = float2(_1147.zw * _636);
        half4 _1181 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1121] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1121] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1124] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1124] >> 16u)).x)));
        float2 _1184 = float2(_1181.xy * _665);
        float2 _1191 = float2(_1181.zw * _673);
        float _1195 = (_1191.x + _1191.y) + ((_1184.x + _1184.y) + ((_1156.x + _1156.y) + (_1150.x + _1150.y)));
        float _1196 = spvQuadSwap(_1195, 0u);
        float _1197 = _1195 + _1196;
        float _1198 = spvQuadSwap(_1197, 1u);
        uint _1201 = (_594 + 224u) >> 2u;
        uint _1204 = _1201 + 1u;
        uint _1207 = _1201 + 2u;
        uint _1210 = _1201 + 3u;
        half4 _1233 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1201] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1201] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1204] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1204] >> 16u)).x)));
        float2 _1236 = float2(_1233.xy * _629);
        float2 _1242 = float2(_1233.zw * _636);
        half4 _1267 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1207] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1207] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1210] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1210] >> 16u)).x)));
        float2 _1270 = float2(_1267.xy * _665);
        float2 _1277 = float2(_1267.zw * _673);
        float _1281 = (_1277.x + _1277.y) + ((_1270.x + _1270.y) + ((_1242.x + _1242.y) + (_1236.x + _1236.y)));
        float _1282 = spvQuadSwap(_1281, 0u);
        float _1283 = _1281 + _1282;
        float _1284 = spvQuadSwap(_1283, 1u);
        uint _1287 = (_594 + 256u) >> 2u;
        uint _1290 = _1287 + 1u;
        uint _1293 = _1287 + 2u;
        uint _1296 = _1287 + 3u;
        half4 _1319 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1287] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1287] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1290] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1290] >> 16u)).x)));
        float2 _1322 = float2(_1319.xy * _629);
        float2 _1328 = float2(_1319.zw * _636);
        half4 _1353 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1293] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1293] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1296] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1296] >> 16u)).x)));
        float2 _1356 = float2(_1353.xy * _665);
        float2 _1363 = float2(_1353.zw * _673);
        float _1367 = (_1363.x + _1363.y) + ((_1356.x + _1356.y) + ((_1328.x + _1328.y) + (_1322.x + _1322.y)));
        float _1368 = spvQuadSwap(_1367, 0u);
        float _1369 = _1367 + _1368;
        float _1370 = spvQuadSwap(_1369, 1u);
        uint _1373 = (_594 + 288u) >> 2u;
        uint _1376 = _1373 + 1u;
        uint _1379 = _1373 + 2u;
        uint _1382 = _1373 + 3u;
        half4 _1405 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1373] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1373] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1376] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1376] >> 16u)).x)));
        float2 _1408 = float2(_1405.xy * _629);
        float2 _1414 = float2(_1405.zw * _636);
        half4 _1439 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1379] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1379] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1382] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1382] >> 16u)).x)));
        float2 _1442 = float2(_1439.xy * _665);
        float2 _1449 = float2(_1439.zw * _673);
        float _1453 = (_1449.x + _1449.y) + ((_1442.x + _1442.y) + ((_1414.x + _1414.y) + (_1408.x + _1408.y)));
        float _1454 = spvQuadSwap(_1453, 0u);
        float _1455 = _1453 + _1454;
        float _1456 = spvQuadSwap(_1455, 1u);
        uint _1459 = (_594 + 320u) >> 2u;
        uint _1462 = _1459 + 1u;
        uint _1465 = _1459 + 2u;
        uint _1468 = _1459 + 3u;
        half4 _1491 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1459] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1459] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1462] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1462] >> 16u)).x)));
        float2 _1494 = float2(_1491.xy * _629);
        float2 _1500 = float2(_1491.zw * _636);
        half4 _1525 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1465] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1465] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1468] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1468] >> 16u)).x)));
        float2 _1528 = float2(_1525.xy * _665);
        float2 _1535 = float2(_1525.zw * _673);
        float _1539 = (_1535.x + _1535.y) + ((_1528.x + _1528.y) + ((_1500.x + _1500.y) + (_1494.x + _1494.y)));
        float _1540 = spvQuadSwap(_1539, 0u);
        float _1541 = _1539 + _1540;
        float _1542 = spvQuadSwap(_1541, 1u);
        uint _1545 = (_594 + 352u) >> 2u;
        uint _1548 = _1545 + 1u;
        uint _1551 = _1545 + 2u;
        uint _1554 = _1545 + 3u;
        half4 _1577 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1545] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1545] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1548] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1548] >> 16u)).x)));
        float2 _1580 = float2(_1577.xy * _629);
        float2 _1586 = float2(_1577.zw * _636);
        half4 _1611 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1551] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1551] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1554] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1554] >> 16u)).x)));
        float2 _1614 = float2(_1611.xy * _665);
        float2 _1621 = float2(_1611.zw * _673);
        float _1625 = (_1621.x + _1621.y) + ((_1614.x + _1614.y) + ((_1586.x + _1586.y) + (_1580.x + _1580.y)));
        float _1626 = spvQuadSwap(_1625, 0u);
        float _1627 = _1625 + _1626;
        float _1628 = spvQuadSwap(_1627, 1u);
        uint _1631 = (_594 + 384u) >> 2u;
        uint _1634 = _1631 + 1u;
        uint _1637 = _1631 + 2u;
        uint _1640 = _1631 + 3u;
        half4 _1663 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1631] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1631] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1634] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1634] >> 16u)).x)));
        float2 _1666 = float2(_1663.xy * _629);
        float2 _1672 = float2(_1663.zw * _636);
        half4 _1697 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1637] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1637] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1640] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1640] >> 16u)).x)));
        float2 _1700 = float2(_1697.xy * _665);
        float2 _1707 = float2(_1697.zw * _673);
        float _1711 = (_1707.x + _1707.y) + ((_1700.x + _1700.y) + ((_1672.x + _1672.y) + (_1666.x + _1666.y)));
        float _1712 = spvQuadSwap(_1711, 0u);
        float _1713 = _1711 + _1712;
        float _1714 = spvQuadSwap(_1713, 1u);
        uint _1717 = (_594 + 416u) >> 2u;
        uint _1720 = _1717 + 1u;
        uint _1723 = _1717 + 2u;
        uint _1726 = _1717 + 3u;
        half4 _1749 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1717] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1717] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1720] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1720] >> 16u)).x)));
        float2 _1752 = float2(_1749.xy * _629);
        float2 _1758 = float2(_1749.zw * _636);
        half4 _1783 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1723] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1723] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1726] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1726] >> 16u)).x)));
        float2 _1786 = float2(_1783.xy * _665);
        float2 _1793 = float2(_1783.zw * _673);
        float _1797 = (_1793.x + _1793.y) + ((_1786.x + _1786.y) + ((_1758.x + _1758.y) + (_1752.x + _1752.y)));
        float _1798 = spvQuadSwap(_1797, 0u);
        float _1799 = _1797 + _1798;
        float _1800 = spvQuadSwap(_1799, 1u);
        uint _1803 = (_594 + 448u) >> 2u;
        uint _1806 = _1803 + 1u;
        uint _1809 = _1803 + 2u;
        uint _1812 = _1803 + 3u;
        half4 _1835 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1803] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1803] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1806] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1806] >> 16u)).x)));
        float2 _1838 = float2(_1835.xy * _629);
        float2 _1844 = float2(_1835.zw * _636);
        half4 _1869 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1809] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1809] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1812] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1812] >> 16u)).x)));
        float2 _1872 = float2(_1869.xy * _665);
        float2 _1879 = float2(_1869.zw * _673);
        float _1883 = (_1879.x + _1879.y) + ((_1872.x + _1872.y) + ((_1844.x + _1844.y) + (_1838.x + _1838.y)));
        float _1884 = spvQuadSwap(_1883, 0u);
        float _1885 = _1883 + _1884;
        float _1886 = spvQuadSwap(_1885, 1u);
        uint _1889 = (_594 + 480u) >> 2u;
        uint _1892 = _1889 + 1u;
        uint _1895 = _1889 + 2u;
        uint _1898 = _1889 + 3u;
        half4 _1921 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1889] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1889] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1892] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1892] >> 16u)).x)));
        float2 _1924 = float2(_1921.xy * _629);
        float2 _1930 = float2(_1921.zw * _636);
        half4 _1955 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1895] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1895] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1898] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1898] >> 16u)).x)));
        float2 _1958 = float2(_1955.xy * _665);
        float2 _1965 = float2(_1955.zw * _673);
        float _1969 = (_1965.x + _1965.y) + ((_1958.x + _1958.y) + ((_1930.x + _1930.y) + (_1924.x + _1924.y)));
        float _1970 = spvQuadSwap(_1969, 0u);
        float _1971 = _1969 + _1970;
        float _1972 = spvQuadSwap(_1971, 1u);
        if (all(_589 == uint2(0u)))
        {
            int4 _2019 = int4(rint((float4(_681 + _682, _767 + _768, _853 + _854, _939 + _940) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2047 = int4(rint((float4(_1025 + _1026, _1111 + _1112, _1197 + _1198, _1283 + _1284) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2075 = int4(rint((float4(_1369 + _1370, _1455 + _1456, _1541 + _1542, _1627 + _1628) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2103 = int4(rint((float4(_1713 + _1714, _1799 + _1800, _1885 + _1886, _1971 + _1972) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2131 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_165 / uint2(2u));
            uint4 _2137 = uint4(uint(_2131.x), uint(_2131.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2148 = ((((16u * _2137.x) + (61472u * _2137.y)) + _2137.z) + (132902464u * _2137.w)) >> 2u;
            ScratchBuffer._m0[_2148] = (((uint(clamp(_2019.x, -128, 127)) & 255u) | ((uint(clamp(_2019.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2019.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2019.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2148 + 1u] = (((uint(clamp(_2047.x, -128, 127)) & 255u) | ((uint(clamp(_2047.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2047.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2047.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2148 + 2u] = (((uint(clamp(_2075.x, -128, 127)) & 255u) | ((uint(clamp(_2075.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2075.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2075.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2148 + 3u] = (((uint(clamp(_2103.x, -128, 127)) & 255u) | ((uint(clamp(_2103.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2103.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2103.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

