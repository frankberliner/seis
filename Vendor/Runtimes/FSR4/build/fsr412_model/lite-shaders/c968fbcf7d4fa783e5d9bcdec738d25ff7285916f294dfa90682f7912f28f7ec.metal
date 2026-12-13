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
        int _131;
        do
        {
            uint2 _57 = min((uint2(3841u, 2161u) - CsTensorSizes.tensorSizes[2].xy), uint2(5u, 1u));
            uint _58 = _57.x;
            uint2 _63 = (uint2(1u) + CsTensorSizes.tensorSizes[2].xy) + uint4(_58, _57.y, 0u, 0u).xy;
            uint _64 = _63.x;
            uint _68 = _64 + CsTensorSizes.tensorSizes[2].y;
            uint _69 = _68 + (CsTensorSizes.tensorSizes[2].y * _58);
            if (gl_GlobalInvocationID.x >= (_69 + (_64 * _57.y)))
            {
                _131 = -1;
                break;
            }
            int _109;
            int _110;
            int4 _111;
            if (gl_GlobalInvocationID.x < _64)
            {
                _109 = int(_64);
                _110 = int(gl_GlobalInvocationID.x);
                _111 = int4(0);
            }
            else
            {
                int _106;
                int _107;
                int4 _108;
                if (gl_GlobalInvocationID.x < _68)
                {
                    _106 = 1;
                    _107 = int(gl_GlobalInvocationID.x - _64);
                    _108 = int4(0, 1, 0, 0);
                }
                else
                {
                    int _103;
                    int _104;
                    int4 _105;
                    if (gl_GlobalInvocationID.x < _69)
                    {
                        _103 = int(_58);
                        _104 = int(gl_GlobalInvocationID.x - _68);
                        _105 = int4(int(CsTensorSizes.tensorSizes[2].x + 1u), 1, 0, 0);
                    }
                    else
                    {
                        _103 = int(_64);
                        _104 = int(gl_GlobalInvocationID.x - _69);
                        _105 = int4(0, int(1u + CsTensorSizes.tensorSizes[2].y), 0, 0);
                    }
                    _106 = _103;
                    _107 = _104;
                    _108 = _105;
                }
                _109 = _106;
                _110 = _107;
                _111 = _108;
            }
            uint4 _118 = uint4((_111 + int4(_110 - _109 * (_110 / _109), _110 / _109, 0, 0)) + int4(-1, -1, 0, 0)) + uint4(1u, 1u, 0u, 0u);
            _131 = int(((((16u * _118.x) + (61472u * _118.y)) + _118.z) + (132902464u * _118.w)) + 132902464u);
            break;
        } while(false);
        if (_131 < 0)
        {
            break;
        }
        uint _136 = uint(_131) >> 2u;
        ScratchBuffer._m0[_136] = 0u;
        ScratchBuffer._m0[_136 + 1u] = 0u;
        ScratchBuffer._m0[_136 + 2u] = 0u;
        ScratchBuffer._m0[_136 + 3u] = 0u;
        break;
    } while(false);
}

