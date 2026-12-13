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
        uint _176 = gl_LocalInvocationID.x >> 2u;
        uint2 _186 = uint2(((_176 % 8u) << 1u) | (gl_LocalInvocationID.x & 1u), ((_176 / 8u) << 1u) | ((gl_LocalInvocationID.x & 3u) >> 1u));
        uint2 _194 = _186 + uint2(gl_WorkGroupID.x * 16u, gl_WorkGroupID.y * 16u);
        bool _205;
        if (_194.x < MLSR_Optimized_Constants.width)
        {
            _205 = _194.y >= MLSR_Optimized_Constants.height;
        }
        else
        {
            _205 = true;
        }
        if (_205)
        {
            break;
        }
        float _218;
        if (r_input_exposure.read(uint2(uint2(0u)), 0u).x == 0.0)
        {
            _218 = 1.0;
        }
        else
        {
            _218 = r_input_exposure.read(uint2(uint2(0u)), 0u).x;
        }
        float _221 = _218 / MLSR_Optimized_Constants.preExposure;
        float2 _225 = (MLSR_Optimized_Constants.inv_scale * 0.5) - float2(0.5);
        float2 _228 = float2(_194);
        float2 _229 = _228 * MLSR_Optimized_Constants.inv_scale;
        float2 _233 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + _229) + MLSR_Optimized_Constants.jitter;
        int2 _235 = int2(floor(_233));
        int _236 = _235.x;
        int _237 = _236 + 1;
        int _238 = _235.y;
        int _239 = _238 + 1;
        uint _240 = uint(_236);
        uint _241 = uint(_238);
        int2 _252 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
        uint _264 = uint(_237);
        uint _278 = uint(_239);
        float _306 = _233.x;
        float _311 = MLSR_Optimized_Constants.scale.x * abs(float(_236) - _306);
        float _314 = exp((_311 * _311) * (-2.2634675502777099609375));
        float _318 = MLSR_Optimized_Constants.scale.x * abs(float(_237) - _306);
        float _321 = exp((_318 * _318) * (-2.2634675502777099609375));
        float _323 = _233.y;
        float _328 = MLSR_Optimized_Constants.scale.y * abs(float(_238) - _323);
        float _331 = exp((_328 * _328) * (-2.2634675502777099609375));
        float _335 = MLSR_Optimized_Constants.scale.y * abs(float(_239) - _323);
        float _338 = exp((_335 * _335) * (-2.2634675502777099609375));
        float _339 = _314 * _331;
        float _340 = _321 * _331;
        float _341 = _314 * _338;
        float _342 = _321 * _338;
        float _348 = precise::max(precise::max(precise::max(_339, _340), _341), _342);
        float3 _357 = ((((precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_240, _241)), int2(0), _252))), 0u).xyz * _221) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _339) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_264, _241)), int2(0), _252))), 0u).xyz * _221) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _340)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_240, _278)), int2(0), _252))), 0u).xyz * _221) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _341)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_264, _278)), int2(0), _252))), 0u).xyz * _221) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _342)) / float3(((_339 + _340) + _341) + _342);
        float _358 = _357.x;
        float _360 = _357.z;
        float4 _361 = float4(_358, _357.y, _360, _348);
        float _362 = _348 * 0.100000001490116119384765625;
        int2 _366 = int2(rint(_229 + _225));
        float4 _368 = r_depth.read(uint2(uint2(_366)), 0u);
        float _369 = _368.x;
        int2 _374 = int2(rint(((_228 + float2(-1.0)) * MLSR_Optimized_Constants.inv_scale) + _225));
        float4 _376 = r_depth.read(uint2(uint2(_374)), 0u);
        float _377 = _376.x;
        bool _378 = _377 < _369;
        float _379 = _378 ? _377 : _369;
        int2 _386 = int2(rint(((_228 + float2(-1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _225));
        float4 _388 = r_depth.read(uint2(uint2(_386)), 0u);
        float _389 = _388.x;
        bool _390 = _389 < _379;
        float _391 = _390 ? _389 : _379;
        int2 _398 = int2(rint(((_228 + float2(-1.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _225));
        float4 _400 = r_depth.read(uint2(uint2(_398)), 0u);
        float _401 = _400.x;
        bool _402 = _401 < _391;
        float _403 = _402 ? _401 : _391;
        int2 _410 = int2(rint(((_228 + float2(0.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _225));
        float4 _412 = r_depth.read(uint2(uint2(_410)), 0u);
        float _413 = _412.x;
        bool _414 = _413 < _403;
        float _415 = _414 ? _413 : _403;
        int2 _422 = int2(rint(((_228 + float2(0.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _225));
        float4 _424 = r_depth.read(uint2(uint2(_422)), 0u);
        float _425 = _424.x;
        bool _426 = _425 < _415;
        float _427 = _426 ? _425 : _415;
        int2 _434 = int2(rint(((_228 + float2(1.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _225));
        float4 _436 = r_depth.read(uint2(uint2(_434)), 0u);
        float _437 = _436.x;
        bool _438 = _437 < _427;
        float _439 = _438 ? _437 : _427;
        int2 _446 = int2(rint(((_228 + float2(1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _225));
        float4 _448 = r_depth.read(uint2(uint2(_446)), 0u);
        float _449 = _448.x;
        bool _450 = _449 < _439;
        int2 _458 = int2(rint(((_228 + float2(1.0)) * MLSR_Optimized_Constants.inv_scale) + _225));
        float2 _474 = (r_velocity.read(uint2(uint2(select(select(select(select(select(select(select(select(_366, _374, bool2(_378)), _386, bool2(_390)), _398, bool2(_402)), _410, bool2(_414)), _422, bool2(_426)), _434, bool2(_438)), _446, bool2(_450)), _458, bool2(r_depth.read(uint2(uint2(_458)), 0u).x < (_450 ? _449 : _439))))), 0u).xy * MLSR_Optimized_Constants.mv_scale) - MLSR_Optimized_Constants.fMotionVectorJitterCancellation;
        float2 _493;
        bool _494;
        do
        {
            bool _484;
            if (!any(isnan(_474)))
            {
                _484 = any(isinf(_474));
            }
            else
            {
                _484 = true;
            }
            bool _490;
            if (!_484)
            {
                _490 = any(_474 > float2(1000000.0));
            }
            else
            {
                _490 = true;
            }
            if (_490)
            {
                _493 = float2(0.0);
                _494 = true;
                break;
            }
            _493 = _474;
            _494 = false;
            break;
        } while(false);
        float3 _517;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _517 = _361.xyz;
        }
        else
        {
            _517 = float3(0.0);
        }
        bool _527;
        if (!_494)
        {
            _527 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _527 = false;
        }
        float4 _715;
        float3 _716;
        if (_527)
        {
            float2 _531 = _228 + (float2((abs(_493.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _493.x, (abs(_493.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _493.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _532 = _531 + float2(0.5);
            float _536 = _531.x;
            bool _543;
            if (0.0 <= _536)
            {
                _543 = _536 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _543 = false;
            }
            bool _548;
            if (_543)
            {
                _548 = 0.0 <= _531.y;
            }
            else
            {
                _548 = false;
            }
            bool _555;
            if (_548)
            {
                _555 = _531.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _555 = false;
            }
            float4 _688;
            float3 _689;
            if (_555)
            {
                float2 _558 = floor(_531);
                float2 _559 = _558 + float2(0.5);
                float2 _560 = _532 - _559;
                float2 _561 = _560 * 0.5;
                float2 _565 = _560 * (float2(-0.5) + (_560 * (float2(1.0) - _561)));
                float2 _566 = _560 * _560;
                float2 _567 = _560 * 1.5;
                float2 _574 = _560 * (float2(0.5) + (_560 * (float2(2.0) - _567)));
                float2 _576 = _566 * (float2(-0.5) + _561);
                float2 _577 = (float2(1.0) + (_566 * (float2(-2.5) + _567))) + _574;
                float2 _582 = (_558 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _583 = (_558 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _584 = (_559 + (_574 / _577)) / MLSR_Optimized_Constants.tex_size;
                float _587 = _582.x;
                float _588 = _582.y;
                float _593 = _565.x;
                float _595 = _565.y;
                float _605 = _577.x;
                float _611 = _583.x;
                float _617 = _576.x;
                float _630 = _577.y;
                float _654 = _583.y;
                float _661 = _576.y;
                float3 _682 = (((((((((float3(r_history_color.sample(g_history_sampler, _582, level(0.0)).xyz) * _593) * _595) + ((float3(r_history_color.sample(g_history_sampler, float2(_584.x, _588), level(0.0)).xyz) * _605) * _595)) + ((float3(r_history_color.sample(g_history_sampler, float2(_611, _588), level(0.0)).xyz) * _617) * _595)) + ((float3(r_history_color.sample(g_history_sampler, float2(_587, _584.y), level(0.0)).xyz) * _593) * _630)) + ((float3(r_history_color.sample(g_history_sampler, _584, level(0.0)).xyz) * _605) * _630)) + ((float3(r_history_color.sample(g_history_sampler, float2(_611, _584.y), level(0.0)).xyz) * _617) * _630)) + ((float3(r_history_color.sample(g_history_sampler, float2(_587, _654), level(0.0)).xyz) * _593) * _661)) + ((float3(r_history_color.sample(g_history_sampler, float2(_584.x, _654), level(0.0)).xyz) * _605) * _661)) + ((float3(r_history_color.sample(g_history_sampler, _583, level(0.0)).xyz) * _617) * _661);
                _688 = float4(r_recurrent_0.sample(g_history_sampler, (_532 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _689 = _682;
            }
            else
            {
                _688 = float4(0.0);
                _689 = _517;
            }
            _715 = _688;
            _716 = (_361.xyz * _362) + (precise::max(log(float3(1.0) + (((precise::max((exp(precise::max(_689, float3(0.0)) * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0)) / float3(r_auto_exposure_texture.read(uint2(uint2(1u, 0u)), 0u).x / MLSR_Optimized_Constants.previous_preExposure)) * _221) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * (1.0 - _362));
        }
        else
        {
            _715 = float4(0.0);
            _716 = _517;
        }
        rw_reprojected_color.write(half3(_716).xyzz, uint2(_194));
        float _723 = ((_358 * 0.2125999927520751953125) + (_357.y * 0.715200006961822509765625)) + (_360 * 0.072200000286102294921875);
        float _733 = ((_716.x * 0.2125999927520751953125) + (_716.y * 0.715200006961822509765625)) + (_716.z * 0.072200000286102294921875);
        half4 _756 = half4((half(2.0) * half(_723)) - half(1.0), (half(2.0) * half(_733)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_360 - _723) - (_716.z - _733)), 2.0) + powr(0.635001242160797119140625 * ((_358 - _723) - (_716.x - _733)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_715.x)) - half(1.0));
        half4 _769 = half4((half(2.0) * half(_715.y)) - half(1.0), (half(2.0) * half(_715.z)) - half(1.0), (half(2.0) * half(_715.w)) - half(1.0), half(0.0));
        uint2 _770 = _186 % uint2(2u);
        uint _775 = (16u * _770.x) + (512u * _770.y);
        uint _776 = _775 >> 2u;
        uint _779 = _776 + 1u;
        uint _782 = _776 + 2u;
        uint _785 = _776 + 3u;
        half4 _808 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_776] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_776] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_779] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_779] >> 16u)).x)));
        half2 _810 = _756.xy;
        float2 _812 = float2(_808.xy * _810);
        half2 _817 = _756.zw;
        float2 _819 = float2(_808.zw * _817);
        half4 _844 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_782] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_782] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_785] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_785] >> 16u)).x)));
        half2 _846 = _769.xy;
        float2 _848 = float2(_844.xy * _846);
        half2 _854 = _769.zw;
        float2 _856 = float2(_844.zw * _854);
        float _860 = (_856.x + _856.y) + ((_848.x + _848.y) + ((_819.x + _819.y) + (_812.x + _812.y)));
        float _861 = spvQuadSwap(_860, 0u);
        float _862 = _860 + _861;
        float _863 = spvQuadSwap(_862, 1u);
        uint _866 = (_775 + 32u) >> 2u;
        uint _869 = _866 + 1u;
        uint _872 = _866 + 2u;
        uint _875 = _866 + 3u;
        half4 _898 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_866] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_866] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_869] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_869] >> 16u)).x)));
        float2 _901 = float2(_898.xy * _810);
        float2 _907 = float2(_898.zw * _817);
        half4 _932 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_872] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_872] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_875] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_875] >> 16u)).x)));
        float2 _935 = float2(_932.xy * _846);
        float2 _942 = float2(_932.zw * _854);
        float _946 = (_942.x + _942.y) + ((_935.x + _935.y) + ((_907.x + _907.y) + (_901.x + _901.y)));
        float _947 = spvQuadSwap(_946, 0u);
        float _948 = _946 + _947;
        float _949 = spvQuadSwap(_948, 1u);
        uint _952 = (_775 + 64u) >> 2u;
        uint _955 = _952 + 1u;
        uint _958 = _952 + 2u;
        uint _961 = _952 + 3u;
        half4 _984 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_952] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_952] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_955] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_955] >> 16u)).x)));
        float2 _987 = float2(_984.xy * _810);
        float2 _993 = float2(_984.zw * _817);
        half4 _1018 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_958] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_958] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_961] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_961] >> 16u)).x)));
        float2 _1021 = float2(_1018.xy * _846);
        float2 _1028 = float2(_1018.zw * _854);
        float _1032 = (_1028.x + _1028.y) + ((_1021.x + _1021.y) + ((_993.x + _993.y) + (_987.x + _987.y)));
        float _1033 = spvQuadSwap(_1032, 0u);
        float _1034 = _1032 + _1033;
        float _1035 = spvQuadSwap(_1034, 1u);
        uint _1038 = (_775 + 96u) >> 2u;
        uint _1041 = _1038 + 1u;
        uint _1044 = _1038 + 2u;
        uint _1047 = _1038 + 3u;
        half4 _1070 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1038] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1038] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1041] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1041] >> 16u)).x)));
        float2 _1073 = float2(_1070.xy * _810);
        float2 _1079 = float2(_1070.zw * _817);
        half4 _1104 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1044] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1044] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1047] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1047] >> 16u)).x)));
        float2 _1107 = float2(_1104.xy * _846);
        float2 _1114 = float2(_1104.zw * _854);
        float _1118 = (_1114.x + _1114.y) + ((_1107.x + _1107.y) + ((_1079.x + _1079.y) + (_1073.x + _1073.y)));
        float _1119 = spvQuadSwap(_1118, 0u);
        float _1120 = _1118 + _1119;
        float _1121 = spvQuadSwap(_1120, 1u);
        uint _1124 = (_775 + 128u) >> 2u;
        uint _1127 = _1124 + 1u;
        uint _1130 = _1124 + 2u;
        uint _1133 = _1124 + 3u;
        half4 _1156 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1124] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1124] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1127] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1127] >> 16u)).x)));
        float2 _1159 = float2(_1156.xy * _810);
        float2 _1165 = float2(_1156.zw * _817);
        half4 _1190 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1130] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1130] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1133] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1133] >> 16u)).x)));
        float2 _1193 = float2(_1190.xy * _846);
        float2 _1200 = float2(_1190.zw * _854);
        float _1204 = (_1200.x + _1200.y) + ((_1193.x + _1193.y) + ((_1165.x + _1165.y) + (_1159.x + _1159.y)));
        float _1205 = spvQuadSwap(_1204, 0u);
        float _1206 = _1204 + _1205;
        float _1207 = spvQuadSwap(_1206, 1u);
        uint _1210 = (_775 + 160u) >> 2u;
        uint _1213 = _1210 + 1u;
        uint _1216 = _1210 + 2u;
        uint _1219 = _1210 + 3u;
        half4 _1242 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1210] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1210] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1213] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1213] >> 16u)).x)));
        float2 _1245 = float2(_1242.xy * _810);
        float2 _1251 = float2(_1242.zw * _817);
        half4 _1276 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1216] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1216] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1219] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1219] >> 16u)).x)));
        float2 _1279 = float2(_1276.xy * _846);
        float2 _1286 = float2(_1276.zw * _854);
        float _1290 = (_1286.x + _1286.y) + ((_1279.x + _1279.y) + ((_1251.x + _1251.y) + (_1245.x + _1245.y)));
        float _1291 = spvQuadSwap(_1290, 0u);
        float _1292 = _1290 + _1291;
        float _1293 = spvQuadSwap(_1292, 1u);
        uint _1296 = (_775 + 192u) >> 2u;
        uint _1299 = _1296 + 1u;
        uint _1302 = _1296 + 2u;
        uint _1305 = _1296 + 3u;
        half4 _1328 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1296] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1296] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1299] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1299] >> 16u)).x)));
        float2 _1331 = float2(_1328.xy * _810);
        float2 _1337 = float2(_1328.zw * _817);
        half4 _1362 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1302] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1302] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1305] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1305] >> 16u)).x)));
        float2 _1365 = float2(_1362.xy * _846);
        float2 _1372 = float2(_1362.zw * _854);
        float _1376 = (_1372.x + _1372.y) + ((_1365.x + _1365.y) + ((_1337.x + _1337.y) + (_1331.x + _1331.y)));
        float _1377 = spvQuadSwap(_1376, 0u);
        float _1378 = _1376 + _1377;
        float _1379 = spvQuadSwap(_1378, 1u);
        uint _1382 = (_775 + 224u) >> 2u;
        uint _1385 = _1382 + 1u;
        uint _1388 = _1382 + 2u;
        uint _1391 = _1382 + 3u;
        half4 _1414 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1382] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1382] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1385] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1385] >> 16u)).x)));
        float2 _1417 = float2(_1414.xy * _810);
        float2 _1423 = float2(_1414.zw * _817);
        half4 _1448 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1388] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1388] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1391] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1391] >> 16u)).x)));
        float2 _1451 = float2(_1448.xy * _846);
        float2 _1458 = float2(_1448.zw * _854);
        float _1462 = (_1458.x + _1458.y) + ((_1451.x + _1451.y) + ((_1423.x + _1423.y) + (_1417.x + _1417.y)));
        float _1463 = spvQuadSwap(_1462, 0u);
        float _1464 = _1462 + _1463;
        float _1465 = spvQuadSwap(_1464, 1u);
        uint _1468 = (_775 + 256u) >> 2u;
        uint _1471 = _1468 + 1u;
        uint _1474 = _1468 + 2u;
        uint _1477 = _1468 + 3u;
        half4 _1500 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1468] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1468] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1471] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1471] >> 16u)).x)));
        float2 _1503 = float2(_1500.xy * _810);
        float2 _1509 = float2(_1500.zw * _817);
        half4 _1534 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1474] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1474] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1477] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1477] >> 16u)).x)));
        float2 _1537 = float2(_1534.xy * _846);
        float2 _1544 = float2(_1534.zw * _854);
        float _1548 = (_1544.x + _1544.y) + ((_1537.x + _1537.y) + ((_1509.x + _1509.y) + (_1503.x + _1503.y)));
        float _1549 = spvQuadSwap(_1548, 0u);
        float _1550 = _1548 + _1549;
        float _1551 = spvQuadSwap(_1550, 1u);
        uint _1554 = (_775 + 288u) >> 2u;
        uint _1557 = _1554 + 1u;
        uint _1560 = _1554 + 2u;
        uint _1563 = _1554 + 3u;
        half4 _1586 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1554] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1554] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1557] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1557] >> 16u)).x)));
        float2 _1589 = float2(_1586.xy * _810);
        float2 _1595 = float2(_1586.zw * _817);
        half4 _1620 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1560] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1560] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1563] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1563] >> 16u)).x)));
        float2 _1623 = float2(_1620.xy * _846);
        float2 _1630 = float2(_1620.zw * _854);
        float _1634 = (_1630.x + _1630.y) + ((_1623.x + _1623.y) + ((_1595.x + _1595.y) + (_1589.x + _1589.y)));
        float _1635 = spvQuadSwap(_1634, 0u);
        float _1636 = _1634 + _1635;
        float _1637 = spvQuadSwap(_1636, 1u);
        uint _1640 = (_775 + 320u) >> 2u;
        uint _1643 = _1640 + 1u;
        uint _1646 = _1640 + 2u;
        uint _1649 = _1640 + 3u;
        half4 _1672 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1640] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1640] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1643] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1643] >> 16u)).x)));
        float2 _1675 = float2(_1672.xy * _810);
        float2 _1681 = float2(_1672.zw * _817);
        half4 _1706 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1646] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1646] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1649] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1649] >> 16u)).x)));
        float2 _1709 = float2(_1706.xy * _846);
        float2 _1716 = float2(_1706.zw * _854);
        float _1720 = (_1716.x + _1716.y) + ((_1709.x + _1709.y) + ((_1681.x + _1681.y) + (_1675.x + _1675.y)));
        float _1721 = spvQuadSwap(_1720, 0u);
        float _1722 = _1720 + _1721;
        float _1723 = spvQuadSwap(_1722, 1u);
        uint _1726 = (_775 + 352u) >> 2u;
        uint _1729 = _1726 + 1u;
        uint _1732 = _1726 + 2u;
        uint _1735 = _1726 + 3u;
        half4 _1758 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1726] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1726] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1729] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1729] >> 16u)).x)));
        float2 _1761 = float2(_1758.xy * _810);
        float2 _1767 = float2(_1758.zw * _817);
        half4 _1792 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1732] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1732] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1735] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1735] >> 16u)).x)));
        float2 _1795 = float2(_1792.xy * _846);
        float2 _1802 = float2(_1792.zw * _854);
        float _1806 = (_1802.x + _1802.y) + ((_1795.x + _1795.y) + ((_1767.x + _1767.y) + (_1761.x + _1761.y)));
        float _1807 = spvQuadSwap(_1806, 0u);
        float _1808 = _1806 + _1807;
        float _1809 = spvQuadSwap(_1808, 1u);
        uint _1812 = (_775 + 384u) >> 2u;
        uint _1815 = _1812 + 1u;
        uint _1818 = _1812 + 2u;
        uint _1821 = _1812 + 3u;
        half4 _1844 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1812] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1812] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1815] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1815] >> 16u)).x)));
        float2 _1847 = float2(_1844.xy * _810);
        float2 _1853 = float2(_1844.zw * _817);
        half4 _1878 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1818] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1818] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1821] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1821] >> 16u)).x)));
        float2 _1881 = float2(_1878.xy * _846);
        float2 _1888 = float2(_1878.zw * _854);
        float _1892 = (_1888.x + _1888.y) + ((_1881.x + _1881.y) + ((_1853.x + _1853.y) + (_1847.x + _1847.y)));
        float _1893 = spvQuadSwap(_1892, 0u);
        float _1894 = _1892 + _1893;
        float _1895 = spvQuadSwap(_1894, 1u);
        uint _1898 = (_775 + 416u) >> 2u;
        uint _1901 = _1898 + 1u;
        uint _1904 = _1898 + 2u;
        uint _1907 = _1898 + 3u;
        half4 _1930 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1898] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1898] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1901] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1901] >> 16u)).x)));
        float2 _1933 = float2(_1930.xy * _810);
        float2 _1939 = float2(_1930.zw * _817);
        half4 _1964 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1904] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1904] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1907] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1907] >> 16u)).x)));
        float2 _1967 = float2(_1964.xy * _846);
        float2 _1974 = float2(_1964.zw * _854);
        float _1978 = (_1974.x + _1974.y) + ((_1967.x + _1967.y) + ((_1939.x + _1939.y) + (_1933.x + _1933.y)));
        float _1979 = spvQuadSwap(_1978, 0u);
        float _1980 = _1978 + _1979;
        float _1981 = spvQuadSwap(_1980, 1u);
        uint _1984 = (_775 + 448u) >> 2u;
        uint _1987 = _1984 + 1u;
        uint _1990 = _1984 + 2u;
        uint _1993 = _1984 + 3u;
        half4 _2016 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1984] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1984] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1987] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1987] >> 16u)).x)));
        float2 _2019 = float2(_2016.xy * _810);
        float2 _2025 = float2(_2016.zw * _817);
        half4 _2050 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1990] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1990] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1993] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1993] >> 16u)).x)));
        float2 _2053 = float2(_2050.xy * _846);
        float2 _2060 = float2(_2050.zw * _854);
        float _2064 = (_2060.x + _2060.y) + ((_2053.x + _2053.y) + ((_2025.x + _2025.y) + (_2019.x + _2019.y)));
        float _2065 = spvQuadSwap(_2064, 0u);
        float _2066 = _2064 + _2065;
        float _2067 = spvQuadSwap(_2066, 1u);
        uint _2070 = (_775 + 480u) >> 2u;
        uint _2073 = _2070 + 1u;
        uint _2076 = _2070 + 2u;
        uint _2079 = _2070 + 3u;
        half4 _2102 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2070] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2070] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2073] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2073] >> 16u)).x)));
        float2 _2105 = float2(_2102.xy * _810);
        float2 _2111 = float2(_2102.zw * _817);
        half4 _2136 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2076] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2076] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2079] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2079] >> 16u)).x)));
        float2 _2139 = float2(_2136.xy * _846);
        float2 _2146 = float2(_2136.zw * _854);
        float _2150 = (_2146.x + _2146.y) + ((_2139.x + _2139.y) + ((_2111.x + _2111.y) + (_2105.x + _2105.y)));
        float _2151 = spvQuadSwap(_2150, 0u);
        float _2152 = _2150 + _2151;
        float _2153 = spvQuadSwap(_2152, 1u);
        if (all(_770 == uint2(0u)))
        {
            int4 _2200 = int4(rint((float4(_862 + _863, _948 + _949, _1034 + _1035, _1120 + _1121) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2228 = int4(rint((float4(_1206 + _1207, _1292 + _1293, _1378 + _1379, _1464 + _1465) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2256 = int4(rint((float4(_1550 + _1551, _1636 + _1637, _1722 + _1723, _1808 + _1809) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2284 = int4(rint((float4(_1894 + _1895, _1980 + _1981, _2066 + _2067, _2152 + _2153) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2312 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_186 / uint2(2u));
            uint4 _2318 = uint4(uint(_2312.x), uint(_2312.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2329 = ((((16u * _2318.x) + (61472u * _2318.y)) + _2318.z) + (132902464u * _2318.w)) >> 2u;
            ScratchBuffer._m0[_2329] = (((uint(clamp(_2200.x, -128, 127)) & 255u) | ((uint(clamp(_2200.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2200.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2200.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2329 + 1u] = (((uint(clamp(_2228.x, -128, 127)) & 255u) | ((uint(clamp(_2228.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2228.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2228.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2329 + 2u] = (((uint(clamp(_2256.x, -128, 127)) & 255u) | ((uint(clamp(_2256.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2256.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2256.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2329 + 3u] = (((uint(clamp(_2284.x, -128, 127)) & 255u) | ((uint(clamp(_2284.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2284.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2284.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

