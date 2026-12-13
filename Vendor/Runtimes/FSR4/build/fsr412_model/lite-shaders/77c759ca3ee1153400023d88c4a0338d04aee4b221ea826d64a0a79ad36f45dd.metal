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

kernel void fsr4_model_v07_fp8_no_scale_pass0_post(device type_RWByteAddressBuffer& ScratchBuffer [[buffer(0)]], constant type_CsTensorSizes& CsTensorSizes [[buffer(1)]], uint3 gl_GlobalInvocationID [[thread_position_in_grid]])
{
    do
    {
        int _129;
        do
        {
            uint2 _56 = min((uint2(3841u, 2161u) - CsTensorSizes.tensorSizes[0].xy), uint2(5u, 1u));
            uint _57 = _56.x;
            uint2 _62 = (uint2(1u) + CsTensorSizes.tensorSizes[0].xy) + uint4(_57, _56.y, 0u, 0u).xy;
            uint _63 = _62.x;
            uint _67 = _63 + CsTensorSizes.tensorSizes[0].y;
            uint _68 = _67 + (CsTensorSizes.tensorSizes[0].y * _57);
            if (gl_GlobalInvocationID.x >= (_68 + (_63 * _56.y)))
            {
                _129 = -1;
                break;
            }
            int _108;
            int _109;
            int4 _110;
            if (gl_GlobalInvocationID.x < _63)
            {
                _108 = int(_63);
                _109 = int(gl_GlobalInvocationID.x);
                _110 = int4(0);
            }
            else
            {
                int _105;
                int _106;
                int4 _107;
                if (gl_GlobalInvocationID.x < _67)
                {
                    _105 = 1;
                    _106 = int(gl_GlobalInvocationID.x - _63);
                    _107 = int4(0, 1, 0, 0);
                }
                else
                {
                    int _102;
                    int _103;
                    int4 _104;
                    if (gl_GlobalInvocationID.x < _68)
                    {
                        _102 = int(_57);
                        _103 = int(gl_GlobalInvocationID.x - _67);
                        _104 = int4(int(CsTensorSizes.tensorSizes[0].x + 1u), 1, 0, 0);
                    }
                    else
                    {
                        _102 = int(_63);
                        _103 = int(gl_GlobalInvocationID.x - _68);
                        _104 = int4(0, int(1u + CsTensorSizes.tensorSizes[0].y), 0, 0);
                    }
                    _105 = _102;
                    _106 = _103;
                    _107 = _104;
                }
                _108 = _105;
                _109 = _106;
                _110 = _107;
            }
            uint4 _117 = uint4((_110 + int4(_109 - _108 * (_109 / _108), _109 / _108, 0, 0)) + int4(-1, -1, 0, 0)) + uint4(1u, 1u, 0u, 0u);
            _129 = int((((16u * _117.x) + (61472u * _117.y)) + _117.z) + (132902464u * _117.w));
            break;
        } while(false);
        if (_129 < 0)
        {
            break;
        }
        uint _134 = uint(_129) >> 2u;
        ScratchBuffer._m0[_134] = 0u;
        ScratchBuffer._m0[_134 + 1u] = 0u;
        ScratchBuffer._m0[_134 + 2u] = 0u;
        ScratchBuffer._m0[_134 + 3u] = 0u;
        break;
    } while(false);
}

