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

constant int4 _934 = {};

constant spvUnsafeArray<uint, 576> _935 = spvUnsafeArray<uint, 576>({ 33487107u, 252247551u, 4294834182u, 183889143u, 102101258u, 3286300446u, 420472854u, 470672107u, 167643405u, 4176541196u, 268301367u, 117243892u, 117382655u, 4262730502u, 168299532u, 185269243u, 4228772379u, 451539963u, 100992790u, 4142535430u, 133493499u, 67829242u, 4228114681u, 218690547u, 34466818u, 3169322247u, 286061583u, 370342135u, 4145604368u, 3873564697u, 4279624203u, 352257525u, 50926841u, 3977443579u, 4211083227u, 4280149504u, 4176226040u, 1729628398u, 4058584080u, 3706465805u, 4261478147u, 4243918086u, 51511810u, 217581057u, 4178117900u, 100269058u, 3892840440u, 4059762445u, 4093781503u, 201785840u, 4243462883u, 4010211072u, 134480376u, 470416383u, 4261347082u, 4059957507u, 4094223876u, 133493246u, 285275136u, 167447029u, 66849040u, 218105102u, 3942713360u, 4210430205u, 3690392023u, 3389327091u, 668326085u, 355129575u, 485691853u, 300931044u, 3822390726u, 3738575364u, 4161275117u, 436867307u, 15074770u, 4159572970u, 168305423u, 1273097739u, 67247630u, 3789882652u, 50992115u, 3673687294u, 4059098346u, 100785911u, 17831705u, 4127129342u, 118500368u, 49408792u, 368255750u, 1561198331u, 4092728046u, 4023068649u, 737419545u, 169598976u, 3857451255u, 3943761672u, 4076475677u, 313787943u, 67171328u, 4177980171u, 4193902848u, 3187935244u, 351922981u, 205177327u, 4144488717u, 4130077171u, 116529128u, 152440328u, 386735873u, 99546876u, 4244962582u, 100137477u, 4277662193u, 29826296u, 788855519u, 167105775u, 334759431u, 367582994u, 4111717417u, 4293924616u, 4227460584u, 3441951708u, 283707859u, 101439479u, 218954232u, 555218403u, 101120771u, 32712456u, 4278518045u, 269223172u, 926247u, 17231636u, 33746695u, 4227466747u, 66908931u, 197882u, 167835899u, 3941787651u, 184483323u, 151190777u, 117245175u, 3657498119u, 4194432760u, 252111091u, 67038198u, 4160227574u, 267516135u, 100922872u, 131585u, 303039227u, 17039632u, 4262330118u, 33812224u, 3907840503u, 167773177u, 68159235u, 133884961u, 838072562u, 166854415u, 4127851770u, 4110808333u, 319686656u, 186644467u, 4110872584u, 83101710u, 33619978u, 4209967366u, 33753581u, 4245028871u, 4093835534u, 34281997u, 202573585u, 4277204983u, 4244049651u, 4277529299u, 4244961262u, 4043706121u, 4177394434u, 4261608439u, 4228316157u, 4177656037u, 3776060418u, 17169638u, 133626360u, 920835u, 636611583u, 4226350619u, 4193192697u, 4159504629u, 3942450433u, 4093378017u, 51050229u, 335147507u, 151118827u, 218824179u, 50470659u, 4059573497u, 741099257u, 483407344u, 152636159u, 4194440667u, 4061270528u, 99029475u, 285404398u, 437190187u, 789638615u, 333062414u, 4277277961u, 250933731u, 3775336947u, 49476039u, 284157674u, 435557150u, 739438081u, 4011398980u, 4227663890u, 4110752763u, 270084627u, 4125427727u, 150798842u, 335757605u, 385618217u, 3924237869u, 3757765396u, 4211075885u, 520814605u, 421666605u, 4262272528u, 469353975u, 3369847012u, 216977079u, 99872474u, 386270455u, 4126731262u, 3725858022u, 4241752852u, 4160155365u, 3707773689u, 434300385u, 320070126u, 201451784u, 3673097712u, 336004886u, 201453317u, 216727038u, 3943628006u, 601815527u, 51105003u, 4244442354u, 66650371u, 50722823u, 101126390u, 4193716936u, 3354987503u, 316009172u, 202689009u, 3525709095u, 196349445u, 214493457u, 3768732452u, 3839876906u, 1867771062u, 3089462335u, 3581264762u, 302782973u, 2029158097u, 3974408705u, 2217067827u, 3035752938u, 1160311822u, 907542530u, 654460979u, 4010002690u, 3006420218u, 3894617147u, 4063632911u, 263312310u, 1341841650u, 3931845133u, 4011072455u, 2160528148u, 1811921429u, 4111157254u, 3688413463u, 3162555799u, 234881161u, 1406713485u, 4231656733u, 52167683u, 185701418u, 3774094912u, 298592777u, 925968142u, 2448037878u, 4046912108u, 1425424613u, 716264921u, 3704247788u, 3860794366u, 3167457361u, 486416203u, 4266252068u, 4248767825u, 4231019869u, 840430564u, 2299832832u, 3989574690u, 101361346u, 4110028819u, 3390876930u, 445986101u, 149016578u, 701496339u, 351792155u, 108859632u, 3997251642u, 3860143067u, 1673681141u, 4058188535u, 2535062518u, 469103876u, 636877297u, 234940639u, 4092267773u, 15270924u, 3522893072u, 339600668u, 150920963u, 4042713889u, 587131917u, 4131180841u, 4041741309u, 3640978439u, 3624669940u, 169473522u, 4009947404u, 318972168u, 653127444u, 3759274516u, 3804698879u, 184079337u, 3675649743u, 66909911u, 4194554113u, 3942898428u, 3691062769u, 4213493502u, 4194364923u, 116190997u, 4142137094u, 4279623424u, 4293193221u, 34140385u, 3541504233u, 147777478u, 4163564525u, 319029769u, 786101243u, 4292026107u, 131933709u, 4243968025u, 236059121u, 4145802735u, 4277408255u, 519309061u, 753129466u, 4026139925u, 4107604741u, 83561996u, 302645242u, 4194965249u, 4261938440u, 1187313u, 66447383u, 4144038931u, 4160163843u, 3992196860u, 3792249356u, 135129608u, 4211725564u, 4043640077u, 903863568u, 3893489437u, 4090565121u, 50391559u, 3860072443u, 3993174023u, 4278318338u, 4161466595u, 3959295749u, 68026107u, 200673537u, 268304639u, 49275643u, 4059622157u, 4109241848u, 184213257u, 3824934409u, 3726173224u, 201463542u, 4161794045u, 4025804796u, 4094619380u, 4260898563u, 4277860603u, 252376053u, 4110217457u, 4160818429u, 134086143u, 4076466424u, 4277794561u, 4244441849u, 4244895766u, 3994550528u, 4026404623u, 4261089279u, 50651404u, 3891845115u, 3607485440u, 4244182774u, 4178114825u, 3908371985u, 151521812u, 268370169u, 49873650u, 234486778u, 4276806919u, 4160291325u, 4244896510u, 3857902836u, 3976984803u, 151002100u, 67500310u, 3657032698u, 3808292355u, 4161734394u, 33751788u, 502396424u, 4262262533u, 4293922814u, 4211471885u, 4263641347u, 201660423u, 51645186u, 150539256u, 4126928636u, 4077392118u, 167712507u, 4244379931u, 873711378u, 3992587323u, 4177468686u, 49807126u, 3958834949u, 370338834u, 118093568u, 99819284u, 3924632838u, 67893771u, 3975205885u, 3875345894u, 3406052603u, 554691292u, 4279699445u, 4227407377u, 286142483u, 3757706019u, 4010467591u, 116455673u, 320409840u, 318703607u, 303102200u, 4110280688u, 3958520312u, 421458139u, 370210043u, 4245093663u, 234544920u, 369690660u, 234422288u, 4243983033u, 2802590461u, 4160871099u, 4212200950u, 353571311u, 234422792u, 586940931u, 251598341u, 4277735170u, 3975808784u, 4145807866u, 183426060u, 368836346u, 201210858u, 685703676u, 4211533560u, 4245036801u, 3858886919u, 4143984659u, 4142529290u, 66983653u, 3573754612u, 4227529181u, 3960661248u, 4211210270u, 722004242u, 4095015708u, 50928385u, 4245421587u, 470561523u, 620168694u, 4212187138u, 318240757u, 3758558204u, 117634815u, 184810230u, 4279175421u, 134745602u, 48239359u, 218238707u, 235926747u, 4059626472u, 199291867u, 4294773747u, 335675919u, 436004093u, 4176613138u, 184352262u, 151846642u, 3909612297u, 284488187u, 318440686u, 369166857u, 167704835u, 99813401u, 49814273u, 151457027u, 50387720u, 4260890120u, 117185784u, 284826377u, 4077648393u, 4293333010u, 49814505u, 150083088u, 637479928u, 4261545746u, 4244836091u, 4159627525u, 4109694711u, 85318637u, 3825984764u, 118291699u, 3690135813u, 150074111u, 84347384u, 4194307063u, 4127722237u, 49610996u, 67176702u, 4177003771u, 587269106u, 4260687088u, 4278780157u, 234617355u, 604239355u, 116589072u, 4294571520u, 1116141u, 4110612739u, 4277669356u, 32704768u, 268307957u, 3792173820u, 4141486323u, 100597000u });

