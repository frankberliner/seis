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

kernel void fsr4_model_v07_fp8_no_scale_pass3_post(device type_RWByteAddressBuffer& ScratchBuffer [[buffer(0)]], constant type_CsTensorSizes& CsTensorSizes [[buffer(1)]], uint3 gl_GlobalInvocationID [[thread_position_in_grid]])
{
    do
    {
        int _132;
        do
        {
            uint2 _58 = min((uint2(3841u, 2161u) - CsTensorSizes.tensorSizes[5].xy), uint2(5u, 1u));
            uint _59 = _58.x;
            uint2 _64 = (uint2(1u) + CsTensorSizes.tensorSizes[5].xy) + uint4(_59, _58.y, 0u, 0u).xy;
            uint _65 = _64.x;
            uint _69 = _65 + CsTensorSizes.tensorSizes[5].y;
            uint _70 = _69 + (CsTensorSizes.tensorSizes[5].y * _59);
            if (gl_GlobalInvocationID.x >= (_70 + (_65 * _58.y)))
            {
                _132 = -1;
                break;
            }
            int _110;
            int _111;
            int4 _112;
            if (gl_GlobalInvocationID.x < _65)
            {
                _110 = int(_65);
                _111 = int(gl_GlobalInvocationID.x);
                _112 = int4(0);
            }
            else
            {
                int _107;
                int _108;
                int4 _109;
                if (gl_GlobalInvocationID.x < _69)
                {
                    _107 = 1;
                    _108 = int(gl_GlobalInvocationID.x - _65);
                    _109 = int4(0, 1, 0, 0);
                }
                else
                {
                    int _104;
                    int _105;
                    int4 _106;
                    if (gl_GlobalInvocationID.x < _70)
                    {
                        _104 = int(_59);
                        _105 = int(gl_GlobalInvocationID.x - _69);
                        _106 = int4(int(CsTensorSizes.tensorSizes[5].x + 1u), 1, 0, 0);
                    }
                    else
                    {
                        _104 = int(_65);
                        _105 = int(gl_GlobalInvocationID.x - _70);
                        _106 = int4(0, int(1u + CsTensorSizes.tensorSizes[5].y), 0, 0);
                    }
                    _107 = _104;
                    _108 = _105;
                    _109 = _106;
                }
                _110 = _107;
                _111 = _108;
                _112 = _109;
            }
            uint4 _119 = uint4((_112 + int4(_111 - _110 * (_111 / _110), _111 / _110, 0, 0)) + int4(-1, -1, 0, 0)) + uint4(1u, 1u, 0u, 0u);
            _132 = int(((((16u * _119.x) + (61472u * _119.y)) + _119.z) + (132902464u * _119.w)) + 265804928u);
            break;
        } while(false);
        if (_132 < 0)
        {
            break;
        }
        uint _137 = uint(_132) >> 2u;
        ScratchBuffer._m0[_137] = 0u;
        ScratchBuffer._m0[_137 + 1u] = 0u;
        ScratchBuffer._m0[_137 + 2u] = 0u;
        ScratchBuffer._m0[_137 + 3u] = 0u;
        break;
    } while(false);
}

