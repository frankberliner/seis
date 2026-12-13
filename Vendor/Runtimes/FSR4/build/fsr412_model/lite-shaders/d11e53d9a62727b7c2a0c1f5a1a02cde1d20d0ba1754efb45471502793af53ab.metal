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
        float _212 = r_auto_exposure_texture.read(uint2(uint2(0u)), 0u).x / MLSR_Optimized_Constants.preExposure;
        float2 _216 = (MLSR_Optimized_Constants.inv_scale * 0.5) - float2(0.5);
        float2 _219 = float2(_193);
        float2 _220 = _219 * MLSR_Optimized_Constants.inv_scale;
        float2 _224 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + _220) + MLSR_Optimized_Constants.jitter;
        int2 _226 = int2(floor(_224));
        int _227 = _226.x;
        int _228 = _227 + 1;
        int _229 = _226.y;
        int _230 = _229 + 1;
        uint _231 = uint(_227);
        uint _232 = uint(_229);
        int2 _243 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
        uint _255 = uint(_228);
        uint _269 = uint(_230);
        float _297 = _224.x;
        float _302 = MLSR_Optimized_Constants.scale.x * abs(float(_227) - _297);
        float _305 = exp((_302 * _302) * (-2.2634675502777099609375));
        float _309 = MLSR_Optimized_Constants.scale.x * abs(float(_228) - _297);
        float _312 = exp((_309 * _309) * (-2.2634675502777099609375));
        float _314 = _224.y;
        float _319 = MLSR_Optimized_Constants.scale.y * abs(float(_229) - _314);
        float _322 = exp((_319 * _319) * (-2.2634675502777099609375));
        float _326 = MLSR_Optimized_Constants.scale.y * abs(float(_230) - _314);
        float _329 = exp((_326 * _326) * (-2.2634675502777099609375));
        float _330 = _305 * _322;
        float _331 = _312 * _322;
        float _332 = _305 * _329;
        float _333 = _312 * _329;
        float _339 = precise::max(precise::max(precise::max(_330, _331), _332), _333);
        float3 _348 = ((((precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_231, _232)), int2(0), _243))), 0u).xyz * _212) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _330) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_255, _232)), int2(0), _243))), 0u).xyz * _212) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _331)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_231, _269)), int2(0), _243))), 0u).xyz * _212) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _332)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_255, _269)), int2(0), _243))), 0u).xyz * _212) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _333)) / float3(((_330 + _331) + _332) + _333);
        float4 _352 = float4(_348, _339);
        float _353 = _339 * 0.100000001490116119384765625;
        int2 _357 = int2(rint(_220 + _216));
        float4 _359 = r_depth.read(uint2(uint2(_357)), 0u);
        float _360 = _359.x;
        int2 _365 = int2(rint(((_219 + float2(-1.0)) * MLSR_Optimized_Constants.inv_scale) + _216));
        float4 _367 = r_depth.read(uint2(uint2(_365)), 0u);
        float _368 = _367.x;
        bool _369 = _368 < _360;
        float _370 = _369 ? _368 : _360;
        int2 _377 = int2(rint(((_219 + float2(-1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _216));
        float4 _379 = r_depth.read(uint2(uint2(_377)), 0u);
        float _380 = _379.x;
        bool _381 = _380 < _370;
        float _382 = _381 ? _380 : _370;
        int2 _389 = int2(rint(((_219 + float2(-1.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _216));
        float4 _391 = r_depth.read(uint2(uint2(_389)), 0u);
        float _392 = _391.x;
        bool _393 = _392 < _382;
        float _394 = _393 ? _392 : _382;
        int2 _401 = int2(rint(((_219 + float2(0.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _216));
        float4 _403 = r_depth.read(uint2(uint2(_401)), 0u);
        float _404 = _403.x;
        bool _405 = _404 < _394;
        float _406 = _405 ? _404 : _394;
        int2 _413 = int2(rint(((_219 + float2(0.0, 1.0)) * MLSR_Optimized_Constants.inv_scale) + _216));
        float4 _415 = r_depth.read(uint2(uint2(_413)), 0u);
        float _416 = _415.x;
        bool _417 = _416 < _406;
        float _418 = _417 ? _416 : _406;
        int2 _425 = int2(rint(((_219 + float2(1.0, -1.0)) * MLSR_Optimized_Constants.inv_scale) + _216));
        float4 _427 = r_depth.read(uint2(uint2(_425)), 0u);
        float _428 = _427.x;
        bool _429 = _428 < _418;
        float _430 = _429 ? _428 : _418;
        int2 _437 = int2(rint(((_219 + float2(1.0, 0.0)) * MLSR_Optimized_Constants.inv_scale) + _216));
        float4 _439 = r_depth.read(uint2(uint2(_437)), 0u);
        float _440 = _439.x;
        bool _441 = _440 < _430;
        int2 _449 = int2(rint(((_219 + float2(1.0)) * MLSR_Optimized_Constants.inv_scale) + _216));
        float2 _465 = (r_velocity.read(uint2(uint2(select(select(select(select(select(select(select(select(_357, _365, bool2(_369)), _377, bool2(_381)), _389, bool2(_393)), _401, bool2(_405)), _413, bool2(_417)), _425, bool2(_429)), _437, bool2(_441)), _449, bool2(r_depth.read(uint2(uint2(_449)), 0u).x < (_441 ? _440 : _430))))), 0u).xy * MLSR_Optimized_Constants.mv_scale) - MLSR_Optimized_Constants.fMotionVectorJitterCancellation;
        float2 _484;
        bool _485;
        do
        {
            bool _475;
            if (!any(isnan(_465)))
            {
                _475 = any(isinf(_465));
            }
            else
            {
                _475 = true;
            }
            bool _481;
            if (!_475)
            {
                _481 = any(_465 > float2(1000000.0));
            }
            else
            {
                _481 = true;
            }
            if (_481)
            {
                _484 = float2(0.0);
                _485 = true;
                break;
            }
            _484 = _465;
            _485 = false;
            break;
        } while(false);
        float3 _508;
        if (MLSR_Optimized_Constants.reset != 0u)
        {
            _508 = _352.xyz;
        }
        else
        {
            _508 = float3(0.0);
        }
        bool _518;
        if (!_485)
        {
            _518 = MLSR_Optimized_Constants.reset == 0u;
        }
        else
        {
            _518 = false;
        }
        float4 _706;
        float3 _707;
        if (_518)
        {
            float2 _522 = _219 + (float2((abs(_484.x) <= (0.03125 * MLSR_Optimized_Constants.inv_size.x)) ? 0.0 : _484.x, (abs(_484.y) <= (0.03125 * MLSR_Optimized_Constants.inv_size.y)) ? 0.0 : _484.y) * float2(float(MLSR_Optimized_Constants.width), float(MLSR_Optimized_Constants.height)));
            float2 _523 = _522 + float2(0.5);
            float _527 = _522.x;
            bool _534;
            if (0.0 <= _527)
            {
                _534 = _527 <= float(MLSR_Optimized_Constants.width - 1u);
            }
            else
            {
                _534 = false;
            }
            bool _539;
            if (_534)
            {
                _539 = 0.0 <= _522.y;
            }
            else
            {
                _539 = false;
            }
            bool _546;
            if (_539)
            {
                _546 = _522.y <= float(MLSR_Optimized_Constants.height - 1u);
            }
            else
            {
                _546 = false;
            }
            float4 _679;
            float3 _680;
            if (_546)
            {
                float2 _549 = floor(_522);
                float2 _550 = _549 + float2(0.5);
                float2 _551 = _523 - _550;
                float2 _552 = _551 * 0.5;
                float2 _556 = _551 * (float2(-0.5) + (_551 * (float2(1.0) - _552)));
                float2 _557 = _551 * _551;
                float2 _558 = _551 * 1.5;
                float2 _565 = _551 * (float2(0.5) + (_551 * (float2(2.0) - _558)));
                float2 _567 = _557 * (float2(-0.5) + _552);
                float2 _568 = (float2(1.0) + (_557 * (float2(-2.5) + _558))) + _565;
                float2 _573 = (_549 + float2(-0.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _574 = (_549 + float2(2.5)) / MLSR_Optimized_Constants.tex_size;
                float2 _575 = (_550 + (_565 / _568)) / MLSR_Optimized_Constants.tex_size;
                float _578 = _573.x;
                float _579 = _573.y;
                float _584 = _556.x;
                float _586 = _556.y;
                float _596 = _568.x;
                float _602 = _574.x;
                float _608 = _567.x;
                float _621 = _568.y;
                float _645 = _574.y;
                float _652 = _567.y;
                float3 _673 = (((((((((float3(r_history_color.sample(g_history_sampler, _573, level(0.0)).xyz) * _584) * _586) + ((float3(r_history_color.sample(g_history_sampler, float2(_575.x, _579), level(0.0)).xyz) * _596) * _586)) + ((float3(r_history_color.sample(g_history_sampler, float2(_602, _579), level(0.0)).xyz) * _608) * _586)) + ((float3(r_history_color.sample(g_history_sampler, float2(_578, _575.y), level(0.0)).xyz) * _584) * _621)) + ((float3(r_history_color.sample(g_history_sampler, _575, level(0.0)).xyz) * _596) * _621)) + ((float3(r_history_color.sample(g_history_sampler, float2(_602, _575.y), level(0.0)).xyz) * _608) * _621)) + ((float3(r_history_color.sample(g_history_sampler, float2(_578, _645), level(0.0)).xyz) * _584) * _652)) + ((float3(r_history_color.sample(g_history_sampler, float2(_575.x, _645), level(0.0)).xyz) * _596) * _652)) + ((float3(r_history_color.sample(g_history_sampler, _574, level(0.0)).xyz) * _608) * _652);
                _679 = float4(r_recurrent_0.sample(g_history_sampler, (_523 / MLSR_Optimized_Constants.tex_size), level(0.0)));
                _680 = _673;
            }
            else
            {
                _679 = float4(0.0);
                _680 = _508;
            }
            _706 = _679;
            _707 = (_352.xyz * _353) + (precise::max(log(float3(1.0) + (((precise::max((exp(precise::max(_680, float3(0.0)) * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0)) / float3(r_auto_exposure_texture.read(uint2(uint2(1u, 0u)), 0u).x / MLSR_Optimized_Constants.previous_preExposure)) * _212) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * (1.0 - _353));
        }
        else
        {
            _706 = float4(0.0);
            _707 = _508;
        }
        rw_reprojected_color.write(half3(_707).xyzz, uint2(_193));
        float _714 = ((_348.x * 0.2125999927520751953125) + (_348.y * 0.715200006961822509765625)) + (_348.z * 0.072200000286102294921875);
        float _724 = ((_707.x * 0.2125999927520751953125) + (_707.y * 0.715200006961822509765625)) + (_707.z * 0.072200000286102294921875);
        half4 _747 = half4((half(2.0) * half(_714)) - half(1.0), (half(2.0) * half(_724)) - half(1.0), half(sqrt((powr(0.538909256458282470703125 * ((_348.z - _714) - (_707.z - _724)), 2.0) + powr(0.635001242160797119140625 * ((_348.x - _714) - (_707.x - _724)), 2.0)) + 9.9999999747524270787835121154785e-07)), (half(2.0) * half(_706.x)) - half(1.0));
        half4 _760 = half4((half(2.0) * half(_706.y)) - half(1.0), (half(2.0) * half(_706.z)) - half(1.0), (half(2.0) * half(_706.w)) - half(1.0), half(0.0));
        uint2 _761 = _185 % uint2(2u);
        uint _766 = (16u * _761.x) + (512u * _761.y);
        uint _767 = _766 >> 2u;
        uint _770 = _767 + 1u;
        uint _773 = _767 + 2u;
        uint _776 = _767 + 3u;
        half4 _799 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_767] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_767] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_770] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_770] >> 16u)).x)));
        half2 _801 = _747.xy;
        float2 _803 = float2(_799.xy * _801);
        half2 _808 = _747.zw;
        float2 _810 = float2(_799.zw * _808);
        half4 _835 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_773] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_773] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_776] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_776] >> 16u)).x)));
        half2 _837 = _760.xy;
        float2 _839 = float2(_835.xy * _837);
        half2 _845 = _760.zw;
        float2 _847 = float2(_835.zw * _845);
        float _851 = (_847.x + _847.y) + ((_839.x + _839.y) + ((_810.x + _810.y) + (_803.x + _803.y)));
        float _852 = spvQuadSwap(_851, 0u);
        float _853 = _851 + _852;
        float _854 = spvQuadSwap(_853, 1u);
        uint _857 = (_766 + 32u) >> 2u;
        uint _860 = _857 + 1u;
        uint _863 = _857 + 2u;
        uint _866 = _857 + 3u;
        half4 _889 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_857] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_857] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_860] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_860] >> 16u)).x)));
        float2 _892 = float2(_889.xy * _801);
        float2 _898 = float2(_889.zw * _808);
        half4 _923 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_863] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_863] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_866] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_866] >> 16u)).x)));
        float2 _926 = float2(_923.xy * _837);
        float2 _933 = float2(_923.zw * _845);
        float _937 = (_933.x + _933.y) + ((_926.x + _926.y) + ((_898.x + _898.y) + (_892.x + _892.y)));
        float _938 = spvQuadSwap(_937, 0u);
        float _939 = _937 + _938;
        float _940 = spvQuadSwap(_939, 1u);
        uint _943 = (_766 + 64u) >> 2u;
        uint _946 = _943 + 1u;
        uint _949 = _943 + 2u;
        uint _952 = _943 + 3u;
        half4 _975 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_943] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_943] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_946] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_946] >> 16u)).x)));
        float2 _978 = float2(_975.xy * _801);
        float2 _984 = float2(_975.zw * _808);
        half4 _1009 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_949] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_949] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_952] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_952] >> 16u)).x)));
        float2 _1012 = float2(_1009.xy * _837);
        float2 _1019 = float2(_1009.zw * _845);
        float _1023 = (_1019.x + _1019.y) + ((_1012.x + _1012.y) + ((_984.x + _984.y) + (_978.x + _978.y)));
        float _1024 = spvQuadSwap(_1023, 0u);
        float _1025 = _1023 + _1024;
        float _1026 = spvQuadSwap(_1025, 1u);
        uint _1029 = (_766 + 96u) >> 2u;
        uint _1032 = _1029 + 1u;
        uint _1035 = _1029 + 2u;
        uint _1038 = _1029 + 3u;
        half4 _1061 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1029] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1029] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1032] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1032] >> 16u)).x)));
        float2 _1064 = float2(_1061.xy * _801);
        float2 _1070 = float2(_1061.zw * _808);
        half4 _1095 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1035] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1035] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1038] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1038] >> 16u)).x)));
        float2 _1098 = float2(_1095.xy * _837);
        float2 _1105 = float2(_1095.zw * _845);
        float _1109 = (_1105.x + _1105.y) + ((_1098.x + _1098.y) + ((_1070.x + _1070.y) + (_1064.x + _1064.y)));
        float _1110 = spvQuadSwap(_1109, 0u);
        float _1111 = _1109 + _1110;
        float _1112 = spvQuadSwap(_1111, 1u);
        uint _1115 = (_766 + 128u) >> 2u;
        uint _1118 = _1115 + 1u;
        uint _1121 = _1115 + 2u;
        uint _1124 = _1115 + 3u;
        half4 _1147 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1115] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1115] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1118] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1118] >> 16u)).x)));
        float2 _1150 = float2(_1147.xy * _801);
        float2 _1156 = float2(_1147.zw * _808);
        half4 _1181 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1121] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1121] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1124] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1124] >> 16u)).x)));
        float2 _1184 = float2(_1181.xy * _837);
        float2 _1191 = float2(_1181.zw * _845);
        float _1195 = (_1191.x + _1191.y) + ((_1184.x + _1184.y) + ((_1156.x + _1156.y) + (_1150.x + _1150.y)));
        float _1196 = spvQuadSwap(_1195, 0u);
        float _1197 = _1195 + _1196;
        float _1198 = spvQuadSwap(_1197, 1u);
        uint _1201 = (_766 + 160u) >> 2u;
        uint _1204 = _1201 + 1u;
        uint _1207 = _1201 + 2u;
        uint _1210 = _1201 + 3u;
        half4 _1233 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1201] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1201] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1204] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1204] >> 16u)).x)));
        float2 _1236 = float2(_1233.xy * _801);
        float2 _1242 = float2(_1233.zw * _808);
        half4 _1267 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1207] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1207] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1210] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1210] >> 16u)).x)));
        float2 _1270 = float2(_1267.xy * _837);
        float2 _1277 = float2(_1267.zw * _845);
        float _1281 = (_1277.x + _1277.y) + ((_1270.x + _1270.y) + ((_1242.x + _1242.y) + (_1236.x + _1236.y)));
        float _1282 = spvQuadSwap(_1281, 0u);
        float _1283 = _1281 + _1282;
        float _1284 = spvQuadSwap(_1283, 1u);
        uint _1287 = (_766 + 192u) >> 2u;
        uint _1290 = _1287 + 1u;
        uint _1293 = _1287 + 2u;
        uint _1296 = _1287 + 3u;
        half4 _1319 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1287] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1287] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1290] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1290] >> 16u)).x)));
        float2 _1322 = float2(_1319.xy * _801);
        float2 _1328 = float2(_1319.zw * _808);
        half4 _1353 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1293] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1293] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1296] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1296] >> 16u)).x)));
        float2 _1356 = float2(_1353.xy * _837);
        float2 _1363 = float2(_1353.zw * _845);
        float _1367 = (_1363.x + _1363.y) + ((_1356.x + _1356.y) + ((_1328.x + _1328.y) + (_1322.x + _1322.y)));
        float _1368 = spvQuadSwap(_1367, 0u);
        float _1369 = _1367 + _1368;
        float _1370 = spvQuadSwap(_1369, 1u);
        uint _1373 = (_766 + 224u) >> 2u;
        uint _1376 = _1373 + 1u;
        uint _1379 = _1373 + 2u;
        uint _1382 = _1373 + 3u;
        half4 _1405 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1373] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1373] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1376] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1376] >> 16u)).x)));
        float2 _1408 = float2(_1405.xy * _801);
        float2 _1414 = float2(_1405.zw * _808);
        half4 _1439 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1379] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1379] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1382] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1382] >> 16u)).x)));
        float2 _1442 = float2(_1439.xy * _837);
        float2 _1449 = float2(_1439.zw * _845);
        float _1453 = (_1449.x + _1449.y) + ((_1442.x + _1442.y) + ((_1414.x + _1414.y) + (_1408.x + _1408.y)));
        float _1454 = spvQuadSwap(_1453, 0u);
        float _1455 = _1453 + _1454;
        float _1456 = spvQuadSwap(_1455, 1u);
        uint _1459 = (_766 + 256u) >> 2u;
        uint _1462 = _1459 + 1u;
        uint _1465 = _1459 + 2u;
        uint _1468 = _1459 + 3u;
        half4 _1491 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1459] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1459] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1462] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1462] >> 16u)).x)));
        float2 _1494 = float2(_1491.xy * _801);
        float2 _1500 = float2(_1491.zw * _808);
        half4 _1525 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1465] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1465] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1468] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1468] >> 16u)).x)));
        float2 _1528 = float2(_1525.xy * _837);
        float2 _1535 = float2(_1525.zw * _845);
        float _1539 = (_1535.x + _1535.y) + ((_1528.x + _1528.y) + ((_1500.x + _1500.y) + (_1494.x + _1494.y)));
        float _1540 = spvQuadSwap(_1539, 0u);
        float _1541 = _1539 + _1540;
        float _1542 = spvQuadSwap(_1541, 1u);
        uint _1545 = (_766 + 288u) >> 2u;
        uint _1548 = _1545 + 1u;
        uint _1551 = _1545 + 2u;
        uint _1554 = _1545 + 3u;
        half4 _1577 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1545] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1545] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1548] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1548] >> 16u)).x)));
        float2 _1580 = float2(_1577.xy * _801);
        float2 _1586 = float2(_1577.zw * _808);
        half4 _1611 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1551] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1551] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1554] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1554] >> 16u)).x)));
        float2 _1614 = float2(_1611.xy * _837);
        float2 _1621 = float2(_1611.zw * _845);
        float _1625 = (_1621.x + _1621.y) + ((_1614.x + _1614.y) + ((_1586.x + _1586.y) + (_1580.x + _1580.y)));
        float _1626 = spvQuadSwap(_1625, 0u);
        float _1627 = _1625 + _1626;
        float _1628 = spvQuadSwap(_1627, 1u);
        uint _1631 = (_766 + 320u) >> 2u;
        uint _1634 = _1631 + 1u;
        uint _1637 = _1631 + 2u;
        uint _1640 = _1631 + 3u;
        half4 _1663 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1631] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1631] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1634] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1634] >> 16u)).x)));
        float2 _1666 = float2(_1663.xy * _801);
        float2 _1672 = float2(_1663.zw * _808);
        half4 _1697 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1637] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1637] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1640] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1640] >> 16u)).x)));
        float2 _1700 = float2(_1697.xy * _837);
        float2 _1707 = float2(_1697.zw * _845);
        float _1711 = (_1707.x + _1707.y) + ((_1700.x + _1700.y) + ((_1672.x + _1672.y) + (_1666.x + _1666.y)));
        float _1712 = spvQuadSwap(_1711, 0u);
        float _1713 = _1711 + _1712;
        float _1714 = spvQuadSwap(_1713, 1u);
        uint _1717 = (_766 + 352u) >> 2u;
        uint _1720 = _1717 + 1u;
        uint _1723 = _1717 + 2u;
        uint _1726 = _1717 + 3u;
        half4 _1749 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1717] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1717] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1720] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1720] >> 16u)).x)));
        float2 _1752 = float2(_1749.xy * _801);
        float2 _1758 = float2(_1749.zw * _808);
        half4 _1783 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1723] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1723] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1726] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1726] >> 16u)).x)));
        float2 _1786 = float2(_1783.xy * _837);
        float2 _1793 = float2(_1783.zw * _845);
        float _1797 = (_1793.x + _1793.y) + ((_1786.x + _1786.y) + ((_1758.x + _1758.y) + (_1752.x + _1752.y)));
        float _1798 = spvQuadSwap(_1797, 0u);
        float _1799 = _1797 + _1798;
        float _1800 = spvQuadSwap(_1799, 1u);
        uint _1803 = (_766 + 384u) >> 2u;
        uint _1806 = _1803 + 1u;
        uint _1809 = _1803 + 2u;
        uint _1812 = _1803 + 3u;
        half4 _1835 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1803] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1803] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1806] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1806] >> 16u)).x)));
        float2 _1838 = float2(_1835.xy * _801);
        float2 _1844 = float2(_1835.zw * _808);
        half4 _1869 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1809] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1809] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1812] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1812] >> 16u)).x)));
        float2 _1872 = float2(_1869.xy * _837);
        float2 _1879 = float2(_1869.zw * _845);
        float _1883 = (_1879.x + _1879.y) + ((_1872.x + _1872.y) + ((_1844.x + _1844.y) + (_1838.x + _1838.y)));
        float _1884 = spvQuadSwap(_1883, 0u);
        float _1885 = _1883 + _1884;
        float _1886 = spvQuadSwap(_1885, 1u);
        uint _1889 = (_766 + 416u) >> 2u;
        uint _1892 = _1889 + 1u;
        uint _1895 = _1889 + 2u;
        uint _1898 = _1889 + 3u;
        half4 _1921 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1889] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1889] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1892] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1892] >> 16u)).x)));
        float2 _1924 = float2(_1921.xy * _801);
        float2 _1930 = float2(_1921.zw * _808);
        half4 _1955 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1895] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1895] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1898] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1898] >> 16u)).x)));
        float2 _1958 = float2(_1955.xy * _837);
        float2 _1965 = float2(_1955.zw * _845);
        float _1969 = (_1965.x + _1965.y) + ((_1958.x + _1958.y) + ((_1930.x + _1930.y) + (_1924.x + _1924.y)));
        float _1970 = spvQuadSwap(_1969, 0u);
        float _1971 = _1969 + _1970;
        float _1972 = spvQuadSwap(_1971, 1u);
        uint _1975 = (_766 + 448u) >> 2u;
        uint _1978 = _1975 + 1u;
        uint _1981 = _1975 + 2u;
        uint _1984 = _1975 + 3u;
        half4 _2007 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1975] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1975] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1978] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1978] >> 16u)).x)));
        float2 _2010 = float2(_2007.xy * _801);
        float2 _2016 = float2(_2007.zw * _808);
        half4 _2041 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1981] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1981] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_1984] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_1984] >> 16u)).x)));
        float2 _2044 = float2(_2041.xy * _837);
        float2 _2051 = float2(_2041.zw * _845);
        float _2055 = (_2051.x + _2051.y) + ((_2044.x + _2044.y) + ((_2016.x + _2016.y) + (_2010.x + _2010.y)));
        float _2056 = spvQuadSwap(_2055, 0u);
        float _2057 = _2055 + _2056;
        float _2058 = spvQuadSwap(_2057, 1u);
        uint _2061 = (_766 + 480u) >> 2u;
        uint _2064 = _2061 + 1u;
        uint _2067 = _2061 + 2u;
        uint _2070 = _2061 + 3u;
        half4 _2093 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2061] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2061] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2064] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2064] >> 16u)).x)));
        float2 _2096 = float2(_2093.xy * _801);
        float2 _2102 = float2(_2093.zw * _808);
        half4 _2127 = half4(half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2067] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2067] >> 16u)).x)), half2(float2(float2(as_type<half2>(InitializerBuffer._m0[_2070] & 65535u)).x, float2(as_type<half2>(InitializerBuffer._m0[_2070] >> 16u)).x)));
        float2 _2130 = float2(_2127.xy * _837);
        float2 _2137 = float2(_2127.zw * _845);
        float _2141 = (_2137.x + _2137.y) + ((_2130.x + _2130.y) + ((_2102.x + _2102.y) + (_2096.x + _2096.y)));
        float _2142 = spvQuadSwap(_2141, 0u);
        float _2143 = _2141 + _2142;
        float _2144 = spvQuadSwap(_2143, 1u);
        if (all(_761 == uint2(0u)))
        {
            int4 _2191 = int4(rint((float4(_853 + _854, _939 + _940, _1025 + _1026, _1111 + _1112) + as_type<float4>(uint4(InitializerBuffer._m0[256u], InitializerBuffer._m0[257u], InitializerBuffer._m0[258u], InitializerBuffer._m0[259u]))) * 64.0));
            int4 _2219 = int4(rint((float4(_1197 + _1198, _1283 + _1284, _1369 + _1370, _1455 + _1456) + as_type<float4>(uint4(InitializerBuffer._m0[260u], InitializerBuffer._m0[261u], InitializerBuffer._m0[262u], InitializerBuffer._m0[263u]))) * 64.0));
            int4 _2247 = int4(rint((float4(_1541 + _1542, _1627 + _1628, _1713 + _1714, _1799 + _1800) + as_type<float4>(uint4(InitializerBuffer._m0[264u], InitializerBuffer._m0[265u], InitializerBuffer._m0[266u], InitializerBuffer._m0[267u]))) * 64.0));
            int4 _2275 = int4(rint((float4(_1885 + _1886, _1971 + _1972, _2057 + _2058, _2143 + _2144) + as_type<float4>(uint4(InitializerBuffer._m0[268u], InitializerBuffer._m0[269u], InitializerBuffer._m0[270u], InitializerBuffer._m0[271u]))) * 64.0));
            int2 _2303 = (int2(gl_WorkGroupID.xy) * int2(8)) + int2(_185 / uint2(2u));
            uint4 _2309 = uint4(uint(_2303.x), uint(_2303.y), 0u, 0u) + uint4(1u, 1u, 0u, 0u);
            uint _2320 = ((((16u * _2309.x) + (61472u * _2309.y)) + _2309.z) + (132902464u * _2309.w)) >> 2u;
            ScratchBuffer._m0[_2320] = (((uint(clamp(_2191.x, -128, 127)) & 255u) | ((uint(clamp(_2191.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2191.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2191.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2320 + 1u] = (((uint(clamp(_2219.x, -128, 127)) & 255u) | ((uint(clamp(_2219.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2219.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2219.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2320 + 2u] = (((uint(clamp(_2247.x, -128, 127)) & 255u) | ((uint(clamp(_2247.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2247.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2247.w, -128, 127)) & 255u) << 24u);
            ScratchBuffer._m0[_2320 + 3u] = (((uint(clamp(_2275.x, -128, 127)) & 255u) | ((uint(clamp(_2275.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2275.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2275.w, -128, 127)) & 255u) << 24u);
        }
        break;
    } while(false);
}

