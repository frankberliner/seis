#pragma clang diagnostic ignored "-Wmissing-prototypes"
#pragma clang diagnostic ignored "-Wmissing-braces"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

template<typename T, size_t Num>
struct spvUnsafeArray
{
    T elements[Num ? Num : 1];
    
    thread T& operator [] (size_t pos) thread
    {
        return elements[pos];
    }
    constexpr const thread T& operator [] (size_t pos) const thread
    {
        return elements[pos];
    }
    
    device T& operator [] (size_t pos) device
    {
        return elements[pos];
    }
    constexpr const device T& operator [] (size_t pos) const device
    {
        return elements[pos];
    }
    
    constexpr const constant T& operator [] (size_t pos) const constant
    {
        return elements[pos];
    }
    
    threadgroup T& operator [] (size_t pos) threadgroup
    {
        return elements[pos];
    }
    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup
    {
        return elements[pos];
    }
};

template <typename T>
T reduce_add(vec<T, 2> v) { return v.x + v.y; }
template <typename T>
T reduce_add(vec<T, 3> v) { return v.x + v.y + v.z; }
template <typename T>
T reduce_add(vec<T, 4> v) { return v.x + v.y + v.z + v.w; }

struct type_RWByteAddressBuffer
{
    uint _m0[1];
};

struct type_ByteAddressBuffer
{
    uint _m0[1];
};

struct type_CsTensorSizes
{
    uint4 tensorSizes[9];
};

