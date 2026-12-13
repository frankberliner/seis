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

constant int4 _933 = {};

constant spvUnsafeArray<uint, 576> _934 = spvUnsafeArray<uint, 576>({ 4127653376u, 251853320u, 66648575u, 285149429u, 394994u, 3909219855u, 4294833660u, 4278712300u, 319356668u, 4293981711u, 4044549117u, 218170620u, 4143911162u, 168821771u, 4194700322u, 83297532u, 34603776u, 183499761u, 34080239u, 117706014u, 3707501063u, 236780559u, 4294636325u, 33948387u, 4260955888u, 3993957393u, 4194498555u, 67895528u, 236522744u, 4092719355u, 16316668u, 537202210u, 586218249u, 83294212u, 4227397628u, 4261740800u, 202702328u, 67178469u, 168692456u, 82445841u, 4193574925u, 587002393u, 4276221225u, 33618175u, 4110818306u, 168885235u, 725490u, 219616277u, 3657951484u, 4279304432u, 215807023u, 4042779894u, 4161077492u, 369427460u, 17040669u, 116849924u, 552805117u, 3742433009u, 4175887863u, 368840686u, 251651840u, 4177916655u, 83223786u, 151647482u, 217515782u, 4228907487u, 4027185886u, 3624138491u, 520699355u, 939263969u, 183175096u, 604241151u, 233256117u, 771482609u, 118101698u, 3339030u, 4210357270u, 3824750337u, 4078170639u, 50924290u, 67047670u, 4194501610u, 33491443u, 100858102u, 3570998747u, 236191226u, 4126937334u, 3945134846u, 519187432u, 736298744u, 231805662u, 604111109u, 1479635423u, 1306198739u, 136252376u, 1107293709u, 116135663u, 1073408310u, 4095476498u, 253629736u, 3927498504u, 3506831854u, 4097502459u, 4127587329u, 652742161u, 372044015u, 200733728u, 3976724492u, 238026002u, 432868874u, 199227136u, 751631614u, 3906805485u, 206109169u, 4180410836u, 4231662336u, 3907579131u, 4028297006u, 3976461087u, 3977511663u, 171185906u, 300225237u, 369160158u, 619897580u, 873278697u, 671343781u, 115997117u, 100063492u, 302120951u, 3960017883u, 234683608u, 50199538u, 4227789050u, 4262000153u, 4144169746u, 4009163245u, 1021715200u, 185537009u, 4059171539u, 251786720u, 4127264261u, 4210887675u, 67174651u, 201592826u, 135401980u, 284690673u, 84803549u, 33685009u, 318839304u, 4127990244u, 82907610u, 352648427u, 268959488u, 66980862u, 4211739128u, 167574783u, 519238918u, 586675709u, 4111986941u, 4227404325u, 4211481336u, 334692124u, 4144563218u, 234489345u, 50200325u, 4127127781u, 150465516u, 4093904383u, 3691963135u, 217319439u, 4211474717u, 4092854796u, 3960536322u, 133754885u, 845866u, 4126477085u, 3909560577u, 184813302u, 3992324324u, 3993954801u, 3975609595u, 18152721u, 4276813080u, 3959553260u, 335803644u, 4143908080u, 100402444u, 66388737u, 17428743u, 100863202u, 4027051266u, 4042124544u, 303299088u, 16190459u, 4229109499u, 4025877790u, 3890401803u, 337121541u, 4028431634u, 3740528894u, 3354247164u, 622269220u, 621683718u, 3490902790u, 319757056u, 3907915257u, 334300142u, 4261020140u, 484231954u, 456132346u, 318370046u, 4162125814u, 3624471787u, 4026794499u, 335811640u, 4043109882u, 3404453902u, 216667149u, 721705u, 3623282943u, 3921193247u, 438703898u, 4196928341u, 2883782637u, 235528984u, 4276166659u, 135993328u, 132975895u, 1393819156u, 200732915u, 317781456u, 118951961u, 4244973073u, 3756396001u, 4078310921u, 200150036u, 602397206u, 267782141u, 4126202927u, 115346691u, 15405576u, 255133424u, 119734784u, 136114934u, 487076087u, 269349377u, 4158588893u, 422248709u, 3906916092u, 186058494u, 68090431u, 3689147376u, 3153842694u, 3556125167u, 51915253u, 3704226537u, 4196331348u, 213719336u, 3643141826u, 366157580u, 4160627974u, 3070947657u, 3308718685u, 4164298534u, 4176422392u, 2431539298u, 1673720550u, 3322474530u, 718346231u, 1153979375u, 4105036602u, 3192241905u, 1042481397u, 4075170856u, 3924231251u, 4180412639u, 591982835u, 3545412765u, 3176742371u, 3372869020u, 2800096836u, 353731173u, 121635050u, 601105420u, 3740238133u, 2166612688u, 433440240u, 253947121u, 506244632u, 116127u, 1837985u, 3974309872u, 1304435728u, 1060288321u, 941719084u, 1206245132u, 315306985u, 3043943186u, 3630177056u, 3455833143u, 703749097u, 3343503410u, 1643755759u, 250528026u, 4293337880u, 783678775u, 3574720536u, 1068311838u, 4058984481u, 483067571u, 118422447u, 382732531u, 3384943620u, 3367959556u, 4110097193u, 3878561056u, 235057919u, 650841938u, 3470184053u, 3447353070u, 722594556u, 84214007u, 50263789u, 4109435661u, 3943638253u, 370023911u, 201594059u, 386002674u, 4244649405u, 757263654u, 333912289u, 435550958u, 183633178u, 3790269723u, 51577144u, 250486004u, 738000902u, 336786443u, 4294116631u, 251005437u, 302320072u, 116319443u, 319083527u, 258322u, 287179758u, 4225701299u, 350548430u, 84075017u, 557340923u, 451746275u, 4277682152u, 351925245u, 653855499u, 252579310u, 3674074630u, 4126729463u, 337238045u, 3557427701u, 135462150u, 3741715460u, 3976336138u, 4126348766u, 4143714314u, 67041542u, 488500521u, 4107670015u, 4224387617u, 4192927982u, 30019026u, 439414758u, 2484470u, 505153550u, 3674269705u, 3725463033u, 81990133u, 3709202940u, 568994785u, 1024591099u, 4058443977u, 704183525u, 3709158878u, 251660592u, 4293478919u, 602143445u, 233304581u, 4294441495u, 458501u, 33164801u, 4112128509u, 4294506244u, 48563705u, 4161010169u, 319166696u, 3874356222u, 4061130736u, 754648060u, 4077981704u, 168104199u, 4228583183u, 167117556u, 3893956853u, 200866553u, 4279038967u, 50986770u, 3942391795u, 4094298106u, 32833529u, 335744749u, 3977193442u, 4228512763u, 4210686183u, 588449528u, 87704822u, 4076534523u, 97781234u, 637469433u, 165867778u, 4261083902u, 4144297215u, 4211473142u, 85386250u, 335221510u, 118817278u, 4243455494u, 450287635u, 3959094018u, 115081491u, 4293988855u, 2853116142u, 1075507454u, 4243909354u, 3945856012u, 437450240u, 3438415842u, 418780423u, 4074636283u, 4261145099u, 133757956u, 117702436u, 4176542985u, 3658822375u, 236452091u, 116521964u, 304154865u, 418900703u, 3959946220u, 299035092u, 839325171u, 3960541687u, 554040851u, 3877569307u, 4261216776u, 3974479625u, 51782129u, 1116915u, 3707039731u, 3654226920u, 504819996u, 19596847u, 3740332788u, 3908044788u, 285281796u, 135134658u, 2298121u, 3891065846u, 101911034u, 720898u, 34080255u, 134349820u, 4112188958u, 318577974u, 4243784171u, 4160071151u, 85598467u, 771358987u, 3907061234u, 2661464308u, 1126963731u, 3629121593u, 3154837248u, 290180285u, 455412228u, 890627826u, 283904776u, 3940299256u, 182709480u, 3794663336u, 171643174u, 4245491930u, 456061168u, 4228833818u, 4263640351u, 2565194700u, 537860877u, 52422139u, 50728948u, 589443136u, 101381626u, 66917900u, 51304216u, 14223830u, 117633272u, 4109428899u, 608573201u, 152824098u, 167118621u, 33488722u, 3905476829u, 3353736974u, 974708737u, 3443780725u, 2867448847u, 4127260407u, 83294219u, 184485370u, 4210886136u, 983548u, 3824351744u, 167182054u, 4127457272u, 401270273u, 3506501153u, 4261542705u, 66717922u, 168890106u, 4127657692u, 100400888u, 50527491u, 4212130297u, 83755778u, 168034812u, 16974853u, 3724019984u, 83756026u, 4192795141u, 118096888u, 234422539u, 3673946357u, 4210554621u, 68289030u, 604243219u, 3655787012u, 150074623u, 168367116u, 4261085965u, 4260429057u, 4261543187u, 3993172729u, 118621938u, 302188547u, 134809618u, 99682298u, 317976838u, 15728629u, 82178287u, 32834556u, 3876733176u, 588179194u, 4075681785u, 1901842u, 1502474u, 200415747u, 319491815u, 82377479u, 403177721u, 269351929u, 4210161700u, 4209768432u, 3709072883u, 270004233u, 334690822u, 68615429u, 685108468u, 3339121921u, 198632949u, 403319265u });

