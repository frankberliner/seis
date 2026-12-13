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

kernel void fsr4_model_v07_fp8_no_scale_prepass(device type_RWByteAddressBuffer& ScratchBuffer [[buffer(0)]], device type_ByteAddressBuffer& InitializerBuffer [[buffer(1)]], constant type_MLSR_Optimized_Constants& MLSR_Optimized_Constants [[buffer(2)]], texture2d<half> r_history_color [[texture(0)]], texture2d<float> r_velocity [[texture(1)]], texture2d<float> r_depth [[texture(2)]], texture2d<float> r_input_color [[texture(3)]], texture2d<half> r_recurrent_0 [[texture(4)]], texture2d<float> r_input_exposure [[texture(5)]], texture2d<float> r_auto_exposure_texture [[texture(6)]], texture2d<half, access::write> rw_reprojected_color [[texture(7)]], sampler g_history_sampler [[sampler(0)]], uint3 gl_WorkGroupID [[threadgroup_position_in_grid]], uint3 gl_LocalInvocationID [[thread_position_in_threadgroup]])
{
    do
    {
        uint _175 = gl_LocalInvocationID.x >> 2u;
        uint2 _185 = uint2(((_175 % 8u) << 1u) | (gl_LocalInvocationID.x & 1u), ((_175 / 8u) << 1u) | ((gl_LocalInvocationID.x & 3u) >> 1u));
        uint2 _193 = _185 + uint2(gl_WorkGroupID.x * 16u, gl_WorkGroupID.y * 16u);
        bool _204;
        if (_193.x < MLSR_Optimized_Constants.width)
        {
            _204 = _193.y >= MLSR_Optimized_Constants.height;
        }
        else
        {
            _204 = true;
        }
        if (_204)
        {
            break;
        }
        float _217;
        if (r_input_exposure.read(uint2(uint2(0u)), 0u).x == 0.0)
        {
            _217 = 1.0;
        }
        else
        {
            _217 = r_input_exposure.read(uint2(uint2(0u)), 0u).x;
        }
        float _220 = _217 / MLSR_Optimized_Constants.preExposure;
        float2 _224 = (MLSR_Optimized_Constants.inv_scale * 0.5) - float2(0.5);
        float2 _227 = float2(_193);
        float2 _228 = _227 * MLSR_Optimized_Constants.inv_scale;
        float2 _232 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + _228) + MLSR_Optimized_Constants.jitter;
        int2 _234 = int2(floor(_232));
        int _235 = _234.x;
        int _236 = _235 + 1;
        int _237 = _234.y;
        int _238 = _237 + 1;
        uint _239 = uint(_235);
        uint _240 = uint(_237);
        int2 _251 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
        uint _263 = uint(_236);
        uint _277 = uint(_238);
        float _305 = _232.x;
        float _310 = MLSR_Optimized_Constants.scale.x * abs(float(_235) - _305);
        float _313 = exp((_310 * _310) * (-2.2634675502777099609375));
        float _317 = MLSR_Optimized_Constants.scale.x * abs(float(_236) - _305);
        float _320 = exp((_317 * _317) * (-2.2634675502777099609375));
        float _322 = _232.y;
        float _327 = MLSR_Optimized_Constants.scale.y * abs(float(_237) - _322);
        float _330 = exp((_327 * _327) * (-2.2634675502777099609375));
        float _334 = MLSR_Optimized_Constants.scale.y * abs(float(_238) - _322);
        float _337 = exp((_334 * _334) * (-2.2634675502777099609375));
        float _338 = _313 * _330;
        float _339 = _320 * _330;
        float _340 = _313 * _337;
        float _341 = _320 * _337;
        float _347 = precise::max(precise::max(precise::max(_338, _339), _340), _341);
        float3 _356 = ((((precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_239, _240)), int2(0), _251))), 0u).xyz * _220) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _338) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_263, _240)), int2(0), _251))), 0u).xyz * _220) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _339)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_239, _277)), int2(0), _251))), 0u).xyz * _220) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _340)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_263, _277)), int2(0), _251))), 0u).xyz * _220) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _341)) / float3(((_338 + _339) + _340) + _341);
        float _357 = _356.x;
        float _359 = _356.z;
        float4 _360 = float4(_357, _356.y, _359, _347);
        float _361 = _347 * 0.100000001490116119384765625;
        int2 _365 = int2(rint(_228 + _224));
        float4 _367 = r_depth.read(uint2(uint2(_365)), 0u);
        float _368 = _367.x;
        int2 _373 = int2(rint(((_227 + float2(-1.0)) * MLSR_Optimized_Constants.inv_scale) + _224));
        float4 _375 = r_depth.read(uint2(uint2(_373)), 0u);
        float _376 = _375.x;
        bool _377 = _376 < _368;
        float _378 = _377 ? _376 : _368;
        int2 _385 = int2(rint(((_227 + float2(-1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _224));
        float4 _387 = r_depth.read(uint2(uint2(_385)), 0u);
        float _388 = _387.x;
        bool _389 = _388 < _378;
        float _390 = _389 ? _388 : _378;
        int2 _397 = int2(rint(((_227 + float2(-1.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _224));
        float4 _399 = r_depth.read(uint2(uint2(_397)), 0u);
        float _400 = _399.x;
        bool _401 = _400 < _390;
        float _402 = _401 ? _400 : _390;
        int2 _409 = int2(rint(((_227 + float2(0.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _224));
        float4 _411 = r_depth.read(uint2(uint2(_409)), 0u);
        float _412 = _411.x;
        bool _413 = _412 < _402;
        float _414 = _413 ? _412 : _402;
        int2 _421 = int2(rint(((_227 + float2(0.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _224));
        float4 _423 = r_depth.read(uint2(uint2(_421)), 0u);
        float _424 = _423.x;
        bool _425 = _424 < _414;
        float _426 = _425 ? _424 : _414;
        int2 _433 = int2(rint(((_227 + float2(1.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _224));
        float4 _435 = r_depth.read(uint2(uint2(_433)), 0u);
        float _436 = _435.x;
        bool _437 = _436 < _426;
        float _438 = _437 ? _436 : _426;
        int2 _445 = int2(rint(((_227 + float2(1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _224));
        float4 _447 = r_depth.read(uint2(uint2(_445)), 0u);
        float _448 = _447.x;
        bool _449 = _448 < _438;
        int2 _457 = int2(rint(((_227 + float2(1.0)) * MLSR_Optimized_Constants.inv_scale) + _224));
        float2 _470 = r_velocity.read(uint2(uint2(select(select(select(select(select(select(select(select(_365, _373, bool2(_377)), _385, bool2(_389)), _397, bool2(_401)), _409, bool2(_413)), _421, bool2(_425)), _433, bool2(_437)), _445, bool2(_449)), _457, bool2(r_depth.read(uint2(uint2(_457)), 0u).x < (_449 ? _448 : _438))))), 0u).xy * MLSR_Optimized_Constants.mv_scale;
        float2 _489;
        bool _490;
        do
        {
            bool _480;
            if (!any(isnan(_470)))
            {
                _480 = any(isinf(_470));
            }
            else
            {
                _480 = true;
            }
            bool _486;
            if (!_480)
            {
                _486 = any(_470 > float2(1000000.0));
            }
            else
            {
                _486 = true;
            }
            if (_486)
            {
                _489 = float2(0.0);
                _490 = true;
                break;
            }
            _489 = _470;
            _490 = false;
            break;
        } while(false);
        float3 _513;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _513 = _360.xyz;
        }
        else
        {
            _513 = float3(0.0);
        }
        bool _523;
        if (!_490)
        {
            _523 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _523 = false;
        }
        float4 _711;
        float3 _712;
        if (_523)
        {
            float2 _527 = _227 + (float2((abs(_489.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _489.x, (abs(_489.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _489.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _528 = _527 + float2(0.5);
            float _532 = _527.x;
            bool _539;
            if (0.0 <= _532)
            {
                _539 = _532 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _539 = false;
            }
            bool _544;
            if (_539)
            {
                _544 = 0.0 <= _527.y;
            }
            else
            {
                _544 = false;
            }
            bool _551;
            if (_544)
            {
                _551 = _527.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _551 = false;
            }
            float4 _684;
            float3 _685;
            if (_551)
            {
                float2 _554 = floor(_527);
                float2 _555 = _554 + float2(0.5);
                float2 _556 = _528 - _555;
                float2 _557 = _556 * 0.5;
                float2 _561 = _556 * (float2(-0.5) + (_556 * (float2(1.0) - _557)));
                float2 _562 = _556 * _556;
                float2 _563 = _556 * 1.5;
                float2 _570 = _556 * (float2(0.5) + (_556 * (float2(2.0) - _563)));
                float2 _572 = _562 * (float2(-0.5) + _557);
                float2 _573 = (float2(1.0) + (_562 * (float2(-2.5) + _563))) + _570;
                float2 _578 = (_554 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _579 = (_554 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _580 = (_555 + (_570 / _573)) / MLSR_Optimized_Constants.tex_size;
                float _583 = _578.x;
                float _584 = _578.y;
                float _589 = _561.x;
                float _591 = _561.y;
                float _601 = _573.x;
                float _607 = _579.x;
                float _613 = _572.x;
                float _626 = _573.y;
                float _650 = _579.y;
                float _657 = _572.y;
                float3 _678 = (((((((((float3(r_history_color.sample(g_history_sampler, _578, level(0.0)).xyz) * _589) * _591) + ((float3(r_history_color.sample(g_history_sampler, float2(_580.x, _584), level(0.0)).xyz) * _601) * _591)) + ((float3(r_history_color.sample(g_history_sampler, float2(_607, _584), level(0.0)).xyz) * _613) * _591)) + ((float3(r_history_color.sample(g_history_sampler, float2(_583, _580.y), level(0.0)).xyz) * _589) * _626)) + ((float3(r_history_color.sample(g_history_sampler, _580, level(0.0)).xyz) * _601) * _626)) + ((float3(r_history_color.sample(g_history_sampler, float2(_607, _580.y), level(0.0)).xyz) * _613) * _626)) + ((float3(r_history_color.sample(g_history_sampler, float2(_583, _650), level(0.0)).xyz) * _589) * _657)) + ((float3(r_history_color.sample(g_history_sampler, float2(_580.x, _650), level(0.0)).xyz) * _601) * _657)) + ((float3(r_history_color.sample(g_history_sampler, _579, level(0.0)).xyz) * _613) * _657);
                _684 = float4(r_recurrent_0.sample(g_history_sampler, (_528 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _685 = _678;
            }
            else
            {
                _684 = float4(0.0);
                _685 = _513;
            }
            _711 = _684;
            _712 = (_360.xyz * _361) + (precise::max(log(float3(1.0) + (((precise::max((exp(precise::max(_685, float3(0.0)) * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0)) / float3(r_auto_exposure_texture.read(uint2(uint2(1u, 0u)), 0u).x / MLSR_Optimized_Constants.previous_preExposure)) * _220) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * (1.0 - _361));
        }
        else
        {
            _711 = float4(0.0);
            _712 = _513;
        }
        rw_reprojected_color.write(half3(_712).xyzz, uint2(_193));
        float _719 = ((_357 * 0.2125999927520751953125) + (_356.y * 0.715200006961822509765625)) + (_359 * 0.072200000286102294921875);
        float _729 = ((_712.x * 0.2125999927520751953125) + (_712.y * 0.715200006961822509765625)) + (_712.z * 0.072200000286102294921875);
        half4 _752 = half4((half(2.0) * half(_719)) - half(1.0), (half(2.0) * half(_729)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_359 - _719) - (_712.z - _729)), 2.0) + powr(0.635001242160797119140625 * ((_357 - _719) - (_712.x - _729)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_711.x)) - half(1.0));
        half4 _765 = half4((half(2.0) * half(_711.y)) - half(1.0), (half(2.0) * half(_711.z)) - half(1.0), (half(2.0) * half(_711.w)) - half(1.0), half(0.0));
        uint2 _766 = _185 % uint2(2u);
        uint _771 = (16u * _766.x) + (512u * _766.y);
        uint _772 = _771 >> 2u;
        uint _775 = _772 + 1u;
        uint _778 = _772 + 2u;
        uint _781 = _772 + 3u;
        half4 _804 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_772] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_772] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_775] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_775] >> 16u)).x)));
        half2 _806 = _752.xy;
        float2 _808 = float2(_804.xy * _806);
        half2 _813 = _752.zw;
        float2 _815 = float2(_804.zw * _813);
        half4 _840 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_778] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_778] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_781] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_781] >> 16u)).x)));
        half2 _842 = _765.xy;
        float2 _844 = float2(_840.xy * _842);
        half2 _850 = _765.zw;
        float2 _852 = float2(_840.zw * _850);
        float _856 = (_852.x + _852.y) + ((_844.x + _844.y) + ((_815.x + _815.y) + (_808.x + _808.y)));
        float _857 = spvQuadSwap(_856, 0u);
        float _858 = _856 + _857;
        float _859 = spvQuadSwap(_858, 1u);
        uint _862 = (_771 + 32u) >> 2u;
        uint _865 = _862 + 1u;
        uint _868 = _862 + 2u;
        uint _871 = _862 + 3u;
        half4 _894 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_862] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_862] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_865] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_865] >> 16u)).x)));
        float2 _897 = float2(_894.xy * _806);
        float2 _903 = float2(_894.zw * _813);
        half4 _928 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_868] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_868] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_871] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_871] >> 16u)).x)));
        float2 _931 = float2(_928.xy * _842);
        float2 _938 = float2(_928.zw * _850);
        float _942 = (_938.x + _938.y) + ((_931.x + _931.y) + ((_903.x + _903.y) + (_897.x + _897.y)));
        float _943 = spvQuadSwap(_942, 0u);
        float _944 = _942 + _943;
        float _945 = spvQuadSwap(_944, 1u);
        uint _948 = (_771 + 64u) >> 2u;
        uint _951 = _948 + 1u;
        uint _954 = _948 + 2u;
        uint _957 = _948 + 3u;
        half4 _980 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_948] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_948] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_951] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_951] >> 16u)).x)));
        float2 _983 = float2(_980.xy * _806);
        float2 _989 = float2(_980.zw * _813);
        half4 _1014 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_954] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_954] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_957] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_957] >> 16u)).x)));
        float2 _1017 = float2(_1014.xy * _842);
        float2 _1024 = float2(_1014.zw * _850);
        float _1028 = (_1024.x + _1024.y) + ((_1017.x + _1017.y) + ((_989.x + _989.y) + (_983.x + _983.y)));
        float _1029 = spvQuadSwap(_1028, 0u);
        float _1030 = _1028 + _1029;
        float _1031 = spvQuadSwap(_1030, 1u);
        uint _1034 = (_771 + 96u) >> 2u;
        uint _1037 = _1034 + 1u;
        uint _1040 = _1034 + 2u;
        uint _1043 = _1034 + 3u;
        half4 _1066 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1034] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1034] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1037] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1037] >> 16u)).x)));
        float2 _1069 = float2(_1066.xy * _806);
        float2 _1075 = float2(_1066.zw * _813);
        half4 _1100 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1040] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1040] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1043] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1043] >> 16u)).x)));
        float2 _1103 = float2(_1100.xy * _842);
        float2 _1110 = float2(_1100.zw * _850);
        float _1114 = (_1110.x + _1110.y) + ((_1103.x + _1103.y) + ((_1075.x + _1075.y) + (_1069.x + _1069.y)));
        float _1115 = spvQuadSwap(_1114, 0u);
        float _1116 = _1114 + _1115;
        float _1117 = spvQuadSwap(_1116, 1u);
        uint _1120 = (_771 + 128u) >> 2u;
        uint _1123 = _1120 + 1u;
        uint _1126 = _1120 + 2u;
        uint _1129 = _1120 + 3u;
        half4 _1152 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1120] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1120] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1123] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1123] >> 16u)).x)));
        float2 _1155 = float2(_1152.xy * _806);
        float2 _1161 = float2(_1152.zw * _813);
        half4 _1186 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1126] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1126] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1129] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1129] >> 16u)).x)));
        float2 _1189 = float2(_1186.xy * _842);
        float2 _1196 = float2(_1186.zw * _850);
        float _1200 = (_1196.x + _1196.y) + ((_1189.x + _1189.y) + ((_1161.x + _1161.y) + (_1155.x + _1155.y)));
        float _1201 = spvQuadSwap(_1200, 0u);
        float _1202 = _1200 + _1201;
        float _1203 = spvQuadSwap(_1202, 1u);
        uint _1206 = (_771 + 160u) >> 2u;
        uint _1209 = _1206 + 1u;
        uint _1212 = _1206 + 2u;
        uint _1215 = _1206 + 3u;
        half4 _1238 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1206] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1206] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1209] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1209] >> 16u)).x)));
        float2 _1241 = float2(_1238.xy * _806);
        float2 _1247 = float2(_1238.zw * _813);
        half4 _1272 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1212] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1212] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1215] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1215] >> 16u)).x)));
        float2 _1275 = float2(_1272.xy * _842);
        float2 _1282 = float2(_1272.zw * _850);
        float _1286 = (_1282.x + _1282.y) + ((_1275.x + _1275.y) + ((_1247.x + _1247.y) + (_1241.x + _1241.y)));
        float _1287 = spvQuadSwap(_1286, 0u);
        float _1288 = _1286 + _1287;
        float _1289 = spvQuadSwap(_1288, 1u);
        uint _1292 = (_771 + 192u) >> 2u;
        uint _1295 = _1292 + 1u;
        uint _1298 = _1292 + 2u;
        uint _1301 = _1292 + 3u;
        half4 _1324 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1292] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1292] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1295] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1295] >> 16u)).x)));
        float2 _1327 = float2(_1324.xy * _806);
        float2 _1333 = float2(_1324.zw * _813);
        half4 _1358 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1298] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1298] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1301] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1301] >> 16u)).x)));
        float2 _1361 = float2(_1358.xy * _842);
        float2 _1368 = float2(_1358.zw * _850);
        float _1372 = (_1368.x + _1368.y) + ((_1361.x + _1361.y) + ((_1333.x + _1333.y) + (_1327.x + _1327.y)));
        float _1373 = spvQuadSwap(_1372, 0u);
        float _1374 = _1372 + _1373;
        float _1375 = spvQuadSwap(_1374, 1u);
        uint _1378 = (_771 + 224u) >> 2u;
        uint _1381 = _1378 + 1u;
        uint _1384 = _1378 + 2u;
        uint _1387 = _1378 + 3u;
        half4 _1410 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1378] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1378] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1381] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1381] >> 16u)).x)));
        float2 _1413 = float2(_1410.xy * _806);
        float2 _1419 = float2(_1410.zw * _813);
        half4 _1444 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1384] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1384] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1387] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1387] >> 16u)).x)));
        float2 _1447 = float2(_1444.xy * _842);
        float2 _1454 = float2(_1444.zw * _850);
        float _1458 = (_1454.x + _1454.y) + ((_1447.x + _1447.y) + ((_1419.x + _1419.y) + (_1413.x + _1413.y)));
        float _1459 = spvQuadSwap(_1458, 0u);
        float _1460 = _1458 + _1459;
        float _1461 = spvQuadSwap(_1460, 1u);
        uint _1464 = (_771 + 256u) >> 2u;
        uint _1467 = _1464 + 1u;
        uint _1470 = _1464 + 2u;
        uint _1473 = _1464 + 3u;
        half4 _1496 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1464] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1464] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1467] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1467] >> 16u)).x)));
        float2 _1499 = float2(_1496.xy * _806);
        float2 _1505 = float2(_1496.zw * _813);
        half4 _1530 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1470] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1470] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1473] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1473] >> 16u)).x)));
        float2 _1533 = float2(_1530.xy * _842);
        float2 _1540 = float2(_1530.zw * _850);
        float _1544 = (_1540.x + _1540.y) + ((_1533.x + _1533.y) + ((_1505.x + _1505.y) + (_1499.x + _1499.y)));
        float _1545 = spvQuadSwap(_1544, 0u);
        float _1546 = _1544 + _1545;
        float _1547 = spvQuadSwap(_1546, 1u);
        uint _1550 = (_771 + 288u) >> 2u;
        uint _1553 = _1550 + 1u;
        uint _1556 = _1550 + 2u;
        uint _1559 = _1550 + 3u;
        half4 _1582 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1550] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1550] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1553] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1553] >> 16u)).x)));
        float2 _1585 = float2(_1582.xy * _806);
        float2 _1591 = float2(_1582.zw * _813);
        half4 _1616 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1556] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1556] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1559] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1559] >> 16u)).x)));
        float2 _1619 = float2(_1616.xy * _842);
        float2 _1626 = float2(_1616.zw * _850);
        float _1630 = (_1626.x + _1626.y) + ((_1619.x + _1619.y) + ((_1591.x + _1591.y) + (_1585.x + _1585.y)));
        float _1631 = spvQuadSwap(_1630, 0u);
        float _1632 = _1630 + _1631;
        float _1633 = spvQuadSwap(_1632, 1u);
        uint _1636 = (_771 + 320u) >> 2u;
        uint _1639 = _1636 + 1u;
        uint _1642 = _1636 + 2u;
        uint _1645 = _1636 + 3u;
        half4 _1668 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1636] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1636] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1639] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1639] >> 16u)).x)));
        float2 _1671 = float2(_1668.xy * _806);
        float2 _1677 = float2(_1668.zw * _813);
        half4 _1702 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1642] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1642] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1645] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1645] >> 16u)).x)));
        float2 _1705 = float2(_1702.xy * _842);
        float2 _1712 = float2(_1702.zw * _850);
        float _1716 = (_1712.x + _1712.y) + ((_1705.x + _1705.y) + ((_1677.x + _1677.y) + (_1671.x + _1671.y)));
        float _1717 = spvQuadSwap(_1716, 0u);
        float _1718 = _1716 + _1717;
        float _1719 = spvQuadSwap(_1718, 1u);
        uint _1722 = (_771 + 352u) >> 2u;
        uint _1725 = _1722 + 1u;
        uint _1728 = _1722 + 2u;
        uint _1731 = _1722 + 3u;
        half4 _1754 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1722] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1722] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1725] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1725] >> 16u)).x)));
        float2 _1757 = float2(_1754.xy * _806);
        float2 _1763 = float2(_1754.zw * _813);
        half4 _1788 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1728] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1728] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1731] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1731] >> 16u)).x)));
        float2 _1791 = float2(_1788.xy * _842);
        float2 _1798 = float2(_1788.zw * _850);
        float _1802 = (_1798.x + _1798.y) + ((_1791.x + _1791.y) + ((_1763.x + _1763.y) + (_1757.x + _1757.y)));
        float _1803 = spvQuadSwap(_1802, 0u);
        float _1804 = _1802 + _1803;
        float _1805 = spvQuadSwap(_1804, 1u);
        uint _1808 = (_771 + 384u) >> 2u;
        uint _1811 = _1808 + 1u;
        uint _1814 = _1808 + 2u;
        uint _1817 = _1808 + 3u;
        half4 _1840 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1808] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1808] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1811] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1811] >> 16u)).x)));
        float2 _1843 = float2(_1840.xy * _806);
        float2 _1849 = float2(_1840.zw * _813);
        half4 _1874 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1814] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1814] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1817] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1817] >> 16u)).x)));
        float2 _1877 = float2(_1874.xy * _842);
        float2 _1884 = float2(_1874.zw * _850);
        float _1888 = (_1884.x + _1884.y) + ((_1877.x + _1877.y) + ((_1849.x + _1849.y) + (_1843.x + _1843.y)));
        float _1889 = spvQuadSwap(_1888, 0u);
        float _1890 = _1888 + _1889;
        float _1891 = spvQuadSwap(_1890, 1u);
        uint _1894 = (_771 + 416u) >> 2u;
        uint _1897 = _1894 + 1u;
        uint _1900 = _1894 + 2u;
        uint _1903 = _1894 + 3u;
        half4 _1926 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1894] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1894] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1897] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1897] >> 16u)).x)));
        float2 _1929 = float2(_1926.xy * _806);
        float2 _1935 = float2(_1926.zw * _813);
        half4 _1960 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1900] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1900] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1903] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1903] >> 16u)).x)));
        float2 _1963 = float2(_1960.xy * _842);
        float2 _1970 = float2(_1960.zw * _850);
        float _1974 = (_1970.x + _1970.y) + ((_1963.x + _1963.y) + ((_1935.x + _1935.y) + (_1929.x + _1929.y)));
        float _1975 = spvQuadSwap(_1974, 0u);
        float _1976 = _1974 + _1975;
        float _1977 = spvQuadSwap(_1976, 1u);
        uint _1980 = (_771 + 448u) >> 2u;
        uint _1983 = _1980 + 1u;
        uint _1986 = _1980 + 2u;
        uint _1989 = _1980 + 3u;
        half4 _2012 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1980] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1980] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1983] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1983] >> 16u)).x)));
        float2 _2015 = float2(_2012.xy * _806);
        float2 _2021 = float2(_2012.zw * _813);
        half4 _2046 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1986] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1986] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1989] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1989] >> 16u)).x)));
        float2 _2049 = float2(_2046.xy * _842);
        float2 _2056 = float2(_2046.zw * _850);
        float _2060 = (_2056.x + _2056.y) + ((_2049.x + _2049.y) + ((_2021.x + _2021.y) + (_2015.x + _2015.y)));
        float _2061 = spvQuadSwap(_2060, 0u);
        float _2062 = _2060 + _2061;
        float _2063 = spvQuadSwap(_2062, 1u);
        uint _2066 = (_771 + 480u) >> 2u;
        uint _2069 = _2066 + 1u;
        uint _2072 = _2066 + 2u;
        uint _2075 = _2066 + 3u;
        half4 _2098 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2066] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2066] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2069] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2069] >> 16u)).x)));
        float2 _2101 = float2(_2098.xy * _806);
        float2 _2107 = float2(_2098.zw * _813);
        half4 _2132 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2072] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2072] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2075] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2075] >> 16u)).x)));
        float2 _2135 = float2(_2132.xy * _842);
        float2 _2142 = float2(_2132.zw * _850);
        float _2146 = (_2142.x + _2142.y) + ((_2135.x + _2135.y) + ((_2107.x + _2107.y) + (_2101.x + _2101.y)));
        float _2147 = spvQuadSwap(_2146, 0u);
        float _2148 = _2146 + _2147;
        float _2149 = spvQuadSwap(_2148, 1u);
        if (all(_766 == uint2(0u)))
        {
            int4 _2196 = int4(rint((float4(_858 + _859, _944 + _945, _1030 + _1031, _1116 + _1117) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2224 = int4(rint((float4(_1202 + _1203, _1288 + _1289, _1374 + _1375, _1460 + _1461) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2252 = int4(rint((float4(_1546 + _1547, _1632 + _1633, _1718 + _1719, _1804 + _1805) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2280 = int4(rint((float4(_1890 + _1891, _1976 + _1977, _2062 + _2063, _2148 + _2149) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2308 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_185 / uint2(2u));
            uint4 _2314 = uint4(uint(_2308.x), uint(_2308.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2325 = ((((16u * _2314.x) + (61472u * _2314.y)) + _2314.z) + (132902464u * _2314.w)) >> 2u;
            ScratchBuffer._m0[_2325] = (((uint(clamp(_2196.x, -128, 127)) & 255u) | ((uint(clamp(_2196.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2196.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2196.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2325 + 1u] = (((uint(clamp(_2224.x, -128, 127)) & 255u) | ((uint(clamp(_2224.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2224.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2224.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2325 + 2u] = (((uint(clamp(_2252.x, -128, 127)) & 255u) | ((uint(clamp(_2252.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2252.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2252.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2325 + 3u] = (((uint(clamp(_2280.x, -128, 127)) & 255u) | ((uint(clamp(_2280.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2280.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2280.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