kernel void fsr4_model_v07_fp8_no_scale_pass3(device type_RWByteAddressBuffer& ScratchBuffer [[buffer(0)]], device type_ByteAddressBuffer& InitializerBuffer [[buffer(1)]], constant type_CsTensorSizes& CsTensorSizes [[buffer(2)]], uint3 gl_GlobalInvocationID [[thread_position_in_grid]], uint3 gl_WorkGroupID [[threadgroup_position_in_grid]])
{
    do
    {
        int3 _149 = int3(gl_GlobalInvocationID * uint3(1u, 1u, 32u));
        uint2 _151 = uint2(_149.xy);
        if (any(_151 >= uint2(1920u, 1080u)))
        {
            break;
        }
        int _156 = _149.x;
        int3 _158 = int3(_156, _149.y, 0);
        int3 _161 = int3(uint3(_158) - uint3(1u, 1u, 0u));
        int _164 = int(gl_WorkGroupID.z);
        uint _166;
        _166 = 0u;
        spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<int, 8>, 1>, 1> _132;
        spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<int4, 1>, 1>, 1> _133;
        spvUnsafeArray<int2, 4> _135;
        for (; _166 < uint(4 + _164); _166++)
        {
            uint _181 = ((4u * uint(_149.z + (int(_166) * 4))) + 16256u) >> 2u;
            _133[0u][0u][0u] = int4(uint4(InitializerBuffer._m0[_181], InitializerBuffer._m0[_181 + 1u], InitializerBuffer._m0[_181 + 2u], InitializerBuffer._m0[_181 + 3u]));
            uint _197;
            _197 = 0u;
            for (; _197 < 3u; _197++)
            {
                uint _204;
                _204 = 0u;
                for (; _204 < 1u; _204++)
                {
                    uint _211;
                    _211 = 0u;
                    for (; _211 < 3u; _211++)
                    {
                        uint _218;
                        _218 = 0u;
                        for (; _218 < 16u; _218 += 8u)
                        {
                            uint _225;
                            _225 = 0u;
                            for (; _225 < 1u; _225++)
                            {
                                uint4 _242 = uint4(int4((_161 + int3(uint3(_211, _197, _218))) + (int3(uint3(_225, _204, 0u)) * int3(1, 1, 4)), 0));
                                uint4 _244 = (_242 / uint4(1u, 1u, 16u, 1u)) + uint4(1u, 1u, 0u, 0u);
                                uint _259 = (((((16u * _244.x) + (30752u * _244.y)) + (33273664u * _244.z)) + (66547328u * _244.w)) + (_242.z % 16u)) >> 2u;
                                int2 _134 = int2(uint2(ScratchBuffer._m0[_259], ScratchBuffer._m0[_259 + 1u]));
                                for (int _268 = 0; _268 < 4; )
                                {
                                    uint _283 = (((((256u * _211) + (768u * _197)) + _218) + (16u * ((_166 * 4u) + uint(_268)))) + 13952u) >> 2u;
                                    _135[_268] = int2(uint2(InitializerBuffer._m0[_283], InitializerBuffer._m0[_283 + 1u]));
                                    _268++;
                                    continue;
                                }
                                int _293;
                                _293 = 0;
                                for (; _293 < 4; _293++)
                                {
                                    for (int _300 = 0; _300 < 2; )
                                    {
                                        uint _305 = uint(_300);
                                        uint _312 = uint(_293);
                                        _133[_225][_204][0][_312] = reduce_add(int4(as_type<char4>(uint(_134[_305]))) * int4(as_type<char4>(uint(_135[_293][_305])))) + _133[_225][_204][0][_312];
                                        _300++;
                                        continue;
                                    }
                                }
                            }
                        }
                    }
                }
            }
            uint _318;
            _318 = 0u;
            for (; _318 < 1u; _318++)
            {
                uint _325;
                _325 = 0u;
                for (; _325 < 1u; _325++)
                {
                    for (uint _332 = 0u; _332 < 1u; )
                    {
                        int4 _346 = ((_133[_318][_325][_332] + int4(255)) + ((_133[_318][_325][_332] >> int4(9)) & int4(1))) >> int4(9);
                        _132[int(_318)][int(_325)][((_332 + _166) * 4u) / 4u] = int((((uint(clamp(_346.x, -128, 127)) & 255u) | ((uint(clamp(_346.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_346.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_346.w, -128, 127)) & 255u) << 24u));
                        _332++;
                        continue;
                    }
                }
            }
        }
        uint _374;
        _374 = 0u;
        for (; _374 < 1u; _374++)
        {
            uint _381;
            _381 = 0u;
            for (; _381 < 1u; _381++)
            {
                for (uint _388 = 4u; _388 < 8u; )
                {
                    int _393 = int(_374);
                    int _394 = int(_381);
                    int _395 = int(_388);
                    uint4 _403 = uint4(int4(_158 + (int3(_393, _394, _395) * int3(1, 1, 4)), 0));
                    uint4 _405 = (_403 / uint4(1u, 1u, 16u, 1u)) + uint4(1u, 1u, 0u, 0u);
                    _132[_393][_394][_395] = int(ScratchBuffer._m0[(((((16u * _405.x) + (30752u * _405.y)) + (33273664u * _405.z)) + (66547328u * _405.w)) + (_403.z % 16u)) >> 2u]);
                    _388++;
                    continue;
                }
            }
        }
        uint _426;
        _426 = 0u;
        spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<int, 16>, 1>, 1> _131;
        spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<int4, 1>, 1>, 1> _136;
        spvUnsafeArray<int2, 4> _138;
        for (; _426 < uint(16 + _164); _426++)
        {
            uint _441 = ((4u * uint(_149.z + (int(_426) * 4))) + 18432u) >> 2u;
            _136[0u][0u][0u] = int4(uint4(InitializerBuffer._m0[_441], InitializerBuffer._m0[_441 + 1u], InitializerBuffer._m0[_441 + 2u], InitializerBuffer._m0[_441 + 3u]));
            uint _457;
            _457 = 0u;
            for (; _457 < 1u; _457++)
            {
                uint _464;
                _464 = 0u;
                for (; _464 < 1u; _464++)
                {
                    uint _471;
                    _471 = 0u;
                    for (; _471 < 1u; _471++)
                    {
                        uint _478;
                        _478 = 0u;
                        for (; _478 < 32u; _478 += 8u)
                        {
                            uint _485;
                            _485 = 0u;
                            for (; _485 < 1u; _485++)
                            {
                                int3 _494 = int3(uint3(_485, _464, 0u));
                                int _498 = int(uint(int3(uint3(_471, _457, _478)).z) / 4u);
                                int _499 = _494.x;
                                int _500 = _494.y;
                                int2 _137 = int2(_132[_499][_500][_498], _132[_499][_500][_498 + 1]);
                                for (int _508 = 0; _508 < 4; )
                                {
                                    uint _522 = ((((2048u * (_471 + _457)) + _478) + (32u * ((_426 * 4u) + uint(_508)))) + 16384u) >> 2u;
                                    _138[_508] = int2(uint2(InitializerBuffer._m0[_522], InitializerBuffer._m0[_522 + 1u]));
                                    _508++;
                                    continue;
                                }
                                int _532;
                                _532 = 0;
                                for (; _532 < 4; _532++)
                                {
                                    for (int _539 = 0; _539 < 2; )
                                    {
                                        uint _544 = uint(_539);
                                        uint _551 = uint(_532);
                                        _136[_485][_464][0][_551] = reduce_add(int4(as_type<char4>(uint(_137[_544]))) * int4(as_type<char4>(uint(_138[_532][_544])))) + _136[_485][_464][0][_551];
                                        _539++;
                                        continue;
                                    }
                                }
                            }
                        }
                    }
                }
            }
            uint _557;
            _557 = 0u;
            for (; _557 < 1u; _557++)
            {
                uint _564;
                _564 = 0u;
                for (; _564 < 1u; _564++)
                {
                    for (uint _571 = 0u; _571 < 1u; )
                    {
                        _136[_557][_564][_571] = max(_136[_557][_564][_571], int4(0));
                        int4 _587 = ((_136[_557][_564][_571] + int4(63)) + ((_136[_557][_564][_571] >> int4(7)) & int4(1))) >> int4(7);
                        _131[int(_557)][int(_564)][((_571 + _426) * 4u) / 4u] = int((((uint(clamp(_587.x, -128, 127)) & 255u) | ((uint(clamp(_587.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_587.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_587.w, -128, 127)) & 255u) << 24u));
                        _571++;
                        continue;
                    }
                }
            }
        }
        uint _615;
        _615 = 0u;
        for (; _615 < 1u; _615++)
        {
            uint _622;
            _622 = 0u;
            for (; _622 < 1u; _622++)
            {
                for (uint _629 = 0u; _629 < 4u; )
                {
                    int _634 = int(_615);
                    int _635 = int(_622);
                    int _636 = int(_629);
                    uint4 _644 = uint4(int4(_158 + (int3(_634, _635, _636) * int3(1, 1, 4)), 0));
                    uint4 _646 = (_644 / uint4(1u, 1u, 16u, 1u)) + uint4(1u, 1u, 0u, 0u);
                    _132[_634][_635][_636] = int(ScratchBuffer._m0[(((((16u * _646.x) + (30752u * _646.y)) + (33273664u * _646.z)) + (66547328u * _646.w)) + (_644.z % 16u)) >> 2u]);
                    _629++;
                    continue;
                }
            }
        }
        uint _667;
        _667 = 0u;
        spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<int, 8>, 1>, 1> _130;
        spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<int4, 1>, 1>, 1> _139;
        spvUnsafeArray<int2, 4> _141;
        for (; _667 < uint(8 + _164); _667++)
        {
            int _676 = _149.z;
            uint _682 = ((4u * uint(_676 + (int(_667) * 4))) + 20736u) >> 2u;
            _139[0u][0u][0u] = int4(uint4(InitializerBuffer._m0[_682], InitializerBuffer._m0[_682 + 1u], InitializerBuffer._m0[_682 + 2u], InitializerBuffer._m0[_682 + 3u]));
            uint _698;
            _698 = 0u;
            for (; _698 < 1u; _698++)
            {
                uint _705;
                _705 = 0u;
                for (; _705 < 1u; _705++)
                {
                    uint _712;
                    _712 = 0u;
                    for (; _712 < 1u; _712++)
                    {
                        uint _719;
                        _719 = 0u;
                        for (; _719 < 64u; _719 += 8u)
                        {
                            uint _726;
                            _726 = 0u;
                            for (; _726 < 1u; _726++)
                            {
                                int3 _735 = int3(uint3(_726, _705, 0u));
                                int _739 = int(uint(int3(uint3(_712, _698, _719)).z) / 4u);
                                int _740 = _735.x;
                                int _741 = _735.y;
                                int2 _140 = int2(_131[_740][_741][_739], _131[_740][_741][_739 + 1]);
                                for (int _749 = 0; _749 < 4; )
                                {
                                    uint _763 = ((((2048u * (_712 + _698)) + _719) + (64u * ((_667 * 4u) + uint(_749)))) + 18688u) >> 2u;
                                    _141[_749] = int2(uint2(InitializerBuffer._m0[_763], InitializerBuffer._m0[_763 + 1u]));
                                    _749++;
                                    continue;
                                }
                                int _773;
                                _773 = 0;
                                for (; _773 < 4; _773++)
                                {
                                    for (int _780 = 0; _780 < 2; )
                                    {
                                        uint _785 = uint(_780);
                                        uint _792 = uint(_773);
                                        _139[_726][_705][0][_792] = reduce_add(int4(as_type<char4>(uint(_140[_785]))) * int4(as_type<char4>(uint(_141[_773][_785])))) + _139[_726][_705][0][_792];
                                        _780++;
                                        continue;
                                    }
                                }
                            }
                        }
                    }
                }
            }
            uint _798;
            _798 = 0u;
            for (; _798 < 1u; _798++)
            {
                uint _805;
                _805 = 0u;
                for (; _805 < 1u; _805++)
                {
                    for (uint _812 = 0u; _812 < 1u; )
                    {
                        uint _819 = 4u * (_812 + _667);
                        int _824 = int(_798);
                        int _825 = int(_805);
                        int _827 = int(_819 / 4u);
                        uint _830 = uint(_132[_824][_825][_827]);
                        int4 _850 = int4(rint(((float4(int4(int(_830 << 24u) >> 24, int(_830 << 16u) >> 24, int(_830 << 8u) >> 24, _132[_824][_825][_827] >> 24)) * (((uint(_676) + _819) < 16u) ? 0.03125 : 0.0625)) + (float4(_139[_798][_805][_812]) * 0.00048828125)) * 16.0));
                        _130[_824][_825][_827] = int((((uint(clamp(_850.x, -128, 127)) & 255u) | ((uint(clamp(_850.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_850.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_850.w, -128, 127)) & 255u) << 24u));
                        _812++;
                        continue;
                    }
                }
            }
        }
        if (any(_151 >= CsTensorSizes.tensorSizes[4].xy))
        {
            break;
        }
        int3 _886 = int3(uint3(uint(_156), uint(_149.y), 0u) * uint3(2u, 2u, 1u));
        uint _888;
        _888 = 0u;
        spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<int4, 1>, 1>, 4>, 1>, 1> _142;
        spvUnsafeArray<int2, 4> _144;
        uint _892;
        for (;;)
        {
            _892 = uint(2 + _164);
            if (_888 < _892)
            {
                uint _897;
                _897 = 0u;
                for (; _897 < _892; _897++)
                {
                    int _903 = _149.z;
                    uint _907 = ((4u * uint(_903)) + 22912u) >> 2u;
                    _142[0u][0u][0u][0u][0u] = int4(uint4(InitializerBuffer._m0[_907], InitializerBuffer._m0[_907 + 1u], InitializerBuffer._m0[_907 + 2u], InitializerBuffer._m0[_907 + 3u]));
                    uint _926 = ((4u * uint(_903 + 4)) + 22912u) >> 2u;
                    _142[0u][0u][1u][0u][0u] = int4(uint4(InitializerBuffer._m0[_926], InitializerBuffer._m0[_926 + 1u], InitializerBuffer._m0[_926 + 2u], InitializerBuffer._m0[_926 + 3u]));
                    uint _945 = ((4u * uint(_903 + 8)) + 22912u) >> 2u;
                    _142[0u][0u][2u][0u][0u] = int4(uint4(InitializerBuffer._m0[_945], InitializerBuffer._m0[_945 + 1u], InitializerBuffer._m0[_945 + 2u], InitializerBuffer._m0[_945 + 3u]));
                    uint _964 = ((4u * uint(_903 + 12)) + 22912u) >> 2u;
                    _142[0u][0u][3u][0u][0u] = int4(uint4(InitializerBuffer._m0[_964], InitializerBuffer._m0[_964 + 1u], InitializerBuffer._m0[_964 + 2u], InitializerBuffer._m0[_964 + 3u]));
                    int _979 = int(_897);
                    int _980 = int(_888);
                    int3 _981 = int3(_979, _980, 0);
                    int3 _982 = _886 + _981;
                    uint4 _988 = uint4(int4(_982, 0)) + uint4(1u, 1u, 0u, 0u);
                    uint _1000 = (((((16u * _988.x) + (61472u * _988.y)) + _988.z) + (132902464u * _988.w)) + 132902464u) >> 2u;
                    uint4 _1010 = uint4(int4(_982 + int3(0, 0, 4), 0)) + uint4(1u, 1u, 0u, 0u);
                    uint _1022 = (((((16u * _1010.x) + (61472u * _1010.y)) + _1010.z) + (132902464u * _1010.w)) + 132902464u) >> 2u;
                    uint _1024 = ScratchBuffer._m0[_1022];
                    uint4 _1032 = uint4(int4(_982 + int3(0, 0, 8), 0)) + uint4(1u, 1u, 0u, 0u);
                    uint _1044 = (((((16u * _1032.x) + (61472u * _1032.y)) + _1032.z) + (132902464u * _1032.w)) + 132902464u) >> 2u;
                    uint _1046 = ScratchBuffer._m0[_1044];
                    uint4 _1054 = uint4(int4(_982 + int3(0, 0, 12), 0)) + uint4(1u, 1u, 0u, 0u);
                    uint _1066 = (((((16u * _1054.x) + (61472u * _1054.y)) + _1054.z) + (132902464u * _1054.w)) + 132902464u) >> 2u;
                    uint _1068 = ScratchBuffer._m0[_1066];
                    uint _1071;
                    _1071 = 0u;
                    for (; _1071 < 4u; _1071++)
                    {
                        uint _1078;
                        _1078 = 0u;
                        for (; _1078 < 1u; _1078++)
                        {
                            uint _1085;
                            _1085 = 0u;
                            for (; _1085 < 1u; _1085++)
                            {
                                uint _1092;
                                _1092 = 0u;
                                for (; _1092 < 32u; _1092 += 8u)
                                {
                                    int3 _1101 = int3(uint3(_1085, _1078, 0u));
                                    int _1105 = int(uint(int3(uint3(0u, 0u, _1092)).z) / 4u);
                                    int _1106 = _1101.x;
                                    int _1107 = _1101.y;
                                    int2 _143 = int2(_130[_1106][_1107][_1105], _130[_1106][_1107][_1105 + 1]);
                                    for (int _1115 = 0; _1115 < 4; )
                                    {
                                        uint _1130 = (((((512u * _897) + (1024u * _888)) + (32u * ((_1071 * 4u) + uint(_1115)))) + _1092) + 20864u) >> 2u;
                                        _144[_1115] = int2(uint2(InitializerBuffer._m0[_1130], InitializerBuffer._m0[_1130 + 1u]));
                                        _1115++;
                                        continue;
                                    }
                                    int _1140;
                                    _1140 = 0;
                                    for (; _1140 < 4; _1140++)
                                    {
                                        for (int _1147 = 0; _1147 < 2; )
                                        {
                                            uint _1152 = uint(_1147);
                                            uint _1159 = uint(_1140);
                                            _142[_1085][_1078][_1071][0][0][_1159] = reduce_add(int4(as_type<char4>(uint(_143[_1152]))) * int4(as_type<char4>(uint(_144[_1140][_1152])))) + _142[_1085][_1078][_1071][0][0][_1159];
                                            _1147++;
                                            continue;
                                        }
                                    }
                                }
                            }
                        }
                    }
                    int3 _1185 = _886 + (_981 * int3(1, 1, 4));
                    bool _1189 = all(uint2(_1185.xy) < uint2(3840u, 2160u));
                    int4 _1191 = select(int4(0), int4(rint(((float4(int4(int(ScratchBuffer._m0[_1000] << 24u) >> 24, int(ScratchBuffer._m0[_1000] << 16u) >> 24, int(ScratchBuffer._m0[_1000] << 8u) >> 24, int(ScratchBuffer._m0[_1000]) >> 24)) * 0.03125) + (float4(_142[0u][0u][0u][0u][0u]) * 0.000244140625)) * 16.0)), bool4(_1189));
                    uint4 _1219 = uint4(int4(_1185, 0)) + uint4(1u, 1u, 0u, 0u);
                    ScratchBuffer._m0[uint((!_1189) ? 134217728 : int(((((16u * _1219.x) + (61472u * _1219.y)) + _1219.z) + (132902464u * _1219.w)) + 265804928u)) >> 2u] = (((uint(clamp(_1191.x, -128, 127)) & 255u) | ((uint(clamp(_1191.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1191.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1191.w, -128, 127)) & 255u) << 24u);
                    int3 _1259 = _886 + (int3(_979, _980, 1) * int3(1, 1, 4));
                    bool _1263 = all(uint2(_1259.xy) < uint2(3840u, 2160u));
                    int4 _1265 = select(int4(0), int4(rint(((float4(int4(int(_1024 << 24u) >> 24, int(_1024 << 16u) >> 24, int(_1024 << 8u) >> 24, int(_1024) >> 24)) * 0.03125) + (float4(_142[0u][0u][1u][0u][0u]) * 0.000244140625)) * 16.0)), bool4(_1263));
                    uint4 _1293 = uint4(int4(_1259, 0)) + uint4(1u, 1u, 0u, 0u);
                    ScratchBuffer._m0[uint((!_1263) ? 134217728 : int(((((16u * _1293.x) + (61472u * _1293.y)) + _1293.z) + (132902464u * _1293.w)) + 265804928u)) >> 2u] = (((uint(clamp(_1265.x, -128, 127)) & 255u) | ((uint(clamp(_1265.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1265.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1265.w, -128, 127)) & 255u) << 24u);
                    int3 _1333 = _886 + (int3(_979, _980, 2) * int3(1, 1, 4));
                    bool _1337 = all(uint2(_1333.xy) < uint2(3840u, 2160u));
                    int4 _1339 = select(int4(0), int4(rint(((float4(int4(int(_1046 << 24u) >> 24, int(_1046 << 16u) >> 24, int(_1046 << 8u) >> 24, int(_1046) >> 24)) * 0.03125) + (float4(_142[0u][0u][2u][0u][0u]) * 0.000244140625)) * 16.0)), bool4(_1337));
                    uint4 _1367 = uint4(int4(_1333, 0)) + uint4(1u, 1u, 0u, 0u);
                    ScratchBuffer._m0[uint((!_1337) ? 134217728 : int(((((16u * _1367.x) + (61472u * _1367.y)) + _1367.z) + (132902464u * _1367.w)) + 265804928u)) >> 2u] = (((uint(clamp(_1339.x, -128, 127)) & 255u) | ((uint(clamp(_1339.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1339.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1339.w, -128, 127)) & 255u) << 24u);
                    int3 _1407 = _886 + (int3(_979, _980, 3) * int3(1, 1, 4));
                    bool _1411 = all(uint2(_1407.xy) < uint2(3840u, 2160u));
                    int4 _1413 = select(int4(0), int4(rint(((float4(int4(int(_1068 << 24u) >> 24, int(_1068 << 16u) >> 24, int(_1068 << 8u) >> 24, int(_1068) >> 24)) * 0.03125) + (float4(_142[0u][0u][3u][0u][0u]) * 0.000244140625)) * 16.0)), bool4(_1411));
                    uint4 _1441 = uint4(int4(_1407, 0)) + uint4(1u, 1u, 0u, 0u);
                    ScratchBuffer._m0[uint((!_1411) ? 134217728 : int(((((16u * _1441.x) + (61472u * _1441.y)) + _1441.z) + (132902464u * _1441.w)) + 265804928u)) >> 2u] = (((uint(clamp(_1413.x, -128, 127)) & 255u) | ((uint(clamp(_1413.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1413.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1413.w, -128, 127)) & 255u) << 24u);
                }
                _888++;
                continue;
            }
            else
            {
                break;
            }
        }
        break;
    } while(false);
}

