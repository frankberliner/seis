#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct type_RWByteAddressBuffer
{
    uint _m0[1];
};

struct type_CsTensorSizes
{
    uint4 tensorSizes[9];
};

kernel void fsr4_model_v07_fp8_no_scale_pass2_post(device type_RWByteAddressBuffer& ScratchBuffer [[buffer(0)]], constant type_CsTensorSizes& CsTensorSizes [[buffer(1)]], uint3 gl_GlobalInvocationID [[thread_position_in_grid]])
{
    do
    {
        int _138;
        do
        {
            uint2 _60 = min((uint2(1921u, 1081u) - CsTensorSizes.tensorSizes[4].xy), uint2(5u, 1u));
            uint _61 = _60.x;
            uint2 _66 = (uint2(1u) + CsTensorSizes.tensorSizes[4].xy) + uint4(_61, _60.y, 0u, 0u).xy;
            uint _67 = _66.x;
            uint _71 = _67 + CsTensorSizes.tensorSizes[4].y;
            uint _72 = _71 + (CsTensorSizes.tensorSizes[4].y * _61);
            if (gl_GlobalInvocationID.x >= (_72 + (_67 * _60.y)))
            {
                _138 = -1;
                break;
            }
            int _112;
            int _113;
            int4 _114;
            if (gl_GlobalInvocationID.x < _67)
            {
                _112 = int(_67);
                _113 = int(gl_GlobalInvocationID.x);
                _114 = int4(0);
            }
            else
            {
                int _109;
                int _110;
                int4 _111;
                if (gl_GlobalInvocationID.x < _71)
                {
                    _109 = 1;
                    _110 = int(gl_GlobalInvocationID.x - _67);
                    _111 = int4(0, 1, 0, 0);
                }
                else
                {
                    int _106;
                    int _107;
                    int4 _108;
                    if (gl_GlobalInvocationID.x < _72)
                    {
                        _106 = int(_61);
                        _107 = int(gl_GlobalInvocationID.x - _71);
                        _108 = int4(int(CsTensorSizes.tensorSizes[4].x + 1u), 1, 0, 0);
                    }
                    else
                    {
                        _106 = int(_67);
                        _107 = int(gl_GlobalInvocationID.x - _72);
                        _108 = int4(0, int(1u + CsTensorSizes.tensorSizes[4].y), 0, 0);
                    }
                    _109 = _106;
                    _110 = _107;
                    _111 = _108;
                }
                _112 = _109;
                _113 = _110;
                _114 = _111;
            }
            uint4 _120 = uint4((_114 + int4(_113 - _112 * (_113 / _112), _113 / _112, 0, 0)) + int4(-1, -1, 0, 0));
            uint4 _122 = (_120 / uint4(1u, 1u, 16u, 1u)) + uint4(1u, 1u, 0u, 0u);
            _138 = int(((((16u * _122.x) + (30752u * _122.y)) + (33273664u * _122.z)) + (66547328u * _122.w)) + (_120.z % 16u));
            break;
        } while(false);
        if (_138 < 0)
        {
            break;
        }
        uint _143 = uint(_138) >> 2u;
        ScratchBuffer._m0[_143] = 0u;
        ScratchBuffer._m0[_143 + 1u] = 0u;
        ScratchBuffer._m0[_143 + 2u] = 0u;
        ScratchBuffer._m0[_143 + 3u] = 0u;
        uint _153 = uint(_138 + 33273664) >> 2u;
        ScratchBuffer._m0[_153] = 0u;
        ScratchBuffer._m0[_153 + 1u] = 0u;
        ScratchBuffer._m0[_153 + 2u] = 0u;
        ScratchBuffer._m0[_153 + 3u] = 0u;
        break;
    } while(false);
}

