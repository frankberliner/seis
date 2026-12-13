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

kernel void fsr4_model_v07_fp8_no_scale_pass1_post(device type_RWByteAddressBuffer& ScratchBuffer [[buffer(0)]], constant type_CsTensorSizes& CsTensorSizes [[buffer(1)]], uint3 gl_GlobalInvocationID [[thread_position_in_grid]])
{
    do
    {
        int _140;
        do
        {
            uint2 _61 = min((uint2(1921u, 1081u) - CsTensorSizes.tensorSizes[3].xy), uint2(5u, 1u));
            uint _62 = _61.x;
            uint2 _67 = (uint2(1u) + CsTensorSizes.tensorSizes[3].xy) + uint4(_62, _61.y, 0u, 0u).xy;
            uint _68 = _67.x;
            uint _72 = _68 + CsTensorSizes.tensorSizes[3].y;
            uint _73 = _72 + (CsTensorSizes.tensorSizes[3].y * _62);
            if (gl_GlobalInvocationID.x >= (_73 + (_68 * _61.y)))
            {
                _140 = -1;
                break;
            }
            int _113;
            int _114;
            int4 _115;
            if (gl_GlobalInvocationID.x < _68)
            {
                _113 = int(_68);
                _114 = int(gl_GlobalInvocationID.x);
                _115 = int4(0);
            }
            else
            {
                int _110;
                int _111;
                int4 _112;
                if (gl_GlobalInvocationID.x < _72)
                {
                    _110 = 1;
                    _111 = int(gl_GlobalInvocationID.x - _68);
                    _112 = int4(0, 1, 0, 0);
                }
                else
                {
                    int _107;
                    int _108;
                    int4 _109;
                    if (gl_GlobalInvocationID.x < _73)
                    {
                        _107 = int(_62);
                        _108 = int(gl_GlobalInvocationID.x - _72);
                        _109 = int4(int(CsTensorSizes.tensorSizes[3].x + 1u), 1, 0, 0);
                    }
                    else
                    {
                        _107 = int(_68);
                        _108 = int(gl_GlobalInvocationID.x - _73);
                        _109 = int4(0, int(1u + CsTensorSizes.tensorSizes[3].y), 0, 0);
                    }
                    _110 = _107;
                    _111 = _108;
                    _112 = _109;
                }
                _113 = _110;
                _114 = _111;
                _115 = _112;
            }
            uint4 _121 = uint4((_115 + int4(_114 - _113 * (_114 / _113), _114 / _113, 0, 0)) + int4(-1, -1, 0, 0));
            uint4 _123 = (_121 / uint4(1u, 1u, 16u, 1u)) + uint4(1u, 1u, 0u, 0u);
            _140 = int((((((16u * _123.x) + (30752u * _123.y)) + (33273664u * _123.z)) + (66547328u * _123.w)) + (_121.z % 16u)) + 265804928u);
            break;
        } while(false);
        if (_140 < 0)
        {
            break;
        }
        uint _145 = uint(_140) >> 2u;
        ScratchBuffer._m0[_145] = 0u;
        ScratchBuffer._m0[_145 + 1u] = 0u;
        ScratchBuffer._m0[_145 + 2u] = 0u;
        ScratchBuffer._m0[_145 + 3u] = 0u;
        uint _155 = uint(_140 + 33273664) >> 2u;
        ScratchBuffer._m0[_155] = 0u;
        ScratchBuffer._m0[_155 + 1u] = 0u;
        ScratchBuffer._m0[_155 + 2u] = 0u;
        ScratchBuffer._m0[_155 + 3u] = 0u;
        break;
    } while(false);
}