kernel void fsr4_model_v07_fp8_no_scale_pass1(device type_RWByteAddressBuffer& ScratchBuffer [[buffer(0)]], device type_ByteAddressBuffer& InitializerBuffer [[buffer(1)]], uint3 gl_WorkGroupID [[threadgroup_position_in_grid]], uint3 gl_LocalInvocationID [[thread_position_in_threadgroup]])
{
    threadgroup spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<int4, 2>, 2>, 16>, 2>, 1> cnbOutputs;
    int _1031 = int(gl_LocalInvocationID.y);
    int _1032 = _1031 - 1 * (_1031 / 1);
    int _1041 = int(gl_LocalInvocationID.x);
    int _1042 = _1041 / 4;
    int _1043 = _1041 - 2 * (_1041 / 2);
    int _1045 = (_1041 - 4 * (_1041 / 4)) / 2;
    int2 _1049 = (int2(gl_WorkGroupID.xy * uint2(32u, 4u)) + (int2(_1032, _1031) * int2(32, 2))) + int2((_1042 * 2) + _1043, _1045);
    int4 _1052 = int4(_1049, 0, 0);
    int4 _1053 = _1052 - int4(1, 1, 0, 0);
    int4 _1063 = int4(uint4(InitializerBuffer._m0[864u], InitializerBuffer._m0[865u], InitializerBuffer._m0[866u], InitializerBuffer._m0[867u]));
    spvUnsafeArray<int, 16> _1024;
    _1024[0] = _1063.x;
    _1024[1] = _1063.y;
    _1024[2] = _1063.z;
    _1024[3] = _1063.w;
    int4 _1081 = int4(uint4(InitializerBuffer._m0[868u], InitializerBuffer._m0[869u], InitializerBuffer._m0[870u], InitializerBuffer._m0[871u]));
    _1024[4] = _1081.x;
    _1024[5] = _1081.y;
    _1024[6] = _1081.z;
    _1024[7] = _1081.w;
    int4 _1099 = int4(uint4(InitializerBuffer._m0[872u], InitializerBuffer._m0[873u], InitializerBuffer._m0[874u], InitializerBuffer._m0[875u]));
    _1024[8] = _1099.x;
    _1024[9] = _1099.y;
    _1024[10] = _1099.z;
    _1024[11] = _1099.w;
    int4 _1117 = int4(uint4(InitializerBuffer._m0[876u], InitializerBuffer._m0[877u], InitializerBuffer._m0[878u], InitializerBuffer._m0[879u]));
    _1024[12] = _1117.x;
    _1024[13] = _1117.y;
    _1024[14] = _1117.z;
    _1024[15] = _1117.w;
    int4 _1135 = int4(uint4(InitializerBuffer._m0[1024u], InitializerBuffer._m0[1025u], InitializerBuffer._m0[1026u], InitializerBuffer._m0[1027u]));
    int4 _1149 = int4(uint4(InitializerBuffer._m0[1028u], InitializerBuffer._m0[1029u], InitializerBuffer._m0[1030u], InitializerBuffer._m0[1031u]));
    int4 _1163 = int4(uint4(InitializerBuffer._m0[1032u], InitializerBuffer._m0[1033u], InitializerBuffer._m0[1034u], InitializerBuffer._m0[1035u]));
    int4 _1177 = int4(uint4(InitializerBuffer._m0[1036u], InitializerBuffer._m0[1037u], InitializerBuffer._m0[1038u], InitializerBuffer._m0[1039u]));
    int4 _1191 = int4(uint4(InitializerBuffer._m0[1040u], InitializerBuffer._m0[1041u], InitializerBuffer._m0[1042u], InitializerBuffer._m0[1043u]));
    int4 _1205 = int4(uint4(InitializerBuffer._m0[1044u], InitializerBuffer._m0[1045u], InitializerBuffer._m0[1046u], InitializerBuffer._m0[1047u]));
    int4 _1219 = int4(uint4(InitializerBuffer._m0[1048u], InitializerBuffer._m0[1049u], InitializerBuffer._m0[1050u], InitializerBuffer._m0[1051u]));
    int4 _1233 = int4(uint4(InitializerBuffer._m0[1052u], InitializerBuffer._m0[1053u], InitializerBuffer._m0[1054u], InitializerBuffer._m0[1055u]));
    int2 _1238 = _1053.xy;
    bool _1247;
    if (all(_1238 >= int2(0)))
    {
        _1247 = all((uint2(_1238) + uint2(2u)) < uint2(3840u, 2160u));
    }
    else
    {
        _1247 = false;
    }
    int4 _1550;
    bool _1551;
    if (_1247)
    {
        uint _1252;
        _1252 = 0u;
        spvUnsafeArray<spvUnsafeArray<uint, 4>, 9> _1025;
        for (; _1252 < 3u; _1252++)
        {
            uint _1259;
            _1259 = 0u;
            for (; _1259 < 3u; _1259++)
            {
                uint _1266 = (_1252 * 3u) + _1259;
                for (uint _1268 = 0u, _1271 = 0u; _1271 != 16u; )
                {
                    uint4 _1281 = uint4(_1053 + int4(int(_1259), int(_1252), int(_1271), 0)) + uint4(1u, 1u, 0u, 0u);
                    uint _1292 = ((((16u * _1281.x) + (61472u * _1281.y)) + _1281.z) + (132902464u * _1281.w)) >> 2u;
                    _1025[_1266][_1268] = ScratchBuffer._m0[_1292];
                    _1025[_1266][_1268 + 1u] = ScratchBuffer._m0[_1292 + 1u];
                    _1025[_1266][_1268 + 2u] = ScratchBuffer._m0[_1292 + 2u];
                    _1025[_1266][_1268 + 3u] = ScratchBuffer._m0[_1292 + 3u];
                    _1268 += 4u;
                    _1271 += 16u;
                    continue;
                }
            }
        }
        uint _1325;
        _1325 = 0u;
        for (; _1325 < 3u; _1325++)
        {
            uint _1332;
            _1332 = 0u;
            for (; _1332 < 3u; _1332++)
            {
                uint _1339 = (_1325 * 3u) + _1332;
                uint _1341;
                _1341 = 0u;
                for (; _1341 != 16u; _1341++)
                {
                    for (uint _1348 = 0u, _1351 = 0u; _1351 != 16u; )
                    {
                        uint _1361 = ((((256u * _1332) + (768u * _1325)) + _1351) + (16u * _1341)) >> 2u;
                        _1024[_1341] = reduce_add(int4(as_type<char4>(_1025[_1339][_1348])) * int4(as_type<char4>(_934[_1361]))) + _1024[_1341];
                        _1024[_1341] = reduce_add(int4(as_type<char4>(_1025[_1339][_1348 + 1u])) * int4(as_type<char4>(_934[_1361 + 1u]))) + _1024[_1341];
                        _1024[_1341] = reduce_add(int4(as_type<char4>(_1025[_1339][_1348 + 2u])) * int4(as_type<char4>(_934[_1361 + 2u]))) + _1024[_1341];
                        _1024[_1341] = reduce_add(int4(as_type<char4>(_1025[_1339][_1348 + 3u])) * int4(as_type<char4>(_934[_1361 + 3u]))) + _1024[_1341];
                        _1348 += 4u;
                        _1351 += 16u;
                        continue;
                    }
                }
            }
        }
        _1550 = int4(int(_1025[4][0]), int(_1025[4][1]), int(_1025[4][2]), int(_1025[4][3]));
        _1551 = true;
    }
    else
    {
        uint _1398;
        int4 _1401;
        bool _1403;
        _1398 = 0u;
        _1401 = _933;
        _1403 = false;
        spvUnsafeArray<uint, 4> _1026;
        int4 _1402;
        bool _1404;
        for (; _1398 < 3u; _1398++, _1401 = _1402, _1403 = _1404)
        {
            uint _1409;
            _1409 = 0u;
            _1402 = _1401;
            _1404 = _1403;
            int4 _1412;
            bool _1413;
            for (; _1409 < 3u; _1409++, _1402 = _1412, _1404 = _1413)
            {
                int _1417 = int(_1409);
                int _1418 = int(_1398);
                int2 _1421 = (_1053 + int4(_1417, _1418, 0, 0)).xy;
                bool2 _1422 = _1421 >= int2(0);
                bool2 _1423 = _1421 < int2(3840, 2160);
                if (!all(bool2(_1422.x && _1423.x, _1422.y && _1423.y)))
                {
                    _1412 = _1402;
                    _1413 = _1404;
                    continue;
                }
                for (uint _1430 = 0u, _1433 = 0u; _1433 != 16u; )
                {
                    uint4 _1441 = uint4(_1053 + int4(_1417, _1418, int(_1433), 0)) + uint4(1u, 1u, 0u, 0u);
                    uint _1452 = ((((16u * _1441.x) + (61472u * _1441.y)) + _1441.z) + (132902464u * _1441.w)) >> 2u;
                    _1026[_1430] = ScratchBuffer._m0[_1452];
                    _1026[_1430 + 1u] = ScratchBuffer._m0[_1452 + 1u];
                    _1026[_1430 + 2u] = ScratchBuffer._m0[_1452 + 2u];
                    _1026[_1430 + 3u] = ScratchBuffer._m0[_1452 + 3u];
                    _1430 += 4u;
                    _1433 += 16u;
                    continue;
                }
                bool _1475;
                if (_1409 == 1u)
                {
                    _1475 = _1398 == 1u;
                }
                else
                {
                    _1475 = false;
                }
                int4 _1491;
                if (_1475)
                {
                    _1491 = int4(int(_1026[0]), int(_1026[1]), int(_1026[2]), int(_1026[3]));
                }
                else
                {
                    _1491 = _1402;
                }
                uint _1494;
                _1494 = 0u;
                for (; _1494 != 16u; _1494++)
                {
                    for (uint _1501 = 0u, _1504 = 0u; _1504 != 16u; )
                    {
                        uint _1514 = ((((256u * _1409) + (768u * _1398)) + _1504) + (16u * _1494)) >> 2u;
                        _1024[_1494] = reduce_add(int4(as_type<char4>(_1026[_1501])) * int4(as_type<char4>(_934[_1514]))) + _1024[_1494];
                        _1024[_1494] = reduce_add(int4(as_type<char4>(_1026[_1501 + 1u])) * int4(as_type<char4>(_934[_1514 + 1u]))) + _1024[_1494];
                        _1024[_1494] = reduce_add(int4(as_type<char4>(_1026[_1501 + 2u])) * int4(as_type<char4>(_934[_1514 + 2u]))) + _1024[_1494];
                        _1024[_1494] = reduce_add(int4(as_type<char4>(_1026[_1501 + 3u])) * int4(as_type<char4>(_934[_1514 + 3u]))) + _1024[_1494];
                        _1501 += 4u;
                        _1504 += 16u;
                        continue;
                    }
                }
                _1412 = _1491;
                _1413 = _1475 ? true : _1404;
            }
        }
        _1550 = _1401;
        _1551 = _1403;
    }
    spvUnsafeArray<uint, 4> _1027;
    for (uint _1553 = 0u; _1553 != 16u; )
    {
        int4 _1569 = int4(_1024[_1553], _1024[_1553 + 1u], _1024[_1553 + 2u], _1024[_1553 + 3u]);
        int4 _1574 = ((_1569 + int4(127)) + ((_1569 >> int4(8)) & int4(1))) >> int4(8);
        _1027[_1553 / 4u] = (((uint(clamp(_1574.x, -128, 127)) & 255u) | ((uint(clamp(_1574.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1574.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1574.w, -128, 127)) & 255u) << 24u);
        _1553 += 4u;
        continue;
    }
    int4 _1988 = max(int4(reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(2294954173u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(4078141536u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(1358828824u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(789177295u))) + _1135.x))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(3892633066u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(4208388053u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(415963912u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(4045263915u))) + _1135.y))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(537783786u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(4244483819u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(3833786179u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(1378103780u))) + _1135.z))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(237225991u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(218554124u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(1966406446u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(3893058324u))) + _1135.w)))), int4(0));
    int4 _1993 = ((_1988 + int4(127)) + ((_1988 >> int4(8)) & int4(1))) >> int4(8);
    uint _2015 = (((uint(clamp(_1993.x, -128, 127)) & 255u) | ((uint(clamp(_1993.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1993.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1993.w, -128, 127)) & 255u) << 24u);
    int4 _2017 = max(int4(reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(3658401595u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(1733243865u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(3392187309u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(644746246u))) + _1149.x))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(301393942u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(1074783433u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(270219340u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(634308335u))) + _1149.y))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(4157872125u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(703737336u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(186048837u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(4181385723u))) + _1149.z))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(3675706880u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(14751936u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(305515983u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(1039734496u))) + _1149.w)))), int4(0));
    int4 _2022 = ((_2017 + int4(127)) + ((_2017 >> int4(8)) & int4(1))) >> int4(8);
    uint _2044 = (((uint(clamp(_2022.x, -128, 127)) & 255u) | ((uint(clamp(_2022.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2022.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2022.w, -128, 127)) & 255u) << 24u);
    int4 _2046 = max(int4(reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(2228437444u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(4178417751u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(1257777397u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(1309415932u))) + _1163.x))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(3438858833u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(1296177318u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(3846872795u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(392292343u))) + _1163.y))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(636761114u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(548786178u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(18938624u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(417781026u))) + _1163.z))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(521016054u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(183955433u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(317985961u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(4144489204u))) + _1163.w)))), int4(0));
    int4 _2051 = ((_2046 + int4(127)) + ((_2046 >> int4(8)) & int4(1))) >> int4(8);
    uint _2073 = (((uint(clamp(_2051.x, -128, 127)) & 255u) | ((uint(clamp(_2051.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2051.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2051.w, -128, 127)) & 255u) << 24u);
    int4 _2075 = max(int4(reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(313329137u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(4211985647u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(3708488414u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(84028439u))) + _1177.x))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(603655174u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(4293848598u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(2608598u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(888189998u))) + _1177.y))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(4065217251u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(301402886u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(3958895672u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(3540002540u))) + _1177.z))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(653787394u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(32614366u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(4002873895u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(1310403552u))) + _1177.w)))), int4(0));
    int4 _2080 = ((_2075 + int4(127)) + ((_2075 >> int4(8)) & int4(1))) >> int4(8);
    uint _2102 = (((uint(clamp(_2080.x, -128, 127)) & 255u) | ((uint(clamp(_2080.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2080.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2080.w, -128, 127)) & 255u) << 24u);
    int4 _2104 = max(int4(reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(3671662596u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(4278921214u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(2160063749u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(500943363u))) + _1191.x))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(186913548u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(3637972997u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(3980399871u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(1006894797u))) + _1191.y))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(136183302u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(16790781u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(3661232908u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(754534720u))) + _1191.z))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(296705877u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(3555847154u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(1005710832u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(4246066196u))) + _1191.w)))), int4(0));
    int4 _2109 = ((_2104 + int4(127)) + ((_2104 >> int4(8)) & int4(1))) >> int4(8);
    uint _2131 = (((uint(clamp(_2109.x, -128, 127)) & 255u) | ((uint(clamp(_2109.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2109.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2109.w, -128, 127)) & 255u) << 24u);
    int4 _2133 = max(int4(reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(653518594u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(317772036u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(3834837775u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(1075591648u))) + _1205.x))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(820262616u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(165282823u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(3573612972u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(4263783150u))) + _1205.y))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(184081416u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(4024684042u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(3341550072u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(3843549684u))) + _1205.z))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(3990881288u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(250139983u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(717159386u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(4161989824u))) + _1205.w)))), int4(0));
    int4 _2138 = ((_2133 + int4(127)) + ((_2133 >> int4(8)) & int4(1))) >> int4(8);
    uint _2160 = (((uint(clamp(_2138.x, -128, 127)) & 255u) | ((uint(clamp(_2138.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2138.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2138.w, -128, 127)) & 255u) << 24u);
    int4 _2162 = max(int4(reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(3623797762u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(4046656519u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(484568612u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(3941392879u))) + _1219.x))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(518852606u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(4141342485u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(436334006u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(435800102u))) + _1219.y))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(253490150u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(187644424u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(3357669381u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(200222964u))) + _1219.z))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(4242081769u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(553192148u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(3440252680u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(3891282894u))) + _1219.w)))), int4(0));
    int4 _2167 = ((_2162 + int4(127)) + ((_2162 >> int4(8)) & int4(1))) >> int4(8);
    uint _2189 = (((uint(clamp(_2167.x, -128, 127)) & 255u) | ((uint(clamp(_2167.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2167.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2167.w, -128, 127)) & 255u) << 24u);
    int4 _2191 = max(int4(reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(135526145u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(4043310861u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(3625125696u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(47003917u))) + _1233.x))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(419698223u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(4052783373u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(592091591u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(734636375u))) + _1233.y))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(3945602060u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(302039754u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(16324027u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(119204584u))) + _1233.z))), reduce_add(int4(as_type<char4>(_1027[3])) * int4(as_type<char4>(692210958u))) + (reduce_add(int4(as_type<char4>(_1027[2])) * int4(as_type<char4>(82380844u))) + (reduce_add(int4(as_type<char4>(_1027[1])) * int4(as_type<char4>(3539470592u))) + (reduce_add(int4(as_type<char4>(_1027[0])) * int4(as_type<char4>(3790546942u))) + _1233.w)))), int4(0));
    int4 _2196 = ((_2191 + int4(127)) + ((_2191 >> int4(8)) & int4(1))) >> int4(8);
    uint _2218 = (((uint(clamp(_2196.x, -128, 127)) & 255u) | ((uint(clamp(_2196.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2196.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2196.w, -128, 127)) & 255u) << 24u);
    int4 _2228 = int4(uint4(InitializerBuffer._m0[1184u], InitializerBuffer._m0[1185u], InitializerBuffer._m0[1186u], InitializerBuffer._m0[1187u]));
    int4 _2242 = int4(uint4(InitializerBuffer._m0[1188u], InitializerBuffer._m0[1189u], InitializerBuffer._m0[1190u], InitializerBuffer._m0[1191u]));
    int4 _2256 = int4(uint4(InitializerBuffer._m0[1192u], InitializerBuffer._m0[1193u], InitializerBuffer._m0[1194u], InitializerBuffer._m0[1195u]));
    int4 _2270 = int4(uint4(InitializerBuffer._m0[1196u], InitializerBuffer._m0[1197u], InitializerBuffer._m0[1198u], InitializerBuffer._m0[1199u]));
    int4 _2560;
    if (!_1551)
    {
        uint4 _2535 = uint4(_1052) + uint4(1u, 1u, 0u, 0u);
        uint _2546 = ((((16u * _2535.x) + (61472u * _2535.y)) + _2535.z) + (132902464u * _2535.w)) >> 2u;
        _2560 = int4(uint4(ScratchBuffer._m0[_2546], ScratchBuffer._m0[_2546 + 1u], ScratchBuffer._m0[_2546 + 2u], ScratchBuffer._m0[_2546 + 3u]));
    }
    else
    {
        _2560 = _1550;
    }
    uint _2563 = uint(_2560.x);
    float4 _2577 = float4(int4(reduce_add(int4(as_type<char4>(_2218)) * int4(as_type<char4>(3257146434u))) + (reduce_add(int4(as_type<char4>(_2189)) * int4(as_type<char4>(703198193u))) + (reduce_add(int4(as_type<char4>(_2160)) * int4(as_type<char4>(1089660465u))) + (reduce_add(int4(as_type<char4>(_2131)) * int4(as_type<char4>(4108912201u))) + (reduce_add(int4(as_type<char4>(_2102)) * int4(as_type<char4>(3895261712u))) + (reduce_add(int4(as_type<char4>(_2073)) * int4(as_type<char4>(3659580228u))) + (reduce_add(int4(as_type<char4>(_2044)) * int4(as_type<char4>(4215660338u))) + (reduce_add(int4(as_type<char4>(_2015)) * int4(as_type<char4>(1257827503u))) + _2228.x))))))), reduce_add(int4(as_type<char4>(_2218)) * int4(as_type<char4>(135061790u))) + (reduce_add(int4(as_type<char4>(_2189)) * int4(as_type<char4>(31045637u))) + (reduce_add(int4(as_type<char4>(_2160)) * int4(as_type<char4>(3506441756u))) + (reduce_add(int4(as_type<char4>(_2131)) * int4(as_type<char4>(4114673658u))) + (reduce_add(int4(as_type<char4>(_2102)) * int4(as_type<char4>(3336446201u))) + (reduce_add(int4(as_type<char4>(_2073)) * int4(as_type<char4>(450600837u))) + (reduce_add(int4(as_type<char4>(_2044)) * int4(as_type<char4>(4058965615u))) + (reduce_add(int4(as_type<char4>(_2015)) * int4(as_type<char4>(4180083071u))) + _2228.y))))))), reduce_add(int4(as_type<char4>(_2218)) * int4(as_type<char4>(586873555u))) + (reduce_add(int4(as_type<char4>(_2189)) * int4(as_type<char4>(4164300301u))) + (reduce_add(int4(as_type<char4>(_2160)) * int4(as_type<char4>(250866407u))) + (reduce_add(int4(as_type<char4>(_2131)) * int4(as_type<char4>(487789098u))) + (reduce_add(int4(as_type<char4>(_2102)) * int4(as_type<char4>(3422864626u))) + (reduce_add(int4(as_type<char4>(_2073)) * int4(as_type<char4>(315241541u))) + (reduce_add(int4(as_type<char4>(_2044)) * int4(as_type<char4>(3925730002u))) + (reduce_add(int4(as_type<char4>(_2015)) * int4(as_type<char4>(726596810u))) + _2228.z))))))), reduce_add(int4(as_type<char4>(_2218)) * int4(as_type<char4>(4197830661u))) + (reduce_add(int4(as_type<char4>(_2189)) * int4(as_type<char4>(836165637u))) + (reduce_add(int4(as_type<char4>(_2160)) * int4(as_type<char4>(186582004u))) + (reduce_add(int4(as_type<char4>(_2131)) * int4(as_type<char4>(4127525341u))) + (reduce_add(int4(as_type<char4>(_2102)) * int4(as_type<char4>(856818971u))) + (reduce_add(int4(as_type<char4>(_2073)) * int4(as_type<char4>(95801389u))) + (reduce_add(int4(as_type<char4>(_2044)) * int4(as_type<char4>(4027248947u))) + (reduce_add(int4(as_type<char4>(_2015)) * int4(as_type<char4>(3922267083u))) + _2228.w)))))))));
    int4 _2582 = int4(rint(((float4(int4(int(_2563 << 24u) >> 24, int(_2563 << 16u) >> 24, int(_2563 << 8u) >> 24, _2560.x >> 24)) * 0.015625) + (_2577 * 0.00048828125)) * 32.0));
    uint _2608 = uint(_2560.y);
    float4 _2622 = float4(int4(reduce_add(int4(as_type<char4>(_2218)) * int4(as_type<char4>(1290402524u))) + (reduce_add(int4(as_type<char4>(_2189)) * int4(as_type<char4>(184279827u))) + (reduce_add(int4(as_type<char4>(_2160)) * int4(as_type<char4>(3288452276u))) + (reduce_add(int4(as_type<char4>(_2131)) * int4(as_type<char4>(824186323u))) + (reduce_add(int4(as_type<char4>(_2102)) * int4(as_type<char4>(4144496384u))) + (reduce_add(int4(as_type<char4>(_2073)) * int4(as_type<char4>(3927504064u))) + (reduce_add(int4(as_type<char4>(_2044)) * int4(as_type<char4>(82126606u))) + (reduce_add(int4(as_type<char4>(_2015)) * int4(as_type<char4>(3360415824u))) + _2242.x))))))), reduce_add(int4(as_type<char4>(_2218)) * int4(as_type<char4>(101276198u))) + (reduce_add(int4(as_type<char4>(_2189)) * int4(as_type<char4>(203353615u))) + (reduce_add(int4(as_type<char4>(_2160)) * int4(as_type<char4>(803926382u))) + (reduce_add(int4(as_type<char4>(_2131)) * int4(as_type<char4>(1223475584u))) + (reduce_add(int4(as_type<char4>(_2102)) * int4(as_type<char4>(321657044u))) + (reduce_add(int4(as_type<char4>(_2073)) * int4(as_type<char4>(757476384u))) + (reduce_add(int4(as_type<char4>(_2044)) * int4(as_type<char4>(233241530u))) + (reduce_add(int4(as_type<char4>(_2015)) * int4(as_type<char4>(2307532518u))) + _2242.y))))))), reduce_add(int4(as_type<char4>(_2218)) * int4(as_type<char4>(4079353357u))) + (reduce_add(int4(as_type<char4>(_2189)) * int4(as_type<char4>(4091613924u))) + (reduce_add(int4(as_type<char4>(_2160)) * int4(as_type<char4>(3523019526u))) + (reduce_add(int4(as_type<char4>(_2131)) * int4(as_type<char4>(4094090297u))) + (reduce_add(int4(as_type<char4>(_2102)) * int4(as_type<char4>(421322033u))) + (reduce_add(int4(as_type<char4>(_2073)) * int4(as_type<char4>(4261873112u))) + (reduce_add(int4(as_type<char4>(_2044)) * int4(as_type<char4>(3692496376u))) + (reduce_add(int4(as_type<char4>(_2015)) * int4(as_type<char4>(803153452u))) + _2242.z))))))), reduce_add(int4(as_type<char4>(_2218)) * int4(as_type<char4>(3809021207u))) + (reduce_add(int4(as_type<char4>(_2189)) * int4(as_type<char4>(1107289369u))) + (reduce_add(int4(as_type<char4>(_2160)) * int4(as_type<char4>(3241801621u))) + (reduce_add(int4(as_type<char4>(_2131)) * int4(as_type<char4>(541512119u))) + (reduce_add(int4(as_type<char4>(_2102)) * int4(as_type<char4>(3674556952u))) + (reduce_add(int4(as_type<char4>(_2073)) * int4(as_type<char4>(371914219u))) + (reduce_add(int4(as_type<char4>(_2044)) * int4(as_type<char4>(136511468u))) + (reduce_add(int4(as_type<char4>(_2015)) * int4(as_type<char4>(3363821089u))) + _2242.w)))))))));
    int4 _2627 = int4(rint(((float4(int4(int(_2608 << 24u) >> 24, int(_2608 << 16u) >> 24, int(_2608 << 8u) >> 24, _2560.y >> 24)) * 0.015625) + (_2622 * 0.00048828125)) * 32.0));
    uint _2653 = uint(_2560.z);
    float4 _2667 = float4(int4(reduce_add(int4(as_type<char4>(_2218)) * int4(as_type<char4>(756557779u))) + (reduce_add(int4(as_type<char4>(_2189)) * int4(as_type<char4>(4175756281u))) + (reduce_add(int4(as_type<char4>(_2160)) * int4(as_type<char4>(3019966735u))) + (reduce_add(int4(as_type<char4>(_2131)) * int4(as_type<char4>(4095939109u))) + (reduce_add(int4(as_type<char4>(_2102)) * int4(as_type<char4>(1726749208u))) + (reduce_add(int4(as_type<char4>(_2073)) * int4(as_type<char4>(3357147853u))) + (reduce_add(int4(as_type<char4>(_2044)) * int4(as_type<char4>(3791647743u))) + (reduce_add(int4(as_type<char4>(_2015)) * int4(as_type<char4>(679998781u))) + _2256.x))))))), reduce_add(int4(as_type<char4>(_2218)) * int4(as_type<char4>(515542474u))) + (reduce_add(int4(as_type<char4>(_2189)) * int4(as_type<char4>(284504076u))) + (reduce_add(int4(as_type<char4>(_2160)) * int4(as_type<char4>(4108342639u))) + (reduce_add(int4(as_type<char4>(_2131)) * int4(as_type<char4>(4142020120u))) + (reduce_add(int4(as_type<char4>(_2102)) * int4(as_type<char4>(203489620u))) + (reduce_add(int4(as_type<char4>(_2073)) * int4(as_type<char4>(851796974u))) + (reduce_add(int4(as_type<char4>(_2044)) * int4(as_type<char4>(3672722353u))) + (reduce_add(int4(as_type<char4>(_2015)) * int4(as_type<char4>(933817090u))) + _2256.y))))))), reduce_add(int4(as_type<char4>(_2218)) * int4(as_type<char4>(353967864u))) + (reduce_add(int4(as_type<char4>(_2189)) * int4(as_type<char4>(18291167u))) + (reduce_add(int4(as_type<char4>(_2160)) * int4(as_type<char4>(470812441u))) + (reduce_add(int4(as_type<char4>(_2131)) * int4(as_type<char4>(4057732174u))) + (reduce_add(int4(as_type<char4>(_2102)) * int4(as_type<char4>(2600730589u))) + (reduce_add(int4(as_type<char4>(_2073)) * int4(as_type<char4>(3404468712u))) + (reduce_add(int4(as_type<char4>(_2044)) * int4(as_type<char4>(4293331946u))) + (reduce_add(int4(as_type<char4>(_2015)) * int4(as_type<char4>(1380454413u))) + _2256.z))))))), reduce_add(int4(as_type<char4>(_2218)) * int4(as_type<char4>(4127984163u))) + (reduce_add(int4(as_type<char4>(_2189)) * int4(as_type<char4>(3992389573u))) + (reduce_add(int4(as_type<char4>(_2160)) * int4(as_type<char4>(4241826012u))) + (reduce_add(int4(as_type<char4>(_2131)) * int4(as_type<char4>(604310767u))) + (reduce_add(int4(as_type<char4>(_2102)) * int4(as_type<char4>(890897402u))) + (reduce_add(int4(as_type<char4>(_2073)) * int4(as_type<char4>(1426968126u))) + (reduce_add(int4(as_type<char4>(_2044)) * int4(as_type<char4>(132907068u))) + (reduce_add(int4(as_type<char4>(_2015)) * int4(as_type<char4>(3740140245u))) + _2256.w)))))))));
    int4 _2672 = int4(rint(((float4(int4(int(_2653 << 24u) >> 24, int(_2653 << 16u) >> 24, int(_2653 << 8u) >> 24, _2560.z >> 24)) * 0.015625) + (_2667 * 0.00048828125)) * 32.0));
    uint _2698 = uint(_2560.w);
    float4 _2712 = float4(int4(reduce_add(int4(as_type<char4>(_2218)) * int4(as_type<char4>(541141004u))) + (reduce_add(int4(as_type<char4>(_2189)) * int4(as_type<char4>(3240287445u))) + (reduce_add(int4(as_type<char4>(_2160)) * int4(as_type<char4>(388035074u))) + (reduce_add(int4(as_type<char4>(_2131)) * int4(as_type<char4>(498651913u))) + (reduce_add(int4(as_type<char4>(_2102)) * int4(as_type<char4>(3226274304u))) + (reduce_add(int4(as_type<char4>(_2073)) * int4(as_type<char4>(485288656u))) + (reduce_add(int4(as_type<char4>(_2044)) * int4(as_type<char4>(4226609172u))) + (reduce_add(int4(as_type<char4>(_2015)) * int4(as_type<char4>(137630247u))) + _2270.x))))))), reduce_add(int4(as_type<char4>(_2218)) * int4(as_type<char4>(3591428623u))) + (reduce_add(int4(as_type<char4>(_2189)) * int4(as_type<char4>(3386359863u))) + (reduce_add(int4(as_type<char4>(_2160)) * int4(as_type<char4>(4209194453u))) + (reduce_add(int4(as_type<char4>(_2131)) * int4(as_type<char4>(2735143506u))) + (reduce_add(int4(as_type<char4>(_2102)) * int4(as_type<char4>(1757036027u))) + (reduce_add(int4(as_type<char4>(_2073)) * int4(as_type<char4>(3658215755u))) + (reduce_add(int4(as_type<char4>(_2044)) * int4(as_type<char4>(3238600735u))) + (reduce_add(int4(as_type<char4>(_2015)) * int4(as_type<char4>(1487656870u))) + _2270.y))))))), reduce_add(int4(as_type<char4>(_2218)) * int4(as_type<char4>(3976392977u))) + (reduce_add(int4(as_type<char4>(_2189)) * int4(as_type<char4>(3871746599u))) + (reduce_add(int4(as_type<char4>(_2160)) * int4(as_type<char4>(3018387772u))) + (reduce_add(int4(as_type<char4>(_2131)) * int4(as_type<char4>(4078190110u))) + (reduce_add(int4(as_type<char4>(_2102)) * int4(as_type<char4>(272943316u))) + (reduce_add(int4(as_type<char4>(_2073)) * int4(as_type<char4>(751367351u))) + (reduce_add(int4(as_type<char4>(_2044)) * int4(as_type<char4>(4281463056u))) + (reduce_add(int4(as_type<char4>(_2015)) * int4(as_type<char4>(4255921742u))) + _2270.z))))))), reduce_add(int4(as_type<char4>(_2218)) * int4(as_type<char4>(3775001913u))) + (reduce_add(int4(as_type<char4>(_2189)) * int4(as_type<char4>(4230999826u))) + (reduce_add(int4(as_type<char4>(_2160)) * int4(as_type<char4>(4192013028u))) + (reduce_add(int4(as_type<char4>(_2131)) * int4(as_type<char4>(705292824u))) + (reduce_add(int4(as_type<char4>(_2102)) * int4(as_type<char4>(1004678637u))) + (reduce_add(int4(as_type<char4>(_2073)) * int4(as_type<char4>(49395227u))) + (reduce_add(int4(as_type<char4>(_2044)) * int4(as_type<char4>(519508296u))) + (reduce_add(int4(as_type<char4>(_2015)) * int4(as_type<char4>(569561844u))) + _2270.w)))))))));
    int4 _2717 = int4(rint(((float4(int4(int(_2698 << 24u) >> 24, int(_2698 << 16u) >> 24, int(_2698 << 8u) >> 24, _2560.w >> 24)) * 0.015625) + (_2712 * 0.00048828125)) * 32.0));
    int4 _2741 = int4(int((((uint(clamp(_2582.x, -128, 127)) & 255u) | ((uint(clamp(_2582.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2582.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2582.w, -128, 127)) & 255u) << 24u)), int((((uint(clamp(_2627.x, -128, 127)) & 255u) | ((uint(clamp(_2627.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2627.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2627.w, -128, 127)) & 255u) << 24u)), int((((uint(clamp(_2672.x, -128, 127)) & 255u) | ((uint(clamp(_2672.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2672.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2672.w, -128, 127)) & 255u) << 24u)), int((((uint(clamp(_2717.x, -128, 127)) & 255u) | ((uint(clamp(_2717.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2717.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2717.w, -128, 127)) & 255u) << 24u)));
    cnbOutputs[_1032][_1031][_1042][_1043][_1045] = _2741;
    threadgroup_barrier(mem_flags::mem_threadgroup);
    int _2745 = 8 * (_1043 + (2 * _1045));
    uint _2746 = uint(_2745);
    uint _2749 = ((4u * _2746) + 6912u) >> 2u;
    int4 _2762 = int4(uint4(InitializerBuffer._m0[_2749], InitializerBuffer._m0[_2749 + 1u], InitializerBuffer._m0[_2749 + 2u], InitializerBuffer._m0[_2749 + 3u]));
    uint _2768 = uint(_2745 + 4);
    uint _2771 = ((4u * _2768) + 6912u) >> 2u;
    int4 _2784 = int4(uint4(InitializerBuffer._m0[_2771], InitializerBuffer._m0[_2771 + 1u], InitializerBuffer._m0[_2771 + 2u], InitializerBuffer._m0[_2771 + 3u]));
    uint _2791 = 16u * _2746;
    uint _2793 = (_2791 + 4864u) >> 2u;
    int4 _2806 = int4(uint4(InitializerBuffer._m0[_2793], InitializerBuffer._m0[_2793 + 1u], InitializerBuffer._m0[_2793 + 2u], InitializerBuffer._m0[_2793 + 3u]));
    uint _2808 = uint(cnbOutputs[_1032][_1031][_1042][0][0].x);
    uint _2814 = uint(cnbOutputs[_1032][_1031][_1042][0][0].y);
    uint _2820 = uint(cnbOutputs[_1032][_1031][_1042][0][0].z);
    uint _2826 = uint(cnbOutputs[_1032][_1031][_1042][0][0].w);
    uint _2833 = 16u * uint(1 + _2745);
    uint _2835 = (_2833 + 4864u) >> 2u;
    int4 _2848 = int4(uint4(InitializerBuffer._m0[_2835], InitializerBuffer._m0[_2835 + 1u], InitializerBuffer._m0[_2835 + 2u], InitializerBuffer._m0[_2835 + 3u]));
    uint _2867 = 16u * uint(2 + _2745);
    uint _2869 = (_2867 + 4864u) >> 2u;
    int4 _2882 = int4(uint4(InitializerBuffer._m0[_2869], InitializerBuffer._m0[_2869 + 1u], InitializerBuffer._m0[_2869 + 2u], InitializerBuffer._m0[_2869 + 3u]));
    uint _2901 = 16u * uint(3 + _2745);
    uint _2903 = (_2901 + 4864u) >> 2u;
    int4 _2916 = int4(uint4(InitializerBuffer._m0[_2903], InitializerBuffer._m0[_2903 + 1u], InitializerBuffer._m0[_2903 + 2u], InitializerBuffer._m0[_2903 + 3u]));
    uint _2933 = 16u * _2768;
    uint _2935 = (_2933 + 4864u) >> 2u;
    int4 _2948 = int4(uint4(InitializerBuffer._m0[_2935], InitializerBuffer._m0[_2935 + 1u], InitializerBuffer._m0[_2935 + 2u], InitializerBuffer._m0[_2935 + 3u]));
    uint _2967 = 16u * uint(5 + _2745);
    uint _2969 = (_2967 + 4864u) >> 2u;
    int4 _2982 = int4(uint4(InitializerBuffer._m0[_2969], InitializerBuffer._m0[_2969 + 1u], InitializerBuffer._m0[_2969 + 2u], InitializerBuffer._m0[_2969 + 3u]));
    uint _3001 = 16u * uint(6 + _2745);
    uint _3003 = (_3001 + 4864u) >> 2u;
    int4 _3016 = int4(uint4(InitializerBuffer._m0[_3003], InitializerBuffer._m0[_3003 + 1u], InitializerBuffer._m0[_3003 + 2u], InitializerBuffer._m0[_3003 + 3u]));
    uint _3035 = 16u * uint(7 + _2745);
    uint _3037 = (_3035 + 4864u) >> 2u;
    int4 _3050 = int4(uint4(InitializerBuffer._m0[_3037], InitializerBuffer._m0[_3037 + 1u], InitializerBuffer._m0[_3037 + 2u], InitializerBuffer._m0[_3037 + 3u]));
    uint _3070 = (_2791 + 5376u) >> 2u;
    int4 _3083 = int4(uint4(InitializerBuffer._m0[_3070], InitializerBuffer._m0[_3070 + 1u], InitializerBuffer._m0[_3070 + 2u], InitializerBuffer._m0[_3070 + 3u]));
    uint _3085 = uint(cnbOutputs[_1032][_1031][_1042][1][0].x);
    uint _3091 = uint(cnbOutputs[_1032][_1031][_1042][1][0].y);
    uint _3097 = uint(cnbOutputs[_1032][_1031][_1042][1][0].z);
    uint _3103 = uint(cnbOutputs[_1032][_1031][_1042][1][0].w);
    uint _3109 = (_2833 + 5376u) >> 2u;
    int4 _3122 = int4(uint4(InitializerBuffer._m0[_3109], InitializerBuffer._m0[_3109 + 1u], InitializerBuffer._m0[_3109 + 2u], InitializerBuffer._m0[_3109 + 3u]));
    uint _3140 = (_2867 + 5376u) >> 2u;
    int4 _3153 = int4(uint4(InitializerBuffer._m0[_3140], InitializerBuffer._m0[_3140 + 1u], InitializerBuffer._m0[_3140 + 2u], InitializerBuffer._m0[_3140 + 3u]));
    uint _3171 = (_2901 + 5376u) >> 2u;
    int4 _3184 = int4(uint4(InitializerBuffer._m0[_3171], InitializerBuffer._m0[_3171 + 1u], InitializerBuffer._m0[_3171 + 2u], InitializerBuffer._m0[_3171 + 3u]));
    uint _3202 = (_2933 + 5376u) >> 2u;
    int4 _3215 = int4(uint4(InitializerBuffer._m0[_3202], InitializerBuffer._m0[_3202 + 1u], InitializerBuffer._m0[_3202 + 2u], InitializerBuffer._m0[_3202 + 3u]));
    uint _3233 = (_2967 + 5376u) >> 2u;
    int4 _3246 = int4(uint4(InitializerBuffer._m0[_3233], InitializerBuffer._m0[_3233 + 1u], InitializerBuffer._m0[_3233 + 2u], InitializerBuffer._m0[_3233 + 3u]));
    uint _3264 = (_3001 + 5376u) >> 2u;
    int4 _3277 = int4(uint4(InitializerBuffer._m0[_3264], InitializerBuffer._m0[_3264 + 1u], InitializerBuffer._m0[_3264 + 2u], InitializerBuffer._m0[_3264 + 3u]));
    uint _3295 = (_3035 + 5376u) >> 2u;
    int4 _3308 = int4(uint4(InitializerBuffer._m0[_3295], InitializerBuffer._m0[_3295 + 1u], InitializerBuffer._m0[_3295 + 2u], InitializerBuffer._m0[_3295 + 3u]));
    uint _3328 = (_2791 + 5888u) >> 2u;
    int4 _3341 = int4(uint4(InitializerBuffer._m0[_3328], InitializerBuffer._m0[_3328 + 1u], InitializerBuffer._m0[_3328 + 2u], InitializerBuffer._m0[_3328 + 3u]));
    uint _3343 = uint(cnbOutputs[_1032][_1031][_1042][0][1].x);
    uint _3349 = uint(cnbOutputs[_1032][_1031][_1042][0][1].y);
    uint _3355 = uint(cnbOutputs[_1032][_1031][_1042][0][1].z);
    uint _3361 = uint(cnbOutputs[_1032][_1031][_1042][0][1].w);
    uint _3367 = (_2833 + 5888u) >> 2u;
    int4 _3380 = int4(uint4(InitializerBuffer._m0[_3367], InitializerBuffer._m0[_3367 + 1u], InitializerBuffer._m0[_3367 + 2u], InitializerBuffer._m0[_3367 + 3u]));
    uint _3398 = (_2867 + 5888u) >> 2u;
    int4 _3411 = int4(uint4(InitializerBuffer._m0[_3398], InitializerBuffer._m0[_3398 + 1u], InitializerBuffer._m0[_3398 + 2u], InitializerBuffer._m0[_3398 + 3u]));
    uint _3429 = (_2901 + 5888u) >> 2u;
    int4 _3442 = int4(uint4(InitializerBuffer._m0[_3429], InitializerBuffer._m0[_3429 + 1u], InitializerBuffer._m0[_3429 + 2u], InitializerBuffer._m0[_3429 + 3u]));
    uint _3460 = (_2933 + 5888u) >> 2u;
    int4 _3473 = int4(uint4(InitializerBuffer._m0[_3460], InitializerBuffer._m0[_3460 + 1u], InitializerBuffer._m0[_3460 + 2u], InitializerBuffer._m0[_3460 + 3u]));
    uint _3491 = (_2967 + 5888u) >> 2u;
    int4 _3504 = int4(uint4(InitializerBuffer._m0[_3491], InitializerBuffer._m0[_3491 + 1u], InitializerBuffer._m0[_3491 + 2u], InitializerBuffer._m0[_3491 + 3u]));
    uint _3522 = (_3001 + 5888u) >> 2u;
    int4 _3535 = int4(uint4(InitializerBuffer._m0[_3522], InitializerBuffer._m0[_3522 + 1u], InitializerBuffer._m0[_3522 + 2u], InitializerBuffer._m0[_3522 + 3u]));
    uint _3553 = (_3035 + 5888u) >> 2u;
    int4 _3566 = int4(uint4(InitializerBuffer._m0[_3553], InitializerBuffer._m0[_3553 + 1u], InitializerBuffer._m0[_3553 + 2u], InitializerBuffer._m0[_3553 + 3u]));
    uint _3586 = (_2791 + 6400u) >> 2u;
    int4 _3599 = int4(uint4(InitializerBuffer._m0[_3586], InitializerBuffer._m0[_3586 + 1u], InitializerBuffer._m0[_3586 + 2u], InitializerBuffer._m0[_3586 + 3u]));
    uint _3601 = uint(cnbOutputs[_1032][_1031][_1042][1][1].x);
    int _3605 = reduce_add(int4(as_type<char4>(_3601)) * int4(as_type<char4>(uint(_3599.x)))) + (reduce_add(int4(as_type<char4>(_3361)) * int4(as_type<char4>(uint(_3341.w)))) + (reduce_add(int4(as_type<char4>(_3355)) * int4(as_type<char4>(uint(_3341.z)))) + (reduce_add(int4(as_type<char4>(_3349)) * int4(as_type<char4>(uint(_3341.y)))) + (reduce_add(int4(as_type<char4>(_3343)) * int4(as_type<char4>(uint(_3341.x)))) + (reduce_add(int4(as_type<char4>(_3103)) * int4(as_type<char4>(uint(_3083.w)))) + (reduce_add(int4(as_type<char4>(_3097)) * int4(as_type<char4>(uint(_3083.z)))) + (reduce_add(int4(as_type<char4>(_3091)) * int4(as_type<char4>(uint(_3083.y)))) + (reduce_add(int4(as_type<char4>(_3085)) * int4(as_type<char4>(uint(_3083.x)))) + (reduce_add(int4(as_type<char4>(_2826)) * int4(as_type<char4>(uint(_2806.w)))) + (reduce_add(int4(as_type<char4>(_2820)) * int4(as_type<char4>(uint(_2806.z)))) + (reduce_add(int4(as_type<char4>(_2814)) * int4(as_type<char4>(uint(_2806.y)))) + (reduce_add(int4(as_type<char4>(_2808)) * int4(as_type<char4>(uint(_2806.x)))) + _2762.x))))))))))));
    uint _3607 = uint(cnbOutputs[_1032][_1031][_1042][1][1].y);
    uint _3613 = uint(cnbOutputs[_1032][_1031][_1042][1][1].z);
    uint _3619 = uint(cnbOutputs[_1032][_1031][_1042][1][1].w);
    uint _3625 = (_2833 + 6400u) >> 2u;
    int4 _3638 = int4(uint4(InitializerBuffer._m0[_3625], InitializerBuffer._m0[_3625 + 1u], InitializerBuffer._m0[_3625 + 2u], InitializerBuffer._m0[_3625 + 3u]));
    int _3642 = reduce_add(int4(as_type<char4>(_3601)) * int4(as_type<char4>(uint(_3638.x)))) + (reduce_add(int4(as_type<char4>(_3361)) * int4(as_type<char4>(uint(_3380.w)))) + (reduce_add(int4(as_type<char4>(_3355)) * int4(as_type<char4>(uint(_3380.z)))) + (reduce_add(int4(as_type<char4>(_3349)) * int4(as_type<char4>(uint(_3380.y)))) + (reduce_add(int4(as_type<char4>(_3343)) * int4(as_type<char4>(uint(_3380.x)))) + (reduce_add(int4(as_type<char4>(_3103)) * int4(as_type<char4>(uint(_3122.w)))) + (reduce_add(int4(as_type<char4>(_3097)) * int4(as_type<char4>(uint(_3122.z)))) + (reduce_add(int4(as_type<char4>(_3091)) * int4(as_type<char4>(uint(_3122.y)))) + (reduce_add(int4(as_type<char4>(_3085)) * int4(as_type<char4>(uint(_3122.x)))) + (reduce_add(int4(as_type<char4>(_2826)) * int4(as_type<char4>(uint(_2848.w)))) + (reduce_add(int4(as_type<char4>(_2820)) * int4(as_type<char4>(uint(_2848.z)))) + (reduce_add(int4(as_type<char4>(_2814)) * int4(as_type<char4>(uint(_2848.y)))) + (reduce_add(int4(as_type<char4>(_2808)) * int4(as_type<char4>(uint(_2848.x)))) + _2762.y))))))))))));
    uint _3656 = (_2867 + 6400u) >> 2u;
    int4 _3669 = int4(uint4(InitializerBuffer._m0[_3656], InitializerBuffer._m0[_3656 + 1u], InitializerBuffer._m0[_3656 + 2u], InitializerBuffer._m0[_3656 + 3u]));
    int _3673 = reduce_add(int4(as_type<char4>(_3601)) * int4(as_type<char4>(uint(_3669.x)))) + (reduce_add(int4(as_type<char4>(_3361)) * int4(as_type<char4>(uint(_3411.w)))) + (reduce_add(int4(as_type<char4>(_3355)) * int4(as_type<char4>(uint(_3411.z)))) + (reduce_add(int4(as_type<char4>(_3349)) * int4(as_type<char4>(uint(_3411.y)))) + (reduce_add(int4(as_type<char4>(_3343)) * int4(as_type<char4>(uint(_3411.x)))) + (reduce_add(int4(as_type<char4>(_3103)) * int4(as_type<char4>(uint(_3153.w)))) + (reduce_add(int4(as_type<char4>(_3097)) * int4(as_type<char4>(uint(_3153.z)))) + (reduce_add(int4(as_type<char4>(_3091)) * int4(as_type<char4>(uint(_3153.y)))) + (reduce_add(int4(as_type<char4>(_3085)) * int4(as_type<char4>(uint(_3153.x)))) + (reduce_add(int4(as_type<char4>(_2826)) * int4(as_type<char4>(uint(_2882.w)))) + (reduce_add(int4(as_type<char4>(_2820)) * int4(as_type<char4>(uint(_2882.z)))) + (reduce_add(int4(as_type<char4>(_2814)) * int4(as_type<char4>(uint(_2882.y)))) + (reduce_add(int4(as_type<char4>(_2808)) * int4(as_type<char4>(uint(_2882.x)))) + _2762.z))))))))))));
    uint _3687 = (_2901 + 6400u) >> 2u;
    int4 _3700 = int4(uint4(InitializerBuffer._m0[_3687], InitializerBuffer._m0[_3687 + 1u], InitializerBuffer._m0[_3687 + 2u], InitializerBuffer._m0[_3687 + 3u]));
    int _3704 = reduce_add(int4(as_type<char4>(_3601)) * int4(as_type<char4>(uint(_3700.x)))) + (reduce_add(int4(as_type<char4>(_3361)) * int4(as_type<char4>(uint(_3442.w)))) + (reduce_add(int4(as_type<char4>(_3355)) * int4(as_type<char4>(uint(_3442.z)))) + (reduce_add(int4(as_type<char4>(_3349)) * int4(as_type<char4>(uint(_3442.y)))) + (reduce_add(int4(as_type<char4>(_3343)) * int4(as_type<char4>(uint(_3442.x)))) + (reduce_add(int4(as_type<char4>(_3103)) * int4(as_type<char4>(uint(_3184.w)))) + (reduce_add(int4(as_type<char4>(_3097)) * int4(as_type<char4>(uint(_3184.z)))) + (reduce_add(int4(as_type<char4>(_3091)) * int4(as_type<char4>(uint(_3184.y)))) + (reduce_add(int4(as_type<char4>(_3085)) * int4(as_type<char4>(uint(_3184.x)))) + (reduce_add(int4(as_type<char4>(_2826)) * int4(as_type<char4>(uint(_2916.w)))) + (reduce_add(int4(as_type<char4>(_2820)) * int4(as_type<char4>(uint(_2916.z)))) + (reduce_add(int4(as_type<char4>(_2814)) * int4(as_type<char4>(uint(_2916.y)))) + (reduce_add(int4(as_type<char4>(_2808)) * int4(as_type<char4>(uint(_2916.x)))) + _2762.w))))))))))));
    uint _3718 = (_2933 + 6400u) >> 2u;
    int4 _3731 = int4(uint4(InitializerBuffer._m0[_3718], InitializerBuffer._m0[_3718 + 1u], InitializerBuffer._m0[_3718 + 2u], InitializerBuffer._m0[_3718 + 3u]));
    int _3735 = reduce_add(int4(as_type<char4>(_3601)) * int4(as_type<char4>(uint(_3731.x)))) + (reduce_add(int4(as_type<char4>(_3361)) * int4(as_type<char4>(uint(_3473.w)))) + (reduce_add(int4(as_type<char4>(_3355)) * int4(as_type<char4>(uint(_3473.z)))) + (reduce_add(int4(as_type<char4>(_3349)) * int4(as_type<char4>(uint(_3473.y)))) + (reduce_add(int4(as_type<char4>(_3343)) * int4(as_type<char4>(uint(_3473.x)))) + (reduce_add(int4(as_type<char4>(_3103)) * int4(as_type<char4>(uint(_3215.w)))) + (reduce_add(int4(as_type<char4>(_3097)) * int4(as_type<char4>(uint(_3215.z)))) + (reduce_add(int4(as_type<char4>(_3091)) * int4(as_type<char4>(uint(_3215.y)))) + (reduce_add(int4(as_type<char4>(_3085)) * int4(as_type<char4>(uint(_3215.x)))) + (reduce_add(int4(as_type<char4>(_2826)) * int4(as_type<char4>(uint(_2948.w)))) + (reduce_add(int4(as_type<char4>(_2820)) * int4(as_type<char4>(uint(_2948.z)))) + (reduce_add(int4(as_type<char4>(_2814)) * int4(as_type<char4>(uint(_2948.y)))) + (reduce_add(int4(as_type<char4>(_2808)) * int4(as_type<char4>(uint(_2948.x)))) + _2784.x))))))))))));
    uint _3749 = (_2967 + 6400u) >> 2u;
    int4 _3762 = int4(uint4(InitializerBuffer._m0[_3749], InitializerBuffer._m0[_3749 + 1u], InitializerBuffer._m0[_3749 + 2u], InitializerBuffer._m0[_3749 + 3u]));
    int _3766 = reduce_add(int4(as_type<char4>(_3601)) * int4(as_type<char4>(uint(_3762.x)))) + (reduce_add(int4(as_type<char4>(_3361)) * int4(as_type<char4>(uint(_3504.w)))) + (reduce_add(int4(as_type<char4>(_3355)) * int4(as_type<char4>(uint(_3504.z)))) + (reduce_add(int4(as_type<char4>(_3349)) * int4(as_type<char4>(uint(_3504.y)))) + (reduce_add(int4(as_type<char4>(_3343)) * int4(as_type<char4>(uint(_3504.x)))) + (reduce_add(int4(as_type<char4>(_3103)) * int4(as_type<char4>(uint(_3246.w)))) + (reduce_add(int4(as_type<char4>(_3097)) * int4(as_type<char4>(uint(_3246.z)))) + (reduce_add(int4(as_type<char4>(_3091)) * int4(as_type<char4>(uint(_3246.y)))) + (reduce_add(int4(as_type<char4>(_3085)) * int4(as_type<char4>(uint(_3246.x)))) + (reduce_add(int4(as_type<char4>(_2826)) * int4(as_type<char4>(uint(_2982.w)))) + (reduce_add(int4(as_type<char4>(_2820)) * int4(as_type<char4>(uint(_2982.z)))) + (reduce_add(int4(as_type<char4>(_2814)) * int4(as_type<char4>(uint(_2982.y)))) + (reduce_add(int4(as_type<char4>(_2808)) * int4(as_type<char4>(uint(_2982.x)))) + _2784.y))))))))))));
    uint _3780 = (_3001 + 6400u) >> 2u;
    int4 _3793 = int4(uint4(InitializerBuffer._m0[_3780], InitializerBuffer._m0[_3780 + 1u], InitializerBuffer._m0[_3780 + 2u], InitializerBuffer._m0[_3780 + 3u]));
    int _3797 = reduce_add(int4(as_type<char4>(_3601)) * int4(as_type<char4>(uint(_3793.x)))) + (reduce_add(int4(as_type<char4>(_3361)) * int4(as_type<char4>(uint(_3535.w)))) + (reduce_add(int4(as_type<char4>(_3355)) * int4(as_type<char4>(uint(_3535.z)))) + (reduce_add(int4(as_type<char4>(_3349)) * int4(as_type<char4>(uint(_3535.y)))) + (reduce_add(int4(as_type<char4>(_3343)) * int4(as_type<char4>(uint(_3535.x)))) + (reduce_add(int4(as_type<char4>(_3103)) * int4(as_type<char4>(uint(_3277.w)))) + (reduce_add(int4(as_type<char4>(_3097)) * int4(as_type<char4>(uint(_3277.z)))) + (reduce_add(int4(as_type<char4>(_3091)) * int4(as_type<char4>(uint(_3277.y)))) + (reduce_add(int4(as_type<char4>(_3085)) * int4(as_type<char4>(uint(_3277.x)))) + (reduce_add(int4(as_type<char4>(_2826)) * int4(as_type<char4>(uint(_3016.w)))) + (reduce_add(int4(as_type<char4>(_2820)) * int4(as_type<char4>(uint(_3016.z)))) + (reduce_add(int4(as_type<char4>(_2814)) * int4(as_type<char4>(uint(_3016.y)))) + (reduce_add(int4(as_type<char4>(_2808)) * int4(as_type<char4>(uint(_3016.x)))) + _2784.z))))))))))));
    uint _3811 = (_3035 + 6400u) >> 2u;
    int4 _3824 = int4(uint4(InitializerBuffer._m0[_3811], InitializerBuffer._m0[_3811 + 1u], InitializerBuffer._m0[_3811 + 2u], InitializerBuffer._m0[_3811 + 3u]));
    int _3828 = reduce_add(int4(as_type<char4>(_3601)) * int4(as_type<char4>(uint(_3824.x)))) + (reduce_add(int4(as_type<char4>(_3361)) * int4(as_type<char4>(uint(_3566.w)))) + (reduce_add(int4(as_type<char4>(_3355)) * int4(as_type<char4>(uint(_3566.z)))) + (reduce_add(int4(as_type<char4>(_3349)) * int4(as_type<char4>(uint(_3566.y)))) + (reduce_add(int4(as_type<char4>(_3343)) * int4(as_type<char4>(uint(_3566.x)))) + (reduce_add(int4(as_type<char4>(_3103)) * int4(as_type<char4>(uint(_3308.w)))) + (reduce_add(int4(as_type<char4>(_3097)) * int4(as_type<char4>(uint(_3308.z)))) + (reduce_add(int4(as_type<char4>(_3091)) * int4(as_type<char4>(uint(_3308.y)))) + (reduce_add(int4(as_type<char4>(_3085)) * int4(as_type<char4>(uint(_3308.x)))) + (reduce_add(int4(as_type<char4>(_2826)) * int4(as_type<char4>(uint(_3050.w)))) + (reduce_add(int4(as_type<char4>(_2820)) * int4(as_type<char4>(uint(_3050.z)))) + (reduce_add(int4(as_type<char4>(_2814)) * int4(as_type<char4>(uint(_3050.y)))) + (reduce_add(int4(as_type<char4>(_2808)) * int4(as_type<char4>(uint(_3050.x)))) + _2784.w))))))))))));
    int2 _3841 = _1049 / int2(2);
    uint4 _3846 = uint4(_1052) + uint4(1u, 1u, 0u, 0u);
    uint _3861 = any(uint2(_1049) >= uint2(3840u, 2160u)) ? 134217728u : (((((16u * _3846.x) + (61472u * _3846.y)) + _3846.z) + (132902464u * _3846.w)) + 132902464u);
    if (all(uint2(_3841) < uint2(1920u, 1080u)))
    {
        bool _3865 = _2745 < 16;
        float _3868 = 0.0078125;
        float _3869 = 0.00390625;
        float _3870 = _3865 ? 0.0078125 : 0.00390625;
        int4 _3874 = int4(rint(float4(int4(reduce_add(int4(as_type<char4>(_3619)) * int4(as_type<char4>(uint(_3599.w)))) + (reduce_add(int4(as_type<char4>(_3613)) * int4(as_type<char4>(uint(_3599.z)))) + (reduce_add(int4(as_type<char4>(_3607)) * int4(as_type<char4>(uint(_3599.y)))) + _3605)), reduce_add(int4(as_type<char4>(_3619)) * int4(as_type<char4>(uint(_3638.w)))) + (reduce_add(int4(as_type<char4>(_3613)) * int4(as_type<char4>(uint(_3638.z)))) + (reduce_add(int4(as_type<char4>(_3607)) * int4(as_type<char4>(uint(_3638.y)))) + _3642)), reduce_add(int4(as_type<char4>(_3619)) * int4(as_type<char4>(uint(_3669.w)))) + (reduce_add(int4(as_type<char4>(_3613)) * int4(as_type<char4>(uint(_3669.z)))) + (reduce_add(int4(as_type<char4>(_3607)) * int4(as_type<char4>(uint(_3669.y)))) + _3673)), reduce_add(int4(as_type<char4>(_3619)) * int4(as_type<char4>(uint(_3700.w)))) + (reduce_add(int4(as_type<char4>(_3613)) * int4(as_type<char4>(uint(_3700.z)))) + (reduce_add(int4(as_type<char4>(_3607)) * int4(as_type<char4>(uint(_3700.y)))) + _3704)))) * _3870));
        int4 _3901 = int4(rint(float4(int4(reduce_add(int4(as_type<char4>(_3619)) * int4(as_type<char4>(uint(_3731.w)))) + (reduce_add(int4(as_type<char4>(_3613)) * int4(as_type<char4>(uint(_3731.z)))) + (reduce_add(int4(as_type<char4>(_3607)) * int4(as_type<char4>(uint(_3731.y)))) + _3735)), reduce_add(int4(as_type<char4>(_3619)) * int4(as_type<char4>(uint(_3762.w)))) + (reduce_add(int4(as_type<char4>(_3613)) * int4(as_type<char4>(uint(_3762.z)))) + (reduce_add(int4(as_type<char4>(_3607)) * int4(as_type<char4>(uint(_3762.y)))) + _3766)), reduce_add(int4(as_type<char4>(_3619)) * int4(as_type<char4>(uint(_3793.w)))) + (reduce_add(int4(as_type<char4>(_3613)) * int4(as_type<char4>(uint(_3793.z)))) + (reduce_add(int4(as_type<char4>(_3607)) * int4(as_type<char4>(uint(_3793.y)))) + _3797)), reduce_add(int4(as_type<char4>(_3619)) * int4(as_type<char4>(uint(_3824.w)))) + (reduce_add(int4(as_type<char4>(_3613)) * int4(as_type<char4>(uint(_3824.z)))) + (reduce_add(int4(as_type<char4>(_3607)) * int4(as_type<char4>(uint(_3824.y)))) + _3828)))) * _3870));
        uint4 _3927 = uint4(int4(_3841, _2745, 0));
        uint4 _3929 = (_3927 / uint4(1u, 1u, 16u, 1u)) + uint4(1u, 1u, 0u, 0u);
        uint _3945 = _3861 >> 2u;
        uint4 _3946 = uint4(_2741);
        ScratchBuffer._m0[_3945] = _3946.x;
        ScratchBuffer._m0[_3945 + 1u] = _3946.y;
        ScratchBuffer._m0[_3945 + 2u] = _3946.z;
        ScratchBuffer._m0[_3945 + 3u] = _3946.w;
        uint _3958 = ((((((16u * _3929.x) + (30752u * _3929.y)) + (33273664u * _3929.z)) + (66547328u * _3929.w)) + (_3927.z % 16u)) + 265804928u) >> 2u;
        ScratchBuffer._m0[_3958] = (((uint(clamp(_3874.x, -128, 127)) & 255u) | ((uint(clamp(_3874.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_3874.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_3874.w, -128, 127)) & 255u) << 24u);
        ScratchBuffer._m0[_3958 + 1u] = (((uint(clamp(_3901.x, -128, 127)) & 255u) | ((uint(clamp(_3901.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_3901.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_3901.w, -128, 127)) & 255u) << 24u);
    }
    else
    {
        uint _3962 = _3861 >> 2u;
        uint4 _3963 = uint4(_2741);
        ScratchBuffer._m0[_3962] = _3963.x;
        ScratchBuffer._m0[_3962 + 1u] = _3963.y;
        ScratchBuffer._m0[_3962 + 2u] = _3963.z;
        ScratchBuffer._m0[_3962 + 3u] = _3963.w;
    }
}

