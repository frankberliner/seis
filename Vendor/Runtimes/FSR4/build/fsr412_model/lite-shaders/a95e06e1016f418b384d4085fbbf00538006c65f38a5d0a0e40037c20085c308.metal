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
        int3 _147 = int3(gl_GlobalInvocationID * uint3(1u, 1u, 32u));
        uint2 _149 = uint2(_147.xy);
        if (any(_149 >= uint2(1920u, 1080u)))
        {
            break;
        }
        int _154 = _147.x;
        int3 _156 = int3(_154, _147.y, 0);
        int3 _159 = int3(uint3(_156) - uint3(1u, 1u, 0u));
        int _162 = int(gl_WorkGroupID.z);
        uint _164;
        _164 = 0u;
        spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<int, 8>, 1>, 1> _130;
        spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<int4, 1>, 1>, 1> _131;
        spvUnsafeArray<int2, 4> _133;
        for (; _164 < uint(4 + _162); _164++)
        {
            uint _179 = ((4u * uint(_147.z + (int(_164) * 4))) + 16256u) >> 2u;
            _131[0u][0u][0u] = int4(uint4(InitializerBuffer._m0[_179], InitializerBuffer._m0[_179 + 1u], InitializerBuffer._m0[_179 + 2u], InitializerBuffer._m0[_179 + 3u]));
            uint _195;
            _195 = 0u;
            for (; _195 < 3u; _195++)
            {
                uint _202;
                _202 = 0u;
                for (; _202 < 1u; _202++)
                {
                    uint _209;
                    _209 = 0u;
                    for (; _209 < 3u; _209++)
                    {
                        uint _216;
                        _216 = 0u;
                        for (; _216 < 16u; _216 += 8u)
                        {
                            uint _223;
                            _223 = 0u;
                            for (; _223 < 1u; _223++)
                            {
                                uint4 _240 = uint4(int4((_159 + int3(uint3(_209, _195, _216))) + (int3(uint3(_223, _202, 0u)) * int3(1, 1, 4)), 0));
                                uint4 _242 = (_240 / uint4(1u, 1u, 16u, 1u)) + uint4(1u, 1u, 0u, 0u);
                                uint _257 = (((((16u * _242.x) + (30752u * _242.y)) + (33273664u * _242.z)) + (66547328u * _242.w)) + (_240.z % 16u)) >> 2u;
                                int2 _132 = int2(uint2(ScratchBuffer._m0[_257], ScratchBuffer._m0[_257 + 1u]));
                                for (int _266 = 0; _266 < 4; )
                                {
                                    uint _281 = (((((256u * _209) + (768u * _195)) + _216) + (16u * ((_164 * 4u) + uint(_266)))) + 13952u) >> 2u;
                                    _133[_266] = int2(uint2(InitializerBuffer._m0[_281], InitializerBuffer._m0[_281 + 1u]));
                                    _266++;
                                    continue;
                                }
                                int _291;
                                _291 = 0;
                                for (; _291 < 4; _291++)
                                {
                                    for (int _298 = 0; _298 < 2; )
                                    {
                                        uint _303 = uint(_298);
                                        uint _310 = uint(_291);
                                        _131[_223][_202][0][_310] = reduce_add(int4(as_type<char4>(uint(_132[_303]))) * int4(as_type<char4>(uint(_133[_291][_303])))) + _131[_223][_202][0][_310];
                                        _298++;
                                        continue;
                                    }
                                }
                            }
                        }
                    }
                }
            }
            uint _316;
            _316 = 0u;
            for (; _316 < 1u; _316++)
            {
                uint _323;
                _323 = 0u;
                for (; _323 < 1u; _323++)
                {
                    for (uint _330 = 0u; _330 < 1u; )
                    {
                        int4 _344 = ((_131[_316][_323][_330] + int4(127)) + ((_131[_316][_323][_330] >> int4(8)) & int4(1))) >> int4(8);
                        _130[int(_316)][int(_323)][((_330 + _164) * 4u) / 4u] = int((((uint(clamp(_344.x, -128, 127)) & 255u) | ((uint(clamp(_344.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_344.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_344.w, -128, 127)) & 255u) << 24u));
                        _330++;
                        continue;
                    }
                }
            }
        }
        uint _372;
        _372 = 0u;
        for (; _372 < 1u; _372++)
        {
            uint _379;
            _379 = 0u;
            for (; _379 < 1u; _379++)
            {
                for (uint _386 = 4u; _386 < 8u; )
                {
                    int _391 = int(_372);
                    int _392 = int(_379);
                    int _393 = int(_386);
                    uint4 _401 = uint4(int4(_156 + (int3(_391, _392, _393) * int3(1, 1, 4)), 0));
                    uint4 _403 = (_401 / uint4(1u, 1u, 16u, 1u)) + uint4(1u, 1u, 0u, 0u);
                    _130[_391][_392][_393] = int(ScratchBuffer._m0[(((((16u * _403.x) + (30752u * _403.y)) + (33273664u * _403.z)) + (66547328u * _403.w)) + (_401.z % 16u)) >> 2u]);
                    _386++;
                    continue;
                }
            }
        }
        uint _424;
        _424 = 0u;
        spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<int, 16>, 1>, 1> _129;
        spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<int4, 1>, 1>, 1> _134;
        spvUnsafeArray<int2, 4> _136;
        for (; _424 < uint(16 + _162); _424++)
        {
            uint _439 = ((4u * uint(_147.z + (int(_424) * 4))) + 18432u) >> 2u;
            _134[0u][0u][0u] = int4(uint4(InitializerBuffer._m0[_439], InitializerBuffer._m0[_439 + 1u], InitializerBuffer._m0[_439 + 2u], InitializerBuffer._m0[_439 + 3u]));
            uint _455;
            _455 = 0u;
            for (; _455 < 1u; _455++)
            {
                uint _462;
                _462 = 0u;
                for (; _462 < 1u; _462++)
                {
                    uint _469;
                    _469 = 0u;
                    for (; _469 < 1u; _469++)
                    {
                        uint _476;
                        _476 = 0u;
                        for (; _476 < 32u; _476 += 8u)
                        {
                            uint _483;
                            _483 = 0u;
                            for (; _483 < 1u; _483++)
                            {
                                int3 _492 = int3(uint3(_483, _462, 0u));
                                int _496 = int(uint(int3(uint3(_469, _455, _476)).z) / 4u);
                                int _497 = _492.x;
                                int _498 = _492.y;
                                int2 _135 = int2(_130[_497][_498][_496], _130[_497][_498][_496 + 1]);
                                for (int _506 = 0; _506 < 4; )
                                {
                                    uint _520 = ((((2048u * (_469 + _455)) + _476) + (32u * ((_424 * 4u) + uint(_506)))) + 16384u) >> 2u;
                                    _136[_506] = int2(uint2(InitializerBuffer._m0[_520], InitializerBuffer._m0[_520 + 1u]));
                                    _506++;
                                    continue;
                                }
                                int _530;
                                _530 = 0;
                                for (; _530 < 4; _530++)
                                {
                                    for (int _537 = 0; _537 < 2; )
                                    {
                                        uint _542 = uint(_537);
                                        uint _549 = uint(_530);
                                        _134[_483][_462][0][_549] = reduce_add(int4(as_type<char4>(uint(_135[_542]))) * int4(as_type<char4>(uint(_136[_530][_542])))) + _134[_483][_462][0][_549];
                                        _537++;
                                        continue;
                                    }
                                }
                            }
                        }
                    }
                }
            }
            uint _555;
            _555 = 0u;
            for (; _555 < 1u; _555++)
            {
                uint _562;
                _562 = 0u;
                for (; _562 < 1u; _562++)
                {
                    for (uint _569 = 0u; _569 < 1u; )
                    {
                        _134[_555][_562][_569] = max(_134[_555][_562][_569], int4(0));
                        int4 _585 = ((_134[_555][_562][_569] + int4(63)) + ((_134[_555][_562][_569] >> int4(7)) & int4(1))) >> int4(7);
                        _129[int(_555)][int(_562)][((_569 + _424) * 4u) / 4u] = int((((uint(clamp(_585.x, -128, 127)) & 255u) | ((uint(clamp(_585.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_585.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_585.w, -128, 127)) & 255u) << 24u));
                        _569++;
                        continue;
                    }
                }
            }
        }
        uint _613;
        _613 = 0u;
        for (; _613 < 1u; _613++)
        {
            uint _620;
            _620 = 0u;
            for (; _620 < 1u; _620++)
            {
                for (uint _627 = 0u; _627 < 4u; )
                {
                    int _632 = int(_613);
                    int _633 = int(_620);
                    int _634 = int(_627);
                    uint4 _642 = uint4(int4(_156 + (int3(_632, _633, _634) * int3(1, 1, 4)), 0));
                    uint4 _644 = (_642 / uint4(1u, 1u, 16u, 1u)) + uint4(1u, 1u, 0u, 0u);
                    _130[_632][_633][_634] = int(ScratchBuffer._m0[(((((16u * _644.x) + (30752u * _644.y)) + (33273664u * _644.z)) + (66547328u * _644.w)) + (_642.z % 16u)) >> 2u]);
                    _627++;
                    continue;
                }
            }
        }
        uint _665;
        _665 = 0u;
        spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<int, 8>, 1>, 1> _128;
        spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<int4, 1>, 1>, 1> _137;
        spvUnsafeArray<int2, 4> _139;
        for (; _665 < uint(8 + _162); _665++)
        {
            int _674 = _147.z;
            uint _680 = ((4u * uint(_674 + (int(_665) * 4))) + 20736u) >> 2u;
            _137[0u][0u][0u] = int4(uint4(InitializerBuffer._m0[_680], InitializerBuffer._m0[_680 + 1u], InitializerBuffer._m0[_680 + 2u], InitializerBuffer._m0[_680 + 3u]));
            uint _696;
            _696 = 0u;
            for (; _696 < 1u; _696++)
            {
                uint _703;
                _703 = 0u;
                for (; _703 < 1u; _703++)
                {
                    uint _710;
                    _710 = 0u;
                    for (; _710 < 1u; _710++)
                    {
                        uint _717;
                        _717 = 0u;
                        for (; _717 < 64u; _717 += 8u)
                        {
                            uint _724;
                            _724 = 0u;
                            for (; _724 < 1u; _724++)
                            {
                                int3 _733 = int3(uint3(_724, _703, 0u));
                                int _737 = int(uint(int3(uint3(_710, _696, _717)).z) / 4u);
                                int _738 = _733.x;
                                int _739 = _733.y;
                                int2 _138 = int2(_129[_738][_739][_737], _129[_738][_739][_737 + 1]);
                                for (int _747 = 0; _747 < 4; )
                                {
                                    uint _761 = ((((2048u * (_710 + _696)) + _717) + (64u * ((_665 * 4u) + uint(_747)))) + 18688u) >> 2u;
                                    _139[_747] = int2(uint2(InitializerBuffer._m0[_761], InitializerBuffer._m0[_761 + 1u]));
                                    _747++;
                                    continue;
                                }
                                int _771;
                                _771 = 0;
                                for (; _771 < 4; _771++)
                                {
                                    for (int _778 = 0; _778 < 2; )
                                    {
                                        uint _783 = uint(_778);
                                        uint _790 = uint(_771);
                                        _137[_724][_703][0][_790] = reduce_add(int4(as_type<char4>(uint(_138[_783]))) * int4(as_type<char4>(uint(_139[_771][_783])))) + _137[_724][_703][0][_790];
                                        _778++;
                                        continue;
                                    }
                                }
                            }
                        }
                    }
                }
            }
            uint _796;
            _796 = 0u;
            for (; _796 < 1u; _796++)
            {
                uint _803;
                _803 = 0u;
                for (; _803 < 1u; _803++)
                {
                    for (uint _810 = 0u; _810 < 1u; )
                    {
                        uint _817 = 4u * (_810 + _665);
                        int _822 = int(_796);
                        int _823 = int(_803);
                        int _825 = int(_817 / 4u);
                        uint _828 = uint(_130[_822][_823][_825]);
                        int4 _848 = int4(rint(((float4(int4(int(_828 << 24u) >> 24, int(_828 << 16u) >> 24, int(_828 << 8u) >> 24, _130[_822][_823][_825] >> 24)) * (((uint(_674) + _817) < 16u) ? 0.03125 : 0.0625)) + (float4(_137[_796][_803][_810]) * 0.00048828125)) * 32.0));
                        _128[_822][_823][_825] = int((((uint(clamp(_848.x, -128, 127)) & 255u) | ((uint(clamp(_848.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_848.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_848.w, -128, 127)) & 255u) << 24u));
                        _810++;
                        continue;
                    }
                }
            }
        }
        if (any(_149 >= CsTensorSizes.tensorSizes[4].xy))
        {
            break;
        }
        int3 _884 = int3(uint3(uint(_154), uint(_147.y), 0u) * uint3(2u, 2u, 1u));
        uint _886;
        _886 = 0u;
        spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<int4, 1>, 1>, 4>, 1>, 1> _140;
        spvUnsafeArray<int2, 4> _142;
        uint _890;
        for (;;)
        {
            _890 = uint(2 + _162);
            if (_886 < _890)
            {
                uint _895;
                _895 = 0u;
                for (; _895 < _890; _895++)
                {
                    int _901 = _147.z;
                    uint _905 = ((4u * uint(_901)) + 22912u) >> 2u;
                    _140[0u][0u][0u][0u][0u] = int4(uint4(InitializerBuffer._m0[_905], InitializerBuffer._m0[_905 + 1u], InitializerBuffer._m0[_905 + 2u], InitializerBuffer._m0[_905 + 3u]));
                    uint _924 = ((4u * uint(_901 + 4)) + 22912u) >> 2u;
                    _140[0u][0u][1u][0u][0u] = int4(uint4(InitializerBuffer._m0[_924], InitializerBuffer._m0[_924 + 1u], InitializerBuffer._m0[_924 + 2u], InitializerBuffer._m0[_924 + 3u]));
                    uint _943 = ((4u * uint(_901 + 8)) + 22912u) >> 2u;
                    _140[0u][0u][2u][0u][0u] = int4(uint4(InitializerBuffer._m0[_943], InitializerBuffer._m0[_943 + 1u], InitializerBuffer._m0[_943 + 2u], InitializerBuffer._m0[_943 + 3u]));
                    uint _962 = ((4u * uint(_901 + 12)) + 22912u) >> 2u;
                    _140[0u][0u][3u][0u][0u] = int4(uint4(InitializerBuffer._m0[_962], InitializerBuffer._m0[_962 + 1u], InitializerBuffer._m0[_962 + 2u], InitializerBuffer._m0[_962 + 3u]));
                    int _977 = int(_895);
                    int _978 = int(_886);
                    int3 _979 = int3(_977, _978, 0);
                    int3 _980 = _884 + _979;
                    uint4 _986 = uint4(int4(_980, 0)) + uint4(1u, 1u, 0u, 0u);
                    uint _998 = (((((16u * _986.x) + (61472u * _986.y)) + _986.z) + (132902464u * _986.w)) + 132902464u) >> 2u;
                    uint4 _1008 = uint4(int4(_980 + int3(0, 0, 4), 0)) + uint4(1u, 1u, 0u, 0u);
                    uint _1020 = (((((16u * _1008.x) + (61472u * _1008.y)) + _1008.z) + (132902464u * _1008.w)) + 132902464u) >> 2u;
                    uint _1022 = ScratchBuffer._m0[_1020];
                    uint4 _1030 = uint4(int4(_980 + int3(0, 0, 8), 0)) + uint4(1u, 1u, 0u, 0u);
                    uint _1042 = (((((16u * _1030.x) + (61472u * _1030.y)) + _1030.z) + (132902464u * _1030.w)) + 132902464u) >> 2u;
                    uint _1044 = ScratchBuffer._m0[_1042];
                    uint4 _1052 = uint4(int4(_980 + int3(0, 0, 12), 0)) + uint4(1u, 1u, 0u, 0u);
                    uint _1064 = (((((16u * _1052.x) + (61472u * _1052.y)) + _1052.z) + (132902464u * _1052.w)) + 132902464u) >> 2u;
                    uint _1066 = ScratchBuffer._m0[_1064];
                    uint _1069;
                    _1069 = 0u;
                    for (; _1069 < 4u; _1069++)
                    {
                        uint _1076;
                        _1076 = 0u;
                        for (; _1076 < 1u; _1076++)
                        {
                            uint _1083;
                            _1083 = 0u;
                            for (; _1083 < 1u; _1083++)
                            {
                                uint _1090;
                                _1090 = 0u;
                                for (; _1090 < 32u; _1090 += 8u)
                                {
                                    int3 _1099 = int3(uint3(_1083, _1076, 0u));
                                    int _1103 = int(uint(int3(uint3(0u, 0u, _1090)).z) / 4u);
                                    int _1104 = _1099.x;
                                    int _1105 = _1099.y;
                                    int2 _141 = int2(_128[_1104][_1105][_1103], _128[_1104][_1105][_1103 + 1]);
                                    for (int _1113 = 0; _1113 < 4; )
                                    {
                                        uint _1128 = (((((512u * _895) + (1024u * _886)) + (32u * ((_1069 * 4u) + uint(_1113)))) + _1090) + 20864u) >> 2u;
                                        _142[_1113] = int2(uint2(InitializerBuffer._m0[_1128], InitializerBuffer._m0[_1128 + 1u]));
                                        _1113++;
                                        continue;
                                    }
                                    int _1138;
                                    _1138 = 0;
                                    for (; _1138 < 4; _1138++)
                                    {
                                        for (int _1145 = 0; _1145 < 2; )
                                        {
                                            uint _1150 = uint(_1145);
                                            uint _1157 = uint(_1138);
                                            _140[_1083][_1076][_1069][0][0][_1157] = reduce_add(int4(as_type<char4>(uint(_141[_1150]))) * int4(as_type<char4>(uint(_142[_1138][_1150])))) + _140[_1083][_1076][_1069][0][0][_1157];
                                            _1145++;
                                            continue;
                                        }
                                    }
                                }
                            }
                        }
                    }
                    int3 _1183 = _884 + (_979 * int3(1, 1, 4));
                    bool _1187 = all(uint2(_1183.xy) < uint2(3840u, 2160u));
                    int4 _1189 = select(int4(0), int4(rint(((float4(int4(int(ScratchBuffer._m0[_998] << 24u) >> 24, int(ScratchBuffer._m0[_998] << 16u) >> 24, int(ScratchBuffer._m0[_998] << 8u) >> 24, int(ScratchBuffer._m0[_998]) >> 24)) * 0.03125) + (float4(_140[0u][0u][0u][0u][0u]) * 0.0001220703125)) * 32.0)), bool4(_1187));
                    uint4 _1217 = uint4(int4(_1183, 0)) + uint4(1u, 1u, 0u, 0u);
                    ScratchBuffer._m0[uint((!_1187) ? 134217728 : int(((((16u * _1217.x) + (61472u * _1217.y)) + _1217.z) + (132902464u * _1217.w)) + 265804928u)) >> 2u] = (((uint(clamp(_1189.x, -128, 127)) & 255u) | ((uint(clamp(_1189.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1189.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1189.w, -128, 127)) & 255u) << 24u);
                    int3 _1257 = _884 + (int3(_977, _978, 1) * int3(1, 1, 4));
                    bool _1261 = all(uint2(_1257.xy) < uint2(3840u, 2160u));
                    int4 _1263 = select(int4(0), int4(rint(((float4(int4(int(_1022 << 24u) >> 24, int(_1022 << 16u) >> 24, int(_1022 << 8u) >> 24, int(_1022) >> 24)) * 0.03125) + (float4(_140[0u][0u][1u][0u][0u]) * 0.0001220703125)) * 32.0)), bool4(_1261));
                    uint4 _1291 = uint4(int4(_1257, 0)) + uint4(1u, 1u, 0u, 0u);
                    ScratchBuffer._m0[uint((!_1261) ? 134217728 : int(((((16u * _1291.x) + (61472u * _1291.y)) + _1291.z) + (132902464u * _1291.w)) + 265804928u)) >> 2u] = (((uint(clamp(_1263.x, -128, 127)) & 255u) | ((uint(clamp(_1263.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1263.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1263.w, -128, 127)) & 255u) << 24u);
                    int3 _1331 = _884 + (int3(_977, _978, 2) * int3(1, 1, 4));
                    bool _1335 = all(uint2(_1331.xy) < uint2(3840u, 2160u));
                    int4 _1337 = select(int4(0), int4(rint(((float4(int4(int(_1044 << 24u) >> 24, int(_1044 << 16u) >> 24, int(_1044 << 8u) >> 24, int(_1044) >> 24)) * 0.03125) + (float4(_140[0u][0u][2u][0u][0u]) * 0.0001220703125)) * 32.0)), bool4(_1335));
                    uint4 _1365 = uint4(int4(_1331, 0)) + uint4(1u, 1u, 0u, 0u);
                    ScratchBuffer._m0[uint((!_1335) ? 134217728 : int(((((16u * _1365.x) + (61472u * _1365.y)) + _1365.z) + (132902464u * _1365.w)) + 265804928u)) >> 2u] = (((uint(clamp(_1337.x, -128, 127)) & 255u) | ((uint(clamp(_1337.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1337.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1337.w, -128, 127)) & 255u) << 24u);
                    int3 _1405 = _884 + (int3(_977, _978, 3) * int3(1, 1, 4));
                    bool _1409 = all(uint2(_1405.xy) < uint2(3840u, 2160u));
                    int4 _1411 = select(int4(0), int4(rint(((float4(int4(int(_1066 << 24u) >> 24, int(_1066 << 16u) >> 24, int(_1066 << 8u) >> 24, int(_1066) >> 24)) * 0.03125) + (float4(_140[0u][0u][3u][0u][0u]) * 0.0001220703125)) * 32.0)), bool4(_1409));
                    uint4 _1439 = uint4(int4(_1405, 0)) + uint4(1u, 1u, 0u, 0u);
                    ScratchBuffer._m0[uint((!_1409) ? 134217728 : int(((((16u * _1439.x) + (61472u * _1439.y)) + _1439.z) + (132902464u * _1439.w)) + 265804928u)) >> 2u] = (((uint(clamp(_1411.x, -128, 127)) & 255u) | ((uint(clamp(_1411.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1411.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1411.w, -128, 127)) & 255u) << 24u);
                }
                _886++;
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