kernel void fsr4_model_v07_fp8_no_scale_pass1(device type_RWByteAddressBuffer& ScratchBuffer [[buffer(0)]], device type_ByteAddressBuffer& InitializerBuffer [[buffer(1)]], uint3 gl_WorkGroupID [[threadgroup_position_in_grid]], uint3 gl_LocalInvocationID [[thread_position_in_threadgroup]])
{
    threadgroup spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<spvUnsafeArray<int4, 2>, 2>, 16>, 2>, 1> cnbOutputs;
    int _1034 = int(gl_LocalInvocationID.y);
    int _1035 = _1034 - 1 * (_1034 / 1);
    int _1044 = int(gl_LocalInvocationID.x);
    int _1045 = _1044 / 4;
    int _1046 = _1044 - 2 * (_1044 / 2);
    int _1048 = (_1044 - 4 * (_1044 / 4)) / 2;
    int2 _1052 = (int2(gl_WorkGroupID.xy * uint2(32u, 4u)) + (int2(_1035, _1034) * int2(32, 2))) + int2((_1045 * 2) + _1046, _1048);
    int4 _1055 = int4(_1052, 0, 0);
    int4 _1056 = _1055 - int4(1, 1, 0, 0);
    int4 _1066 = int4(uint4(InitializerBuffer._m0[864u], InitializerBuffer._m0[865u], InitializerBuffer._m0[866u], InitializerBuffer._m0[867u]));
    spvUnsafeArray<int, 16> _1027;
    _1027[0] = _1066.x;
    _1027[1] = _1066.y;
    _1027[2] = _1066.z;
    _1027[3] = _1066.w;
    int4 _1084 = int4(uint4(InitializerBuffer._m0[868u], InitializerBuffer._m0[869u], InitializerBuffer._m0[870u], InitializerBuffer._m0[871u]));
    _1027[4] = _1084.x;
    _1027[5] = _1084.y;
    _1027[6] = _1084.z;
    _1027[7] = _1084.w;
    int4 _1102 = int4(uint4(InitializerBuffer._m0[872u], InitializerBuffer._m0[873u], InitializerBuffer._m0[874u], InitializerBuffer._m0[875u]));
    _1027[8] = _1102.x;
    _1027[9] = _1102.y;
    _1027[10] = _1102.z;
    _1027[11] = _1102.w;
    int4 _1120 = int4(uint4(InitializerBuffer._m0[876u], InitializerBuffer._m0[877u], InitializerBuffer._m0[878u], InitializerBuffer._m0[879u]));
    _1027[12] = _1120.x;
    _1027[13] = _1120.y;
    _1027[14] = _1120.z;
    _1027[15] = _1120.w;
    int4 _1138 = int4(uint4(InitializerBuffer._m0[1024u], InitializerBuffer._m0[1025u], InitializerBuffer._m0[1026u], InitializerBuffer._m0[1027u]));
    int4 _1152 = int4(uint4(InitializerBuffer._m0[1028u], InitializerBuffer._m0[1029u], InitializerBuffer._m0[1030u], InitializerBuffer._m0[1031u]));
    int4 _1166 = int4(uint4(InitializerBuffer._m0[1032u], InitializerBuffer._m0[1033u], InitializerBuffer._m0[1034u], InitializerBuffer._m0[1035u]));
    int4 _1180 = int4(uint4(InitializerBuffer._m0[1036u], InitializerBuffer._m0[1037u], InitializerBuffer._m0[1038u], InitializerBuffer._m0[1039u]));
    int4 _1194 = int4(uint4(InitializerBuffer._m0[1040u], InitializerBuffer._m0[1041u], InitializerBuffer._m0[1042u], InitializerBuffer._m0[1043u]));
    int4 _1208 = int4(uint4(InitializerBuffer._m0[1044u], InitializerBuffer._m0[1045u], InitializerBuffer._m0[1046u], InitializerBuffer._m0[1047u]));
    int4 _1222 = int4(uint4(InitializerBuffer._m0[1048u], InitializerBuffer._m0[1049u], InitializerBuffer._m0[1050u], InitializerBuffer._m0[1051u]));
    int4 _1236 = int4(uint4(InitializerBuffer._m0[1052u], InitializerBuffer._m0[1053u], InitializerBuffer._m0[1054u], InitializerBuffer._m0[1055u]));
    int2 _1241 = _1056.xy;
    bool _1250;
    if (all(_1241 >= int2(0)))
    {
        _1250 = all((uint2(_1241) + uint2(2u)) < uint2(3840u, 2160u));
    }
    else
    {
        _1250 = false;
    }
    int4 _1553;
    bool _1554;
    if (_1250)
    {
        uint _1255;
        _1255 = 0u;
        spvUnsafeArray<spvUnsafeArray<uint, 4>, 9> _1028;
        for (; _1255 < 3u; _1255++)
        {
            uint _1262;
            _1262 = 0u;
            for (; _1262 < 3u; _1262++)
            {
                uint _1269 = (_1255 * 3u) + _1262;
                for (uint _1271 = 0u, _1274 = 0u; _1274 != 16u; )
                {
                    uint4 _1284 = uint4(_1056 + int4(int(_1262), int(_1255), int(_1274), 0)) + uint4(1u, 1u, 0u, 0u);
                    uint _1295 = ((((16u * _1284.x) + (61472u * _1284.y)) + _1284.z) + (132902464u * _1284.w)) >> 2u;
                    _1028[_1269][_1271] = ScratchBuffer._m0[_1295];
                    _1028[_1269][_1271 + 1u] = ScratchBuffer._m0[_1295 + 1u];
                    _1028[_1269][_1271 + 2u] = ScratchBuffer._m0[_1295 + 2u];
                    _1028[_1269][_1271 + 3u] = ScratchBuffer._m0[_1295 + 3u];
                    _1271 += 4u;
                    _1274 += 16u;
                    continue;
                }
            }
        }
        uint _1328;
        _1328 = 0u;
        for (; _1328 < 3u; _1328++)
        {
            uint _1335;
            _1335 = 0u;
            for (; _1335 < 3u; _1335++)
            {
                uint _1342 = (_1328 * 3u) + _1335;
                uint _1344;
                _1344 = 0u;
                for (; _1344 != 16u; _1344++)
                {
                    for (uint _1351 = 0u, _1354 = 0u; _1354 != 16u; )
                    {
                        uint _1364 = ((((256u * _1335) + (768u * _1328)) + _1354) + (16u * _1344)) >> 2u;
                        _1027[_1344] = reduce_add(int4(as_type<char4>(_1028[_1342][_1351])) * int4(as_type<char4>(_935[_1364]))) + _1027[_1344];
                        _1027[_1344] = reduce_add(int4(as_type<char4>(_1028[_1342][_1351 + 1u])) * int4(as_type<char4>(_935[_1364 + 1u]))) + _1027[_1344];
                        _1027[_1344] = reduce_add(int4(as_type<char4>(_1028[_1342][_1351 + 2u])) * int4(as_type<char4>(_935[_1364 + 2u]))) + _1027[_1344];
                        _1027[_1344] = reduce_add(int4(as_type<char4>(_1028[_1342][_1351 + 3u])) * int4(as_type<char4>(_935[_1364 + 3u]))) + _1027[_1344];
                        _1351 += 4u;
                        _1354 += 16u;
                        continue;
                    }
                }
            }
        }
        _1553 = int4(int(_1028[4][0]), int(_1028[4][1]), int(_1028[4][2]), int(_1028[4][3]));
        _1554 = true;
    }
    else
    {
        uint _1401;
        int4 _1404;
        bool _1406;
        _1401 = 0u;
        _1404 = _934;
        _1406 = false;
        spvUnsafeArray<uint, 4> _1029;
        int4 _1405;
        bool _1407;
        for (; _1401 < 3u; _1401++, _1404 = _1405, _1406 = _1407)
        {
            uint _1412;
            _1412 = 0u;
            _1405 = _1404;
            _1407 = _1406;
            int4 _1415;
            bool _1416;
            for (; _1412 < 3u; _1412++, _1405 = _1415, _1407 = _1416)
            {
                int _1420 = int(_1412);
                int _1421 = int(_1401);
                int2 _1424 = (_1056 + int4(_1420, _1421, 0, 0)).xy;
                bool2 _1425 = _1424 >= int2(0);
                bool2 _1426 = _1424 < int2(3840, 2160);
                if (!all(bool2(_1425.x && _1426.x, _1425.y && _1426.y)))
                {
                    _1415 = _1405;
                    _1416 = _1407;
                    continue;
                }
                for (uint _1433 = 0u, _1436 = 0u; _1436 != 16u; )
                {
                    uint4 _1444 = uint4(_1056 + int4(_1420, _1421, int(_1436), 0)) + uint4(1u, 1u, 0u, 0u);
                    uint _1455 = ((((16u * _1444.x) + (61472u * _1444.y)) + _1444.z) + (132902464u * _1444.w)) >> 2u;
                    _1029[_1433] = ScratchBuffer._m0[_1455];
                    _1029[_1433 + 1u] = ScratchBuffer._m0[_1455 + 1u];
                    _1029[_1433 + 2u] = ScratchBuffer._m0[_1455 + 2u];
                    _1029[_1433 + 3u] = ScratchBuffer._m0[_1455 + 3u];
                    _1433 += 4u;
                    _1436 += 16u;
                    continue;
                }
                bool _1478;
                if (_1412 == 1u)
                {
                    _1478 = _1401 == 1u;
                }
                else
                {
                    _1478 = false;
                }
                int4 _1494;
                if (_1478)
                {
                    _1494 = int4(int(_1029[0]), int(_1029[1]), int(_1029[2]), int(_1029[3]));
                }
                else
                {
                    _1494 = _1405;
                }
                uint _1497;
                _1497 = 0u;
                for (; _1497 != 16u; _1497++)
                {
                    for (uint _1504 = 0u, _1507 = 0u; _1507 != 16u; )
                    {
                        uint _1517 = ((((256u * _1412) + (768u * _1401)) + _1507) + (16u * _1497)) >> 2u;
                        _1027[_1497] = reduce_add(int4(as_type<char4>(_1029[_1504])) * int4(as_type<char4>(_935[_1517]))) + _1027[_1497];
                        _1027[_1497] = reduce_add(int4(as_type<char4>(_1029[_1504 + 1u])) * int4(as_type<char4>(_935[_1517 + 1u]))) + _1027[_1497];
                        _1027[_1497] = reduce_add(int4(as_type<char4>(_1029[_1504 + 2u])) * int4(as_type<char4>(_935[_1517 + 2u]))) + _1027[_1497];
                        _1027[_1497] = reduce_add(int4(as_type<char4>(_1029[_1504 + 3u])) * int4(as_type<char4>(_935[_1517 + 3u]))) + _1027[_1497];
                        _1504 += 4u;
                        _1507 += 16u;
                        continue;
                    }
                }
                _1415 = _1494;
                _1416 = _1478 ? true : _1407;
            }
        }
        _1553 = _1404;
        _1554 = _1406;
    }
    spvUnsafeArray<uint, 4> _1030;
    for (uint _1556 = 0u; _1556 != 16u; )
    {
        int4 _1572 = int4(_1027[_1556], _1027[_1556 + 1u], _1027[_1556 + 2u], _1027[_1556 + 3u]);
        int4 _1577 = ((_1572 + int4(63)) + ((_1572 >> int4(7)) & int4(1))) >> int4(7);
        _1030[_1556 / 4u] = (((uint(clamp(_1577.x, -128, 127)) & 255u) | ((uint(clamp(_1577.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1577.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1577.w, -128, 127)) & 255u) << 24u);
        _1556 += 4u;
        continue;
    }
    int4 _1991 = max(int4(reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(100474594u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(4143780626u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(1079192345u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(280278737u))) + _1138.x))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(129481743u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(3097438243u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(4057816112u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(3292347352u))) + _1138.y))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(540935165u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(84613591u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(250215752u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(4261472534u))) + _1138.z))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(575337678u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(3629567216u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(1012337685u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(745830899u))) + _1138.w)))), int4(0));
    int4 _1996 = ((_1991 + int4(255)) + ((_1991 >> int4(9)) & int4(1))) >> int4(9);
    uint _2018 = (((uint(clamp(_1996.x, -128, 127)) & 255u) | ((uint(clamp(_1996.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1996.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1996.w, -128, 127)) & 255u) << 24u);
    int4 _2020 = max(int4(reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(3857252869u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(688322546u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(432473804u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(236458245u))) + _1152.x))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(3873102096u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(1176697318u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(4197058535u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(3774414322u))) + _1152.y))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(3639094749u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(4058393855u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(1028937210u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(719759820u))) + _1152.z))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(3842651438u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(3921806861u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(4281072588u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(168311048u))) + _1152.w)))), int4(0));
    int4 _2025 = ((_2020 + int4(255)) + ((_2020 >> int4(9)) & int4(1))) >> int4(9);
    uint _2047 = (((uint(clamp(_2025.x, -128, 127)) & 255u) | ((uint(clamp(_2025.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2025.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2025.w, -128, 127)) & 255u) << 24u);
    int4 _2049 = max(int4(reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(3823579100u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(3721135115u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(1281246477u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(1300349351u))) + _1166.x))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(3407872473u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(438231290u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(3963674156u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(3841251070u))) + _1166.y))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(987933577u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(4071750170u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(4228501249u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(688839964u))) + _1166.z))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(3558022893u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(3421444600u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(252257532u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(21096981u))) + _1166.w)))), int4(0));
    int4 _2054 = ((_2049 + int4(255)) + ((_2049 >> int4(9)) & int4(1))) >> int4(9);
    uint _2076 = (((uint(clamp(_2054.x, -128, 127)) & 255u) | ((uint(clamp(_2054.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2054.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2054.w, -128, 127)) & 255u) << 24u);
    int4 _2078 = max(int4(reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(291119312u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(1378497352u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(2221740761u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(3471783505u))) + _1180.x))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(3659072998u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(922874870u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(4164540146u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(50190110u))) + _1180.y))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(4194440654u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(4106611685u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(4108639936u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(3236307425u))) + _1180.z))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(3856459476u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(4222682104u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(120129275u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(4182302514u))) + _1180.w)))), int4(0));
    int4 _2083 = ((_2078 + int4(255)) + ((_2078 >> int4(9)) & int4(1))) >> int4(9);
    uint _2105 = (((uint(clamp(_2083.x, -128, 127)) & 255u) | ((uint(clamp(_2083.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2083.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2083.w, -128, 127)) & 255u) << 24u);
    int4 _2107 = max(int4(reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(3837866295u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(3987565847u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(3247043295u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(4203910435u))) + _1194.x))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(1290523067u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(3468038129u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(3977702121u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(1174988346u))) + _1194.y))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(71571926u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(606220340u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(3342867926u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(3607564064u))) + _1194.z))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(730407219u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(2772098269u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(636939703u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(3997810724u))) + _1194.w)))), int4(0));
    int4 _2112 = ((_2107 + int4(255)) + ((_2107 >> int4(9)) & int4(1))) >> int4(9);
    uint _2134 = (((uint(clamp(_2112.x, -128, 127)) & 255u) | ((uint(clamp(_2112.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2112.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2112.w, -128, 127)) & 255u) << 24u);
    int4 _2136 = max(int4(reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(184289277u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(300172030u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(690292933u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(3676441332u))) + _1208.x))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(392402365u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(337580577u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(41945372u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(707265965u))) + _1208.y))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(121977637u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(4225167881u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(33294551u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(4046771686u))) + _1208.z))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(150811624u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(3975023929u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(751371514u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(203164448u))) + _1208.w)))), int4(0));
    int4 _2141 = ((_2136 + int4(255)) + ((_2136 >> int4(9)) & int4(1))) >> int4(9);
    uint _2163 = (((uint(clamp(_2141.x, -128, 127)) & 255u) | ((uint(clamp(_2141.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2141.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2141.w, -128, 127)) & 255u) << 24u);
    int4 _2165 = max(int4(reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(3813522413u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(3674470647u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(283976398u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(4192594693u))) + _1222.x))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(870460412u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(4074376190u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(304033007u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(3942248281u))) + _1222.y))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(510990029u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(1279671405u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(2155870682u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(3202364742u))) + _1222.z))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(4206610938u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(4277597662u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(4196461015u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(4110679243u))) + _1222.w)))), int4(0));
    int4 _2170 = ((_2165 + int4(255)) + ((_2165 >> int4(9)) & int4(1))) >> int4(9);
    uint _2192 = (((uint(clamp(_2170.x, -128, 127)) & 255u) | ((uint(clamp(_2170.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2170.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2170.w, -128, 127)) & 255u) << 24u);
    int4 _2194 = max(int4(reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(415276319u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(2865107991u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(3387632711u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(3842587593u))) + _1236.x))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(1771418068u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(3079655897u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(336049632u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(721603421u))) + _1236.y))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(667605182u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(212724188u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(4177716398u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(942656340u))) + _1236.z))), reduce_add(int4(as_type<char4>(_1030[3])) * int4(as_type<char4>(173453501u))) + (reduce_add(int4(as_type<char4>(_1030[2])) * int4(as_type<char4>(538124032u))) + (reduce_add(int4(as_type<char4>(_1030[1])) * int4(as_type<char4>(4102700542u))) + (reduce_add(int4(as_type<char4>(_1030[0])) * int4(as_type<char4>(776272072u))) + _1236.w)))), int4(0));
    int4 _2199 = ((_2194 + int4(255)) + ((_2194 >> int4(9)) & int4(1))) >> int4(9);
    uint _2221 = (((uint(clamp(_2199.x, -128, 127)) & 255u) | ((uint(clamp(_2199.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2199.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2199.w, -128, 127)) & 255u) << 24u);
    int4 _2231 = int4(uint4(InitializerBuffer._m0[1184u], InitializerBuffer._m0[1185u], InitializerBuffer._m0[1186u], InitializerBuffer._m0[1187u]));
    int4 _2245 = int4(uint4(InitializerBuffer._m0[1188u], InitializerBuffer._m0[1189u], InitializerBuffer._m0[1190u], InitializerBuffer._m0[1191u]));
    int4 _2259 = int4(uint4(InitializerBuffer._m0[1192u], InitializerBuffer._m0[1193u], InitializerBuffer._m0[1194u], InitializerBuffer._m0[1195u]));
    int4 _2273 = int4(uint4(InitializerBuffer._m0[1196u], InitializerBuffer._m0[1197u], InitializerBuffer._m0[1198u], InitializerBuffer._m0[1199u]));
    int4 _2563;
    if (!_1554)
    {
        uint4 _2538 = uint4(_1055) + uint4(1u, 1u, 0u, 0u);
        uint _2549 = ((((16u * _2538.x) + (61472u * _2538.y)) + _2538.z) + (132902464u * _2538.w)) >> 2u;
        _2563 = int4(uint4(ScratchBuffer._m0[_2549], ScratchBuffer._m0[_2549 + 1u], ScratchBuffer._m0[_2549 + 2u], ScratchBuffer._m0[_2549 + 3u]));
    }
    else
    {
        _2563 = _1553;
    }
    uint _2566 = uint(_2563.x);
    float4 _2580 = float4(int4(reduce_add(int4(as_type<char4>(_2221)) * int4(as_type<char4>(4162116684u))) + (reduce_add(int4(as_type<char4>(_2192)) * int4(as_type<char4>(3954033360u))) + (reduce_add(int4(as_type<char4>(_2163)) * int4(as_type<char4>(3358925855u))) + (reduce_add(int4(as_type<char4>(_2134)) * int4(as_type<char4>(3980265016u))) + (reduce_add(int4(as_type<char4>(_2105)) * int4(as_type<char4>(538061896u))) + (reduce_add(int4(as_type<char4>(_2076)) * int4(as_type<char4>(254933757u))) + (reduce_add(int4(as_type<char4>(_2047)) * int4(as_type<char4>(4077320997u))) + (reduce_add(int4(as_type<char4>(_2018)) * int4(as_type<char4>(1187036184u))) + _2231.x))))))), reduce_add(int4(as_type<char4>(_2221)) * int4(as_type<char4>(4212963366u))) + (reduce_add(int4(as_type<char4>(_2192)) * int4(as_type<char4>(276882942u))) + (reduce_add(int4(as_type<char4>(_2163)) * int4(as_type<char4>(149550845u))) + (reduce_add(int4(as_type<char4>(_2134)) * int4(as_type<char4>(3710243842u))) + (reduce_add(int4(as_type<char4>(_2105)) * int4(as_type<char4>(3921548919u))) + (reduce_add(int4(as_type<char4>(_2076)) * int4(as_type<char4>(3889823244u))) + (reduce_add(int4(as_type<char4>(_2047)) * int4(as_type<char4>(4208517931u))) + (reduce_add(int4(as_type<char4>(_2018)) * int4(as_type<char4>(4145732369u))) + _2231.y))))))), reduce_add(int4(as_type<char4>(_2221)) * int4(as_type<char4>(1424739228u))) + (reduce_add(int4(as_type<char4>(_2192)) * int4(as_type<char4>(4107909195u))) + (reduce_add(int4(as_type<char4>(_2163)) * int4(as_type<char4>(318954510u))) + (reduce_add(int4(as_type<char4>(_2134)) * int4(as_type<char4>(1980894457u))) + (reduce_add(int4(as_type<char4>(_2105)) * int4(as_type<char4>(787532925u))) + (reduce_add(int4(as_type<char4>(_2076)) * int4(as_type<char4>(4029752702u))) + (reduce_add(int4(as_type<char4>(_2047)) * int4(as_type<char4>(3802726440u))) + (reduce_add(int4(as_type<char4>(_2018)) * int4(as_type<char4>(4226375872u))) + _2231.z))))))), reduce_add(int4(as_type<char4>(_2221)) * int4(as_type<char4>(1980272684u))) + (reduce_add(int4(as_type<char4>(_2192)) * int4(as_type<char4>(1135061831u))) + (reduce_add(int4(as_type<char4>(_2163)) * int4(as_type<char4>(669352182u))) + (reduce_add(int4(as_type<char4>(_2134)) * int4(as_type<char4>(4028772183u))) + (reduce_add(int4(as_type<char4>(_2105)) * int4(as_type<char4>(4043966546u))) + (reduce_add(int4(as_type<char4>(_2076)) * int4(as_type<char4>(124001456u))) + (reduce_add(int4(as_type<char4>(_2047)) * int4(as_type<char4>(202762474u))) + (reduce_add(int4(as_type<char4>(_2018)) * int4(as_type<char4>(1706805815u))) + _2231.w)))))))));
    int4 _2585 = int4(rint(((float4(int4(int(_2566 << 24u) >> 24, int(_2566 << 16u) >> 24, int(_2566 << 8u) >> 24, _2563.x >> 24)) * 0.015625) + (_2580 * 0.00048828125)) * 32.0));
    uint _2611 = uint(_2563.y);
    float4 _2625 = float4(int4(reduce_add(int4(as_type<char4>(_2221)) * int4(as_type<char4>(774694449u))) + (reduce_add(int4(as_type<char4>(_2192)) * int4(as_type<char4>(4194635271u))) + (reduce_add(int4(as_type<char4>(_2163)) * int4(as_type<char4>(186376913u))) + (reduce_add(int4(as_type<char4>(_2134)) * int4(as_type<char4>(774949513u))) + (reduce_add(int4(as_type<char4>(_2105)) * int4(as_type<char4>(2990550265u))) + (reduce_add(int4(as_type<char4>(_2076)) * int4(as_type<char4>(3226918146u))) + (reduce_add(int4(as_type<char4>(_2047)) * int4(as_type<char4>(3976603928u))) + (reduce_add(int4(as_type<char4>(_2018)) * int4(as_type<char4>(2418202113u))) + _2245.x))))))), reduce_add(int4(as_type<char4>(_2221)) * int4(as_type<char4>(1172703972u))) + (reduce_add(int4(as_type<char4>(_2192)) * int4(as_type<char4>(200497203u))) + (reduce_add(int4(as_type<char4>(_2163)) * int4(as_type<char4>(3738085608u))) + (reduce_add(int4(as_type<char4>(_2134)) * int4(as_type<char4>(285621983u))) + (reduce_add(int4(as_type<char4>(_2105)) * int4(as_type<char4>(352785674u))) + (reduce_add(int4(as_type<char4>(_2076)) * int4(as_type<char4>(3760255489u))) + (reduce_add(int4(as_type<char4>(_2047)) * int4(as_type<char4>(4073650911u))) + (reduce_add(int4(as_type<char4>(_2018)) * int4(as_type<char4>(3508276774u))) + _2245.y))))))), reduce_add(int4(as_type<char4>(_2221)) * int4(as_type<char4>(654190813u))) + (reduce_add(int4(as_type<char4>(_2192)) * int4(as_type<char4>(3780462039u))) + (reduce_add(int4(as_type<char4>(_2163)) * int4(as_type<char4>(3687633348u))) + (reduce_add(int4(as_type<char4>(_2134)) * int4(as_type<char4>(416672766u))) + (reduce_add(int4(as_type<char4>(_2105)) * int4(as_type<char4>(1003800984u))) + (reduce_add(int4(as_type<char4>(_2076)) * int4(as_type<char4>(953565646u))) + (reduce_add(int4(as_type<char4>(_2047)) * int4(as_type<char4>(3895194656u))) + (reduce_add(int4(as_type<char4>(_2018)) * int4(as_type<char4>(217659445u))) + _2245.z))))))), reduce_add(int4(as_type<char4>(_2221)) * int4(as_type<char4>(3254184689u))) + (reduce_add(int4(as_type<char4>(_2192)) * int4(as_type<char4>(4103985911u))) + (reduce_add(int4(as_type<char4>(_2163)) * int4(as_type<char4>(484521682u))) + (reduce_add(int4(as_type<char4>(_2134)) * int4(as_type<char4>(4231536635u))) + (reduce_add(int4(as_type<char4>(_2105)) * int4(as_type<char4>(604570192u))) + (reduce_add(int4(as_type<char4>(_2076)) * int4(as_type<char4>(4146328834u))) + (reduce_add(int4(as_type<char4>(_2047)) * int4(as_type<char4>(419829743u))) + (reduce_add(int4(as_type<char4>(_2018)) * int4(as_type<char4>(4028172276u))) + _2245.w)))))))));
    int4 _2630 = int4(rint(((float4(int4(int(_2611 << 24u) >> 24, int(_2611 << 16u) >> 24, int(_2611 << 8u) >> 24, _2563.y >> 24)) * 0.015625) + (_2625 * 0.00048828125)) * 32.0));
    uint _2656 = uint(_2563.z);
    float4 _2670 = float4(int4(reduce_add(int4(as_type<char4>(_2221)) * int4(as_type<char4>(2516849675u))) + (reduce_add(int4(as_type<char4>(_2192)) * int4(as_type<char4>(3868215616u))) + (reduce_add(int4(as_type<char4>(_2163)) * int4(as_type<char4>(168446972u))) + (reduce_add(int4(as_type<char4>(_2134)) * int4(as_type<char4>(137564127u))) + (reduce_add(int4(as_type<char4>(_2105)) * int4(as_type<char4>(3776438114u))) + (reduce_add(int4(as_type<char4>(_2076)) * int4(as_type<char4>(26217144u))) + (reduce_add(int4(as_type<char4>(_2047)) * int4(as_type<char4>(1025393925u))) + (reduce_add(int4(as_type<char4>(_2018)) * int4(as_type<char4>(3604020516u))) + _2259.x))))))), reduce_add(int4(as_type<char4>(_2221)) * int4(as_type<char4>(2930637809u))) + (reduce_add(int4(as_type<char4>(_2192)) * int4(as_type<char4>(3918341323u))) + (reduce_add(int4(as_type<char4>(_2163)) * int4(as_type<char4>(3523301153u))) + (reduce_add(int4(as_type<char4>(_2134)) * int4(as_type<char4>(4114893368u))) + (reduce_add(int4(as_type<char4>(_2105)) * int4(as_type<char4>(3674533729u))) + (reduce_add(int4(as_type<char4>(_2076)) * int4(as_type<char4>(696987151u))) + (reduce_add(int4(as_type<char4>(_2047)) * int4(as_type<char4>(85531089u))) + (reduce_add(int4(as_type<char4>(_2018)) * int4(as_type<char4>(1209208035u))) + _2259.y))))))), reduce_add(int4(as_type<char4>(_2221)) * int4(as_type<char4>(1225853968u))) + (reduce_add(int4(as_type<char4>(_2192)) * int4(as_type<char4>(670362837u))) + (reduce_add(int4(as_type<char4>(_2163)) * int4(as_type<char4>(68854751u))) + (reduce_add(int4(as_type<char4>(_2134)) * int4(as_type<char4>(3792765466u))) + (reduce_add(int4(as_type<char4>(_2105)) * int4(as_type<char4>(3907707906u))) + (reduce_add(int4(as_type<char4>(_2076)) * int4(as_type<char4>(4027257081u))) + (reduce_add(int4(as_type<char4>(_2047)) * int4(as_type<char4>(451415281u))) + (reduce_add(int4(as_type<char4>(_2018)) * int4(as_type<char4>(322957338u))) + _2259.z))))))), reduce_add(int4(as_type<char4>(_2221)) * int4(as_type<char4>(4127001156u))) + (reduce_add(int4(as_type<char4>(_2192)) * int4(as_type<char4>(3878497251u))) + (reduce_add(int4(as_type<char4>(_2163)) * int4(as_type<char4>(369560038u))) + (reduce_add(int4(as_type<char4>(_2134)) * int4(as_type<char4>(322379925u))) + (reduce_add(int4(as_type<char4>(_2105)) * int4(as_type<char4>(569782979u))) + (reduce_add(int4(as_type<char4>(_2076)) * int4(as_type<char4>(1040696407u))) + (reduce_add(int4(as_type<char4>(_2047)) * int4(as_type<char4>(32295923u))) + (reduce_add(int4(as_type<char4>(_2018)) * int4(as_type<char4>(2252846507u))) + _2259.w)))))))));
    int4 _2675 = int4(rint(((float4(int4(int(_2656 << 24u) >> 24, int(_2656 << 16u) >> 24, int(_2656 << 8u) >> 24, _2563.z >> 24)) * 0.015625) + (_2670 * 0.00048828125)) * 32.0));
    uint _2701 = uint(_2563.w);
    float4 _2715 = float4(int4(reduce_add(int4(as_type<char4>(_2221)) * int4(as_type<char4>(189069848u))) + (reduce_add(int4(as_type<char4>(_2192)) * int4(as_type<char4>(9192885u))) + (reduce_add(int4(as_type<char4>(_2163)) * int4(as_type<char4>(817555751u))) + (reduce_add(int4(as_type<char4>(_2134)) * int4(as_type<char4>(4161459999u))) + (reduce_add(int4(as_type<char4>(_2105)) * int4(as_type<char4>(521674604u))) + (reduce_add(int4(as_type<char4>(_2076)) * int4(as_type<char4>(704439068u))) + (reduce_add(int4(as_type<char4>(_2047)) * int4(as_type<char4>(3635746845u))) + (reduce_add(int4(as_type<char4>(_2018)) * int4(as_type<char4>(170586427u))) + _2273.x))))))), reduce_add(int4(as_type<char4>(_2221)) * int4(as_type<char4>(1088870386u))) + (reduce_add(int4(as_type<char4>(_2192)) * int4(as_type<char4>(163584483u))) + (reduce_add(int4(as_type<char4>(_2163)) * int4(as_type<char4>(4294628385u))) + (reduce_add(int4(as_type<char4>(_2134)) * int4(as_type<char4>(4196873716u))) + (reduce_add(int4(as_type<char4>(_2105)) * int4(as_type<char4>(4276680251u))) + (reduce_add(int4(as_type<char4>(_2076)) * int4(as_type<char4>(3931042050u))) + (reduce_add(int4(as_type<char4>(_2047)) * int4(as_type<char4>(3877644029u))) + (reduce_add(int4(as_type<char4>(_2018)) * int4(as_type<char4>(3957198826u))) + _2273.y))))))), reduce_add(int4(as_type<char4>(_2221)) * int4(as_type<char4>(936896418u))) + (reduce_add(int4(as_type<char4>(_2192)) * int4(as_type<char4>(118693596u))) + (reduce_add(int4(as_type<char4>(_2163)) * int4(as_type<char4>(3960908544u))) + (reduce_add(int4(as_type<char4>(_2134)) * int4(as_type<char4>(3139641542u))) + (reduce_add(int4(as_type<char4>(_2105)) * int4(as_type<char4>(3523598521u))) + (reduce_add(int4(as_type<char4>(_2076)) * int4(as_type<char4>(3943111u))) + (reduce_add(int4(as_type<char4>(_2047)) * int4(as_type<char4>(17166853u))) + (reduce_add(int4(as_type<char4>(_2018)) * int4(as_type<char4>(3156040259u))) + _2273.z))))))), reduce_add(int4(as_type<char4>(_2221)) * int4(as_type<char4>(538238744u))) + (reduce_add(int4(as_type<char4>(_2192)) * int4(as_type<char4>(3933206757u))) + (reduce_add(int4(as_type<char4>(_2163)) * int4(as_type<char4>(315416131u))) + (reduce_add(int4(as_type<char4>(_2134)) * int4(as_type<char4>(32566528u))) + (reduce_add(int4(as_type<char4>(_2105)) * int4(as_type<char4>(3188121477u))) + (reduce_add(int4(as_type<char4>(_2076)) * int4(as_type<char4>(486151964u))) + (reduce_add(int4(as_type<char4>(_2047)) * int4(as_type<char4>(4112652087u))) + (reduce_add(int4(as_type<char4>(_2018)) * int4(as_type<char4>(71040446u))) + _2273.w)))))))));
    int4 _2720 = int4(rint(((float4(int4(int(_2701 << 24u) >> 24, int(_2701 << 16u) >> 24, int(_2701 << 8u) >> 24, _2563.w >> 24)) * 0.015625) + (_2715 * 0.00048828125)) * 32.0));
    int4 _2744 = int4(int((((uint(clamp(_2585.x, -128, 127)) & 255u) | ((uint(clamp(_2585.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2585.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2585.w, -128, 127)) & 255u) << 24u)), int((((uint(clamp(_2630.x, -128, 127)) & 255u) | ((uint(clamp(_2630.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2630.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2630.w, -128, 127)) & 255u) << 24u)), int((((uint(clamp(_2675.x, -128, 127)) & 255u) | ((uint(clamp(_2675.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2675.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2675.w, -128, 127)) & 255u) << 24u)), int((((uint(clamp(_2720.x, -128, 127)) & 255u) | ((uint(clamp(_2720.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2720.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2720.w, -128, 127)) & 255u) << 24u)));
    cnbOutputs[_1035][_1034][_1045][_1046][_1048] = _2744;
    threadgroup_barrier(mem_flags::mem_threadgroup);
    int _2748 = 8 * (_1046 + (2 * _1048));
    uint _2749 = uint(_2748);
    uint _2752 = ((4u * _2749) + 6912u) >> 2u;
    int4 _2765 = int4(uint4(InitializerBuffer._m0[_2752], InitializerBuffer._m0[_2752 + 1u], InitializerBuffer._m0[_2752 + 2u], InitializerBuffer._m0[_2752 + 3u]));
    uint _2771 = uint(_2748 + 4);
    uint _2774 = ((4u * _2771) + 6912u) >> 2u;
    int4 _2787 = int4(uint4(InitializerBuffer._m0[_2774], InitializerBuffer._m0[_2774 + 1u], InitializerBuffer._m0[_2774 + 2u], InitializerBuffer._m0[_2774 + 3u]));
    uint _2794 = 16u * _2749;
    uint _2796 = (_2794 + 4864u) >> 2u;
    int4 _2809 = int4(uint4(InitializerBuffer._m0[_2796], InitializerBuffer._m0[_2796 + 1u], InitializerBuffer._m0[_2796 + 2u], InitializerBuffer._m0[_2796 + 3u]));
    uint _2811 = uint(cnbOutputs[_1035][_1034][_1045][0][0].x);
    uint _2817 = uint(cnbOutputs[_1035][_1034][_1045][0][0].y);
    uint _2823 = uint(cnbOutputs[_1035][_1034][_1045][0][0].z);
    uint _2829 = uint(cnbOutputs[_1035][_1034][_1045][0][0].w);
    uint _2836 = 16u * uint(1 + _2748);
    uint _2838 = (_2836 + 4864u) >> 2u;
    int4 _2851 = int4(uint4(InitializerBuffer._m0[_2838], InitializerBuffer._m0[_2838 + 1u], InitializerBuffer._m0[_2838 + 2u], InitializerBuffer._m0[_2838 + 3u]));
    uint _2870 = 16u * uint(2 + _2748);
    uint _2872 = (_2870 + 4864u) >> 2u;
    int4 _2885 = int4(uint4(InitializerBuffer._m0[_2872], InitializerBuffer._m0[_2872 + 1u], InitializerBuffer._m0[_2872 + 2u], InitializerBuffer._m0[_2872 + 3u]));
    uint _2904 = 16u * uint(3 + _2748);
    uint _2906 = (_2904 + 4864u) >> 2u;
    int4 _2919 = int4(uint4(InitializerBuffer._m0[_2906], InitializerBuffer._m0[_2906 + 1u], InitializerBuffer._m0[_2906 + 2u], InitializerBuffer._m0[_2906 + 3u]));
    uint _2936 = 16u * _2771;
    uint _2938 = (_2936 + 4864u) >> 2u;
    int4 _2951 = int4(uint4(InitializerBuffer._m0[_2938], InitializerBuffer._m0[_2938 + 1u], InitializerBuffer._m0[_2938 + 2u], InitializerBuffer._m0[_2938 + 3u]));
    uint _2970 = 16u * uint(5 + _2748);
    uint _2972 = (_2970 + 4864u) >> 2u;
    int4 _2985 = int4(uint4(InitializerBuffer._m0[_2972], InitializerBuffer._m0[_2972 + 1u], InitializerBuffer._m0[_2972 + 2u], InitializerBuffer._m0[_2972 + 3u]));
    uint _3004 = 16u * uint(6 + _2748);
    uint _3006 = (_3004 + 4864u) >> 2u;
    int4 _3019 = int4(uint4(InitializerBuffer._m0[_3006], InitializerBuffer._m0[_3006 + 1u], InitializerBuffer._m0[_3006 + 2u], InitializerBuffer._m0[_3006 + 3u]));
    uint _3038 = 16u * uint(7 + _2748);
    uint _3040 = (_3038 + 4864u) >> 2u;
    int4 _3053 = int4(uint4(InitializerBuffer._m0[_3040], InitializerBuffer._m0[_3040 + 1u], InitializerBuffer._m0[_3040 + 2u], InitializerBuffer._m0[_3040 + 3u]));
    uint _3073 = (_2794 + 5376u) >> 2u;
    int4 _3086 = int4(uint4(InitializerBuffer._m0[_3073], InitializerBuffer._m0[_3073 + 1u], InitializerBuffer._m0[_3073 + 2u], InitializerBuffer._m0[_3073 + 3u]));
    uint _3088 = uint(cnbOutputs[_1035][_1034][_1045][1][0].x);
    uint _3094 = uint(cnbOutputs[_1035][_1034][_1045][1][0].y);
    uint _3100 = uint(cnbOutputs[_1035][_1034][_1045][1][0].z);
    uint _3106 = uint(cnbOutputs[_1035][_1034][_1045][1][0].w);
    uint _3112 = (_2836 + 5376u) >> 2u;
    int4 _3125 = int4(uint4(InitializerBuffer._m0[_3112], InitializerBuffer._m0[_3112 + 1u], InitializerBuffer._m0[_3112 + 2u], InitializerBuffer._m0[_3112 + 3u]));
    uint _3143 = (_2870 + 5376u) >> 2u;
    int4 _3156 = int4(uint4(InitializerBuffer._m0[_3143], InitializerBuffer._m0[_3143 + 1u], InitializerBuffer._m0[_3143 + 2u], InitializerBuffer._m0[_3143 + 3u]));
    uint _3174 = (_2904 + 5376u) >> 2u;
    int4 _3187 = int4(uint4(InitializerBuffer._m0[_3174], InitializerBuffer._m0[_3174 + 1u], InitializerBuffer._m0[_3174 + 2u], InitializerBuffer._m0[_3174 + 3u]));
    uint _3205 = (_2936 + 5376u) >> 2u;
    int4 _3218 = int4(uint4(InitializerBuffer._m0[_3205], InitializerBuffer._m0[_3205 + 1u], InitializerBuffer._m0[_3205 + 2u], InitializerBuffer._m0[_3205 + 3u]));
    uint _3236 = (_2970 + 5376u) >> 2u;
    int4 _3249 = int4(uint4(InitializerBuffer._m0[_3236], InitializerBuffer._m0[_3236 + 1u], InitializerBuffer._m0[_3236 + 2u], InitializerBuffer._m0[_3236 + 3u]));
    uint _3267 = (_3004 + 5376u) >> 2u;
    int4 _3280 = int4(uint4(InitializerBuffer._m0[_3267], InitializerBuffer._m0[_3267 + 1u], InitializerBuffer._m0[_3267 + 2u], InitializerBuffer._m0[_3267 + 3u]));
    uint _3298 = (_3038 + 5376u) >> 2u;
    int4 _3311 = int4(uint4(InitializerBuffer._m0[_3298], InitializerBuffer._m0[_3298 + 1u], InitializerBuffer._m0[_3298 + 2u], InitializerBuffer._m0[_3298 + 3u]));
    uint _3331 = (_2794 + 5888u) >> 2u;
    int4 _3344 = int4(uint4(InitializerBuffer._m0[_3331], InitializerBuffer._m0[_3331 + 1u], InitializerBuffer._m0[_3331 + 2u], InitializerBuffer._m0[_3331 + 3u]));
    uint _3346 = uint(cnbOutputs[_1035][_1034][_1045][0][1].x);
    uint _3352 = uint(cnbOutputs[_1035][_1034][_1045][0][1].y);
    uint _3358 = uint(cnbOutputs[_1035][_1034][_1045][0][1].z);
    uint _3364 = uint(cnbOutputs[_1035][_1034][_1045][0][1].w);
    uint _3370 = (_2836 + 5888u) >> 2u;
    int4 _3383 = int4(uint4(InitializerBuffer._m0[_3370], InitializerBuffer._m0[_3370 + 1u], InitializerBuffer._m0[_3370 + 2u], InitializerBuffer._m0[_3370 + 3u]));
    uint _3401 = (_2870 + 5888u) >> 2u;
    int4 _3414 = int4(uint4(InitializerBuffer._m0[_3401], InitializerBuffer._m0[_3401 + 1u], InitializerBuffer._m0[_3401 + 2u], InitializerBuffer._m0[_3401 + 3u]));
    uint _3432 = (_2904 + 5888u) >> 2u;
    int4 _3445 = int4(uint4(InitializerBuffer._m0[_3432], InitializerBuffer._m0[_3432 + 1u], InitializerBuffer._m0[_3432 + 2u], InitializerBuffer._m0[_3432 + 3u]));
    uint _3463 = (_2936 + 5888u) >> 2u;
    int4 _3476 = int4(uint4(InitializerBuffer._m0[_3463], InitializerBuffer._m0[_3463 + 1u], InitializerBuffer._m0[_3463 + 2u], InitializerBuffer._m0[_3463 + 3u]));
    uint _3494 = (_2970 + 5888u) >> 2u;
    int4 _3507 = int4(uint4(InitializerBuffer._m0[_3494], InitializerBuffer._m0[_3494 + 1u], InitializerBuffer._m0[_3494 + 2u], InitializerBuffer._m0[_3494 + 3u]));
    uint _3525 = (_3004 + 5888u) >> 2u;
    int4 _3538 = int4(uint4(InitializerBuffer._m0[_3525], InitializerBuffer._m0[_3525 + 1u], InitializerBuffer._m0[_3525 + 2u], InitializerBuffer._m0[_3525 + 3u]));
    uint _3556 = (_3038 + 5888u) >> 2u;
    int4 _3569 = int4(uint4(InitializerBuffer._m0[_3556], InitializerBuffer._m0[_3556 + 1u], InitializerBuffer._m0[_3556 + 2u], InitializerBuffer._m0[_3556 + 3u]));
    uint _3589 = (_2794 + 6400u) >> 2u;
    int4 _3602 = int4(uint4(InitializerBuffer._m0[_3589], InitializerBuffer._m0[_3589 + 1u], InitializerBuffer._m0[_3589 + 2u], InitializerBuffer._m0[_3589 + 3u]));
    uint _3604 = uint(cnbOutputs[_1035][_1034][_1045][1][1].x);
    int _3608 = reduce_add(int4(as_type<char4>(_3604)) * int4(as_type<char4>(uint(_3602.x)))) + (reduce_add(int4(as_type<char4>(_3364)) * int4(as_type<char4>(uint(_3344.w)))) + (reduce_add(int4(as_type<char4>(_3358)) * int4(as_type<char4>(uint(_3344.z)))) + (reduce_add(int4(as_type<char4>(_3352)) * int4(as_type<char4>(uint(_3344.y)))) + (reduce_add(int4(as_type<char4>(_3346)) * int4(as_type<char4>(uint(_3344.x)))) + (reduce_add(int4(as_type<char4>(_3106)) * int4(as_type<char4>(uint(_3086.w)))) + (reduce_add(int4(as_type<char4>(_3100)) * int4(as_type<char4>(uint(_3086.z)))) + (reduce_add(int4(as_type<char4>(_3094)) * int4(as_type<char4>(uint(_3086.y)))) + (reduce_add(int4(as_type<char4>(_3088)) * int4(as_type<char4>(uint(_3086.x)))) + (reduce_add(int4(as_type<char4>(_2829)) * int4(as_type<char4>(uint(_2809.w)))) + (reduce_add(int4(as_type<char4>(_2823)) * int4(as_type<char4>(uint(_2809.z)))) + (reduce_add(int4(as_type<char4>(_2817)) * int4(as_type<char4>(uint(_2809.y)))) + (reduce_add(int4(as_type<char4>(_2811)) * int4(as_type<char4>(uint(_2809.x)))) + _2765.x))))))))))));
    uint _3610 = uint(cnbOutputs[_1035][_1034][_1045][1][1].y);
    uint _3616 = uint(cnbOutputs[_1035][_1034][_1045][1][1].z);
    uint _3622 = uint(cnbOutputs[_1035][_1034][_1045][1][1].w);
    uint _3628 = (_2836 + 6400u) >> 2u;
    int4 _3641 = int4(uint4(InitializerBuffer._m0[_3628], InitializerBuffer._m0[_3628 + 1u], InitializerBuffer._m0[_3628 + 2u], InitializerBuffer._m0[_3628 + 3u]));
    int _3645 = reduce_add(int4(as_type<char4>(_3604)) * int4(as_type<char4>(uint(_3641.x)))) + (reduce_add(int4(as_type<char4>(_3364)) * int4(as_type<char4>(uint(_3383.w)))) + (reduce_add(int4(as_type<char4>(_3358)) * int4(as_type<char4>(uint(_3383.z)))) + (reduce_add(int4(as_type<char4>(_3352)) * int4(as_type<char4>(uint(_3383.y)))) + (reduce_add(int4(as_type<char4>(_3346)) * int4(as_type<char4>(uint(_3383.x)))) + (reduce_add(int4(as_type<char4>(_3106)) * int4(as_type<char4>(uint(_3125.w)))) + (reduce_add(int4(as_type<char4>(_3100)) * int4(as_type<char4>(uint(_3125.z)))) + (reduce_add(int4(as_type<char4>(_3094)) * int4(as_type<char4>(uint(_3125.y)))) + (reduce_add(int4(as_type<char4>(_3088)) * int4(as_type<char4>(uint(_3125.x)))) + (reduce_add(int4(as_type<char4>(_2829)) * int4(as_type<char4>(uint(_2851.w)))) + (reduce_add(int4(as_type<char4>(_2823)) * int4(as_type<char4>(uint(_2851.z)))) + (reduce_add(int4(as_type<char4>(_2817)) * int4(as_type<char4>(uint(_2851.y)))) + (reduce_add(int4(as_type<char4>(_2811)) * int4(as_type<char4>(uint(_2851.x)))) + _2765.y))))))))))));
    uint _3659 = (_2870 + 6400u) >> 2u;
    int4 _3672 = int4(uint4(InitializerBuffer._m0[_3659], InitializerBuffer._m0[_3659 + 1u], InitializerBuffer._m0[_3659 + 2u], InitializerBuffer._m0[_3659 + 3u]));
    int _3676 = reduce_add(int4(as_type<char4>(_3604)) * int4(as_type<char4>(uint(_3672.x)))) + (reduce_add(int4(as_type<char4>(_3364)) * int4(as_type<char4>(uint(_3414.w)))) + (reduce_add(int4(as_type<char4>(_3358)) * int4(as_type<char4>(uint(_3414.z)))) + (reduce_add(int4(as_type<char4>(_3352)) * int4(as_type<char4>(uint(_3414.y)))) + (reduce_add(int4(as_type<char4>(_3346)) * int4(as_type<char4>(uint(_3414.x)))) + (reduce_add(int4(as_type<char4>(_3106)) * int4(as_type<char4>(uint(_3156.w)))) + (reduce_add(int4(as_type<char4>(_3100)) * int4(as_type<char4>(uint(_3156.z)))) + (reduce_add(int4(as_type<char4>(_3094)) * int4(as_type<char4>(uint(_3156.y)))) + (reduce_add(int4(as_type<char4>(_3088)) * int4(as_type<char4>(uint(_3156.x)))) + (reduce_add(int4(as_type<char4>(_2829)) * int4(as_type<char4>(uint(_2885.w)))) + (reduce_add(int4(as_type<char4>(_2823)) * int4(as_type<char4>(uint(_2885.z)))) + (reduce_add(int4(as_type<char4>(_2817)) * int4(as_type<char4>(uint(_2885.y)))) + (reduce_add(int4(as_type<char4>(_2811)) * int4(as_type<char4>(uint(_2885.x)))) + _2765.z))))))))))));
    uint _3690 = (_2904 + 6400u) >> 2u;
    int4 _3703 = int4(uint4(InitializerBuffer._m0[_3690], InitializerBuffer._m0[_3690 + 1u], InitializerBuffer._m0[_3690 + 2u], InitializerBuffer._m0[_3690 + 3u]));
    int _3707 = reduce_add(int4(as_type<char4>(_3604)) * int4(as_type<char4>(uint(_3703.x)))) + (reduce_add(int4(as_type<char4>(_3364)) * int4(as_type<char4>(uint(_3445.w)))) + (reduce_add(int4(as_type<char4>(_3358)) * int4(as_type<char4>(uint(_3445.z)))) + (reduce_add(int4(as_type<char4>(_3352)) * int4(as_type<char4>(uint(_3445.y)))) + (reduce_add(int4(as_type<char4>(_3346)) * int4(as_type<char4>(uint(_3445.x)))) + (reduce_add(int4(as_type<char4>(_3106)) * int4(as_type<char4>(uint(_3187.w)))) + (reduce_add(int4(as_type<char4>(_3100)) * int4(as_type<char4>(uint(_3187.z)))) + (reduce_add(int4(as_type<char4>(_3094)) * int4(as_type<char4>(uint(_3187.y)))) + (reduce_add(int4(as_type<char4>(_3088)) * int4(as_type<char4>(uint(_3187.x)))) + (reduce_add(int4(as_type<char4>(_2829)) * int4(as_type<char4>(uint(_2919.w)))) + (reduce_add(int4(as_type<char4>(_2823)) * int4(as_type<char4>(uint(_2919.z)))) + (reduce_add(int4(as_type<char4>(_2817)) * int4(as_type<char4>(uint(_2919.y)))) + (reduce_add(int4(as_type<char4>(_2811)) * int4(as_type<char4>(uint(_2919.x)))) + _2765.w))))))))))));
    uint _3721 = (_2936 + 6400u) >> 2u;
    int4 _3734 = int4(uint4(InitializerBuffer._m0[_3721], InitializerBuffer._m0[_3721 + 1u], InitializerBuffer._m0[_3721 + 2u], InitializerBuffer._m0[_3721 + 3u]));
    int _3738 = reduce_add(int4(as_type<char4>(_3604)) * int4(as_type<char4>(uint(_3734.x)))) + (reduce_add(int4(as_type<char4>(_3364)) * int4(as_type<char4>(uint(_3476.w)))) + (reduce_add(int4(as_type<char4>(_3358)) * int4(as_type<char4>(uint(_3476.z)))) + (reduce_add(int4(as_type<char4>(_3352)) * int4(as_type<char4>(uint(_3476.y)))) + (reduce_add(int4(as_type<char4>(_3346)) * int4(as_type<char4>(uint(_3476.x)))) + (reduce_add(int4(as_type<char4>(_3106)) * int4(as_type<char4>(uint(_3218.w)))) + (reduce_add(int4(as_type<char4>(_3100)) * int4(as_type<char4>(uint(_3218.z)))) + (reduce_add(int4(as_type<char4>(_3094)) * int4(as_type<char4>(uint(_3218.y)))) + (reduce_add(int4(as_type<char4>(_3088)) * int4(as_type<char4>(uint(_3218.x)))) + (reduce_add(int4(as_type<char4>(_2829)) * int4(as_type<char4>(uint(_2951.w)))) + (reduce_add(int4(as_type<char4>(_2823)) * int4(as_type<char4>(uint(_2951.z)))) + (reduce_add(int4(as_type<char4>(_2817)) * int4(as_type<char4>(uint(_2951.y)))) + (reduce_add(int4(as_type<char4>(_2811)) * int4(as_type<char4>(uint(_2951.x)))) + _2787.x))))))))))));
    uint _3752 = (_2970 + 6400u) >> 2u;
    int4 _3765 = int4(uint4(InitializerBuffer._m0[_3752], InitializerBuffer._m0[_3752 + 1u], InitializerBuffer._m0[_3752 + 2u], InitializerBuffer._m0[_3752 + 3u]));
    int _3769 = reduce_add(int4(as_type<char4>(_3604)) * int4(as_type<char4>(uint(_3765.x)))) + (reduce_add(int4(as_type<char4>(_3364)) * int4(as_type<char4>(uint(_3507.w)))) + (reduce_add(int4(as_type<char4>(_3358)) * int4(as_type<char4>(uint(_3507.z)))) + (reduce_add(int4(as_type<char4>(_3352)) * int4(as_type<char4>(uint(_3507.y)))) + (reduce_add(int4(as_type<char4>(_3346)) * int4(as_type<char4>(uint(_3507.x)))) + (reduce_add(int4(as_type<char4>(_3106)) * int4(as_type<char4>(uint(_3249.w)))) + (reduce_add(int4(as_type<char4>(_3100)) * int4(as_type<char4>(uint(_3249.z)))) + (reduce_add(int4(as_type<char4>(_3094)) * int4(as_type<char4>(uint(_3249.y)))) + (reduce_add(int4(as_type<char4>(_3088)) * int4(as_type<char4>(uint(_3249.x)))) + (reduce_add(int4(as_type<char4>(_2829)) * int4(as_type<char4>(uint(_2985.w)))) + (reduce_add(int4(as_type<char4>(_2823)) * int4(as_type<char4>(uint(_2985.z)))) + (reduce_add(int4(as_type<char4>(_2817)) * int4(as_type<char4>(uint(_2985.y)))) + (reduce_add(int4(as_type<char4>(_2811)) * int4(as_type<char4>(uint(_2985.x)))) + _2787.y))))))))))));
    uint _3783 = (_3004 + 6400u) >> 2u;
    int4 _3796 = int4(uint4(InitializerBuffer._m0[_3783], InitializerBuffer._m0[_3783 + 1u], InitializerBuffer._m0[_3783 + 2u], InitializerBuffer._m0[_3783 + 3u]));
    int _3800 = reduce_add(int4(as_type<char4>(_3604)) * int4(as_type<char4>(uint(_3796.x)))) + (reduce_add(int4(as_type<char4>(_3364)) * int4(as_type<char4>(uint(_3538.w)))) + (reduce_add(int4(as_type<char4>(_3358)) * int4(as_type<char4>(uint(_3538.z)))) + (reduce_add(int4(as_type<char4>(_3352)) * int4(as_type<char4>(uint(_3538.y)))) + (reduce_add(int4(as_type<char4>(_3346)) * int4(as_type<char4>(uint(_3538.x)))) + (reduce_add(int4(as_type<char4>(_3106)) * int4(as_type<char4>(uint(_3280.w)))) + (reduce_add(int4(as_type<char4>(_3100)) * int4(as_type<char4>(uint(_3280.z)))) + (reduce_add(int4(as_type<char4>(_3094)) * int4(as_type<char4>(uint(_3280.y)))) + (reduce_add(int4(as_type<char4>(_3088)) * int4(as_type<char4>(uint(_3280.x)))) + (reduce_add(int4(as_type<char4>(_2829)) * int4(as_type<char4>(uint(_3019.w)))) + (reduce_add(int4(as_type<char4>(_2823)) * int4(as_type<char4>(uint(_3019.z)))) + (reduce_add(int4(as_type<char4>(_2817)) * int4(as_type<char4>(uint(_3019.y)))) + (reduce_add(int4(as_type<char4>(_2811)) * int4(as_type<char4>(uint(_3019.x)))) + _2787.z))))))))))));
    uint _3814 = (_3038 + 6400u) >> 2u;
    int4 _3827 = int4(uint4(InitializerBuffer._m0[_3814], InitializerBuffer._m0[_3814 + 1u], InitializerBuffer._m0[_3814 + 2u], InitializerBuffer._m0[_3814 + 3u]));
    int _3831 = reduce_add(int4(as_type<char4>(_3604)) * int4(as_type<char4>(uint(_3827.x)))) + (reduce_add(int4(as_type<char4>(_3364)) * int4(as_type<char4>(uint(_3569.w)))) + (reduce_add(int4(as_type<char4>(_3358)) * int4(as_type<char4>(uint(_3569.z)))) + (reduce_add(int4(as_type<char4>(_3352)) * int4(as_type<char4>(uint(_3569.y)))) + (reduce_add(int4(as_type<char4>(_3346)) * int4(as_type<char4>(uint(_3569.x)))) + (reduce_add(int4(as_type<char4>(_3106)) * int4(as_type<char4>(uint(_3311.w)))) + (reduce_add(int4(as_type<char4>(_3100)) * int4(as_type<char4>(uint(_3311.z)))) + (reduce_add(int4(as_type<char4>(_3094)) * int4(as_type<char4>(uint(_3311.y)))) + (reduce_add(int4(as_type<char4>(_3088)) * int4(as_type<char4>(uint(_3311.x)))) + (reduce_add(int4(as_type<char4>(_2829)) * int4(as_type<char4>(uint(_3053.w)))) + (reduce_add(int4(as_type<char4>(_2823)) * int4(as_type<char4>(uint(_3053.z)))) + (reduce_add(int4(as_type<char4>(_2817)) * int4(as_type<char4>(uint(_3053.y)))) + (reduce_add(int4(as_type<char4>(_2811)) * int4(as_type<char4>(uint(_3053.x)))) + _2787.w))))))))))));
    int2 _3844 = _1052 / int2(2);
    uint4 _3849 = uint4(_1055) + uint4(1u, 1u, 0u, 0u);
    uint _3864 = any(uint2(_1052) >= uint2(3840u, 2160u)) ? 134217728u : (((((16u * _3849.x) + (61472u * _3849.y)) + _3849.z) + (132902464u * _3849.w)) + 132902464u);
    if (all(uint2(_3844) < uint2(1920u, 1080u)))
    {
        bool _3868 = _2748 < 16;
        float _3871 = 0.015625;
        float _3872 = 0.0078125;
        float _3873 = _3868 ? 0.015625 : 0.0078125;
        int4 _3877 = int4(rint(float4(int4(reduce_add(int4(as_type<char4>(_3622)) * int4(as_type<char4>(uint(_3602.w)))) + (reduce_add(int4(as_type<char4>(_3616)) * int4(as_type<char4>(uint(_3602.z)))) + (reduce_add(int4(as_type<char4>(_3610)) * int4(as_type<char4>(uint(_3602.y)))) + _3608)), reduce_add(int4(as_type<char4>(_3622)) * int4(as_type<char4>(uint(_3641.w)))) + (reduce_add(int4(as_type<char4>(_3616)) * int4(as_type<char4>(uint(_3641.z)))) + (reduce_add(int4(as_type<char4>(_3610)) * int4(as_type<char4>(uint(_3641.y)))) + _3645)), reduce_add(int4(as_type<char4>(_3622)) * int4(as_type<char4>(uint(_3672.w)))) + (reduce_add(int4(as_type<char4>(_3616)) * int4(as_type<char4>(uint(_3672.z)))) + (reduce_add(int4(as_type<char4>(_3610)) * int4(as_type<char4>(uint(_3672.y)))) + _3676)), reduce_add(int4(as_type<char4>(_3622)) * int4(as_type<char4>(uint(_3703.w)))) + (reduce_add(int4(as_type<char4>(_3616)) * int4(as_type<char4>(uint(_3703.z)))) + (reduce_add(int4(as_type<char4>(_3610)) * int4(as_type<char4>(uint(_3703.y)))) + _3707)))) * _3873));
        int4 _3904 = int4(rint(float4(int4(reduce_add(int4(as_type<char4>(_3622)) * int4(as_type<char4>(uint(_3734.w)))) + (reduce_add(int4(as_type<char4>(_3616)) * int4(as_type<char4>(uint(_3734.z)))) + (reduce_add(int4(as_type<char4>(_3610)) * int4(as_type<char4>(uint(_3734.y)))) + _3738)), reduce_add(int4(as_type<char4>(_3622)) * int4(as_type<char4>(uint(_3765.w)))) + (reduce_add(int4(as_type<char4>(_3616)) * int4(as_type<char4>(uint(_3765.z)))) + (reduce_add(int4(as_type<char4>(_3610)) * int4(as_type<char4>(uint(_3765.y)))) + _3769)), reduce_add(int4(as_type<char4>(_3622)) * int4(as_type<char4>(uint(_3796.w)))) + (reduce_add(int4(as_type<char4>(_3616)) * int4(as_type<char4>(uint(_3796.z)))) + (reduce_add(int4(as_type<char4>(_3610)) * int4(as_type<char4>(uint(_3796.y)))) + _3800)), reduce_add(int4(as_type<char4>(_3622)) * int4(as_type<char4>(uint(_3827.w)))) + (reduce_add(int4(as_type<char4>(_3616)) * int4(as_type<char4>(uint(_3827.z)))) + (reduce_add(int4(as_type<char4>(_3610)) * int4(as_type<char4>(uint(_3827.y)))) + _3831)))) * _3873));
        uint4 _3930 = uint4(int4(_3844, _2748, 0));
        uint4 _3932 = (_3930 / uint4(1u, 1u, 16u, 1u)) + uint4(1u, 1u, 0u, 0u);
        uint _3948 = _3864 >> 2u;
        uint4 _3949 = uint4(_2744);
        ScratchBuffer._m0[_3948] = _3949.x;
        ScratchBuffer._m0[_3948 + 1u] = _3949.y;
        ScratchBuffer._m0[_3948 + 2u] = _3949.z;
        ScratchBuffer._m0[_3948 + 3u] = _3949.w;
        uint _3961 = ((((((16u * _3932.x) + (30752u * _3932.y)) + (33273664u * _3932.z)) + (66547328u * _3932.w)) + (_3930.z % 16u)) + 265804928u) >> 2u;
        ScratchBuffer._m0[_3961] = (((uint(clamp(_3877.x, -128, 127)) & 255u) | ((uint(clamp(_3877.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_3877.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_3877.w, -128, 127)) & 255u) << 24u);
        ScratchBuffer._m0[_3961 + 1u] = (((uint(clamp(_3904.x, -128, 127)) & 255u) | ((uint(clamp(_3904.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_3904.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_3904.w, -128, 127)) & 255u) << 24u);
    }
    else
    {
        uint _3965 = _3864 >> 2u;
        uint4 _3966 = uint4(_2744);
        ScratchBuffer._m0[_3965] = _3966.x;
        ScratchBuffer._m0[_3965 + 1u] = _3966.y;
        ScratchBuffer._m0[_3965 + 2u] = _3966.z;
        ScratchBuffer._m0[_3965 + 3u] = _3966.w;
    }
}

