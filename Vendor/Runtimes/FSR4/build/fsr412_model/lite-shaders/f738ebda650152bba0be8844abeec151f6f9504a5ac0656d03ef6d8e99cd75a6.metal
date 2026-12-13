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

constant spvUnsafeArray<uint, 576> _1097 = spvUnsafeArray<uint, 576>({ 168558335u, 420744453u, 4128176897u, 50528016u, 4212263412u, 4043764986u, 4227399165u, 4278385927u, 4193847802u, 3489205507u, 4043111157u, 4009496071u, 4227465207u, 49740278u, 4228511226u, 4210822148u, 4194965501u, 4009621502u, 16450307u, 4060612617u, 4077066512u, 420931845u, 4245418748u, 4278842089u, 268893189u, 469697794u, 117645332u, 32566028u, 4211409413u, 4160295425u, 4195023619u, 4177854735u, 4278985479u, 554886171u, 3993765348u, 4244298712u, 33757955u, 134481666u, 4227270409u, 50395133u, 4143117072u, 3371700996u, 4144036596u, 117965576u, 4227727609u, 4161215492u, 4210881024u, 3941989133u, 4261474311u, 520161270u, 395541u, 234557197u, 66319622u, 320801292u, 101317630u, 33033987u, 3974298383u, 3203732221u, 4210030582u, 419110384u, 185338366u, 201980432u, 4127852798u, 4127325958u, 4177329907u, 4211345913u, 284559868u, 4210947058u, 3960279540u, 3875720191u, 3908753406u, 4093419030u, 4143577849u, 537191412u, 419039231u, 4159887591u, 34151179u, 454223622u, 4061855999u, 16838655u, 218566156u, 16647424u, 117970440u, 151136261u, 14996754u, 3973189628u, 4293263861u, 268186890u, 69017338u, 251397109u, 352187160u, 4177462807u, 4278917378u, 386136828u, 167906055u, 4161076215u, 4074757095u, 3386119916u, 13957869u, 334969359u, 51651841u, 1006563065u, 4111466771u, 3843095821u, 4176336123u, 4009490940u, 4243324653u, 269022721u, 185073672u, 184821257u, 4178115058u, 4194176775u, 4246270472u, 535883272u, 3759459828u, 3843218987u, 286588394u, 1157039872u, 417799666u, 3892453916u, 3926055941u, 4278254069u, 4243523062u, 4261999865u, 184349154u, 3940548081u, 551226362u, 3958969868u, 118096649u, 369758214u, 68092165u, 268960002u, 4179170032u, 4045403113u, 4211080720u, 4210882810u, 34156530u, 453436914u, 118298903u, 4059826437u, 4076927990u, 217510393u, 4144234484u, 4244764420u, 4228194818u, 3790663420u, 16390413u, 67569661u, 202252284u, 335539725u, 118100733u, 168626677u, 167504915u, 4026208014u, 49219069u, 4176540414u, 4194303231u, 250544123u, 133891082u, 4177788162u, 3825209377u, 3724872989u, 3724081368u, 50190569u, 4294241029u, 100532222u, 4144035580u, 134083317u, 84216325u, 3942120959u, 50468362u, 84999434u, 4277466366u, 201722872u, 50394884u, 33230588u, 17751785u, 235211256u, 49871099u, 4244634384u, 66319360u, 67696654u, 134087173u, 351146237u, 66980089u, 151320322u, 4262394622u, 16716806u, 335808258u, 302384140u, 34279166u, 4093187589u, 4228845573u, 587859721u, 4245489178u, 4009948696u, 99479543u, 3809474805u, 351479815u, 65745126u, 116723184u, 151518211u, 4060154606u, 32573450u, 4192853007u, 283697660u, 84999934u, 133821920u, 50463470u, 4125749247u, 4261742834u, 134805243u, 68035827u, 285739773u, 4143580671u, 4278781727u, 4196473078u, 3371438095u, 4160870126u, 4094224674u, 4210556945u, 4159964660u, 418190347u, 100537058u, 4111602445u, 823127543u, 133626395u, 3740666633u, 167249135u, 4043044607u, 14681834u, 1573854u, 167637756u, 235074805u, 81928182u, 252377082u, 66188519u, 99621121u, 217710070u, 4092659462u, 4261873645u, 3841470706u, 16061182u, 150287888u, 100317964u, 789109744u, 819726548u, 119411133u, 4110008626u, 302964462u, 4142987252u, 454095815u, 845839u, 4277137911u, 134344452u, 3892770568u, 3842372653u, 3235896085u, 4260073409u, 3560153824u, 3299271140u, 2361421057u, 654334729u, 3079718408u, 892334859u, 4007725586u, 4010335199u, 657942036u, 3772832270u, 2150309124u, 4076796699u, 3888367358u, 4212985118u, 4113752830u, 3708989417u, 119968779u, 4087709910u, 3002935222u, 382486293u, 920794323u, 347299098u, 2877946904u, 2127292862u, 3766573785u, 469557455u, 794567149u, 81134320u, 437856012u, 3994355403u, 165064897u, 211677991u, 3794137437u, 2370291694u, 3627074557u, 3122257402u, 3813183972u, 3640397006u, 3287485668u, 3937805085u, 3504738309u, 2952333780u, 3792372693u, 1288839486u, 2931348008u, 3574257439u, 506184154u, 3691624493u, 4159671646u, 3883057839u, 571897809u, 4120498602u, 3396157723u, 549730102u, 1806891588u, 1338572577u, 801242597u, 4027812224u, 4246669815u, 3891535774u, 488776086u, 252708097u, 453057028u, 336266501u, 595460u, 550574590u, 2919105044u, 620896781u, 79571197u, 437381380u, 3943833339u, 33677515u, 3960936712u, 15592701u, 116977657u, 4228384503u, 49743360u, 4261417222u, 4044487415u, 4044029432u, 184940022u, 4227999763u, 404625663u, 4230874112u, 3842113797u, 4211471087u, 4090027525u, 533136911u, 217909509u, 4060148487u, 4075821047u, 4277733116u, 4212459269u, 4075426826u, 1707726858u, 67054108u, 552543467u, 4109042389u, 4242074368u, 4040750841u, 4026064891u, 185466364u, 596728u, 33817313u, 3927504657u, 4060016900u, 3993316084u, 4293846772u, 3975806980u, 48893441u, 3372948477u, 637338617u, 4173597184u, 3942776320u, 151716097u, 4259901945u, 4026200844u, 53342463u, 420811759u, 4227785447u, 3743021072u, 538052094u, 468647681u, 587405065u, 3875943689u, 84473352u, 638519805u, 201457667u, 134873857u, 4093838595u, 4144226558u, 4210360337u, 4077122311u, 4109956615u, 4193708289u, 4043503600u, 34075894u, 4193978093u, 367980543u, 51382534u, 4143450118u, 17306605u, 3925932793u, 100668159u, 4076733712u, 4194502645u, 151714566u, 4143972071u, 4177852416u, 33879827u, 4010674179u, 4143578367u, 133424133u, 4076802312u, 16186371u, 4278454287u, 4261475582u, 4144832508u, 687661831u, 4278457862u, 4227199737u, 16321285u, 4144236038u, 4160355578u, 4143704064u, 16778502u, 4210819332u, 151195139u, 4144431378u, 66713603u, 285481979u, 101118461u, 4126804226u, 4228058128u, 3942522120u, 4144103942u, 16448264u, 4076867582u, 538049555u, 67108869u, 4143708163u, 4127004159u, 4110415114u, 4077911293u, 16848381u, 117638141u, 4278386174u, 4262268690u, 66328838u, 4094953981u, 301864957u, 284489458u, 4212456176u, 4197053173u, 304535542u, 3724338403u, 137880813u, 3690917619u, 1039387642u, 3908364056u, 4227850784u, 251262979u, 4094099459u, 4212719860u, 50269697u, 184163586u, 3859219455u, 134814491u, 4192409368u, 49227027u, 4244180990u, 336474658u, 3924494851u, 3857710339u, 114359806u, 483856427u, 47970841u, 3993896207u, 118424572u, 3708418808u, 52678654u, 101053178u, 3942718704u, 4276212386u, 185922015u, 4109698803u, 1038410234u, 4210426395u, 3960268816u, 101579253u, 117574907u, 49872363u, 4263375122u, 1182736u, 185473288u, 386137095u, 3791854076u, 4228639003u, 419361795u, 4062575617u, 286061815u, 4094756868u, 554700286u, 216403966u, 4228255244u, 4194762752u, 167184636u, 234945791u, 4261287437u, 284687627u, 3036551939u, 268957925u, 4143577860u, 117110796u, 201394695u, 302119695u, 4294184706u, 3910539252u, 3942771707u, 4142530572u, 3892570894u, 3959621112u, 66973951u, 4126602734u, 4093251321u, 4210556660u, 335476222u, 4111202807u, 4110027522u, 4261549048u, 3840994807u, 66919421u, 17235974u, 201134834u, 251786999u, 134613508u, 50141441u, 980254u, 118162437u, 4193847814u, 167898619u, 3909290510u, 150405373u, 4177001222u, 4262129401u, 3875605007u, 98688776u, 4209444122u, 4192465912u, 16515079u, 66325498u, 15726328u, 4227722230u, 66711556u, 3975740667u, 251398391u, 4228255242u, 4227730686u, 67640581u, 33093624u, 4059368439u, 151383563u, 4246214663u, 4146131958u, 68221705u, 4144037645u, 538642437u, 4227594752u, 117375991u, 66973684u, 101380614u, 117433073u, 4143786490u, 194567u, 4210683656u, 167578393u, 4059042568u });
constant spvUnsafeArray<uint, 128> _1098 = spvUnsafeArray<uint, 128>({ 4026989042u, 452722946u, 68296957u, 151190779u, 4110677997u, 538571517u, 3993105147u, 4176676096u, 234880512u, 536089092u, 4077647332u, 4127332345u, 516763657u, 266204428u, 1221789696u, 4157733649u, 4210623488u, 4026992902u, 233827562u, 67433962u, 33488397u, 4245289973u, 168753661u, 4194897407u, 4210948339u, 251263743u, 83884304u, 4245029374u, 83755263u, 4127788049u, 118422527u, 4027056901u, 3976526064u, 486343427u, 34742778u, 184548089u, 4277537011u, 504952580u, 4144626947u, 49484016u, 301533187u, 569513736u, 4178443750u, 4211219439u, 183055367u, 417845772u, 568846586u, 3958947349u, 16912913u, 3976599041u, 68350702u, 201459455u, 4294768908u, 34142454u, 202046719u, 4178119158u, 83690743u, 234619644u, 17561359u, 395790u, 33488896u, 4194831884u, 50791420u, 4077127427u, 4026858225u, 519766276u, 18162426u, 218234614u, 3976066804u, 471791612u, 4143969795u, 4092393982u, 16055817u, 452467971u, 4178180590u, 4059497207u, 820248331u, 871687953u, 620100084u, 386136072u, 4227594494u, 3909752573u, 4076010456u, 17170181u, 4294901267u, 4228578296u, 202504191u, 4178054649u, 4227791342u, 117440768u, 150796811u, 4177984510u, 4278122496u, 4227991051u, 4194699003u, 4194501889u, 4026857970u, 452657666u, 85206013u, 167836665u, 4142859253u, 320469251u, 4127718408u, 4209770992u, 65929481u, 351672837u, 4178311922u, 4109960175u, 520101912u, 1393089289u, 351593721u, 287167513u, 4227137274u, 4059957247u, 4192529380u, 201651453u, 4244437264u, 17365497u, 235797758u, 4161276912u, 83756787u, 117574397u, 84539657u, 4245030157u, 4177196030u, 4261346574u, 66780159u, 4144430583u });
constant spvUnsafeArray<int2, 4> _1104 = spvUnsafeArray<int2, 4>({ int2(0), int2(1, 0), int2(0, 1), int2(1) });

kernel void fsr4_model_v07_fp8_no_scale_postpass(const device type_RWByteAddressBuffer& ScratchBuffer [[buffer(0)]], constant type_MLSR_Optimized_Constants& MLSR_Optimized_Constants [[buffer(1)]], texture2d<float> r_input_color [[texture(0)]], texture2d<half> r_reprojected_color [[texture(1)]], texture2d<float, access::write> rw_history_color [[texture(2)]], texture2d<float, access::write> rw_mlsr_output_color [[texture(3)]], texture2d<half, access::write> rw_recurrent_0 [[texture(4)]], uint3 gl_WorkGroupID [[threadgroup_position_in_grid]], uint3 gl_LocalInvocationID [[thread_position_in_threadgroup]])
{
    do
    {
        uint2 _1219 = uint2(int2(int(MLSR_Optimized_Constants.width), int(MLSR_Optimized_Constants.height)) / int2(2));
        uint _1222 = gl_LocalInvocationID.x >> 2u;
        uint2 _1235 = uint2(((_1222 % 8u) << 1u) | (gl_LocalInvocationID.x & 1u), ((_1222 / 8u) << 1u) | ((gl_LocalInvocationID.x & 3u) >> 1u)) + (gl_WorkGroupID.xy * uint2(16u));
        if (any(_1235 >= _1219))
        {
            break;
        }
        int4 _1244 = int4(int(_1235.x), int(_1235.y), 0, 0);
        int4 _1245 = _1244 - int4(1, 1, 0, 0);
        spvUnsafeArray<int, 16> _1200;
        _1200[0u] = 12;
        _1200[1u] = -562;
        _1200[2u] = -410;
        _1200[3u] = 231;
        _1200[4u] = -757;
        _1200[5u] = 66;
        _1200[6u] = 685;
        _1200[7u] = -89;
        _1200[8u] = 305;
        _1200[9u] = 1062;
        _1200[10u] = 514;
        _1200[11u] = -1024;
        _1200[12u] = -225;
        _1200[13u] = -234;
        _1200[14u] = -377;
        _1200[15u] = -271;
        int2 _1262 = _1245.xy;
        bool _1271;
        if (all(_1262 >= int2(0)))
        {
            _1271 = all((uint2(_1262) + uint2(2u)) < _1219);
        }
        else
        {
            _1271 = false;
        }
        if (_1271)
        {
            uint _1276;
            _1276 = 0u;
            spvUnsafeArray<spvUnsafeArray<uint, 4>, 9> _1201;
            for (; _1276 < 3u; _1276++)
            {
                uint _1283;
                _1283 = 0u;
                for (; _1283 < 3u; _1283++)
                {
                    uint _1290 = (_1276 * 3u) + _1283;
                    for (uint _1292 = 0u, _1295 = 0u; _1295 != 16u; )
                    {
                        uint4 _1305 = uint4(_1245 + int4(int(_1283), int(_1276), int(_1295), 0)) + uint4(1u, 1u, 0u, 0u);
                        uint _1317 = (((((16u * _1305.x) + (61472u * _1305.y)) + _1305.z) + (132902464u * _1305.w)) + 265804928u) >> 2u;
                        _1201[_1290][_1292] = ScratchBuffer._m0[_1317];
                        _1201[_1290][_1292 + 1u] = ScratchBuffer._m0[_1317 + 1u];
                        _1201[_1290][_1292 + 2u] = ScratchBuffer._m0[_1317 + 2u];
                        _1201[_1290][_1292 + 3u] = ScratchBuffer._m0[_1317 + 3u];
                        _1292 += 4u;
                        _1295 += 16u;
                        continue;
                    }
                }
            }
            uint _1337;
            _1337 = 0u;
            for (; _1337 < 3u; _1337++)
            {
                uint _1344;
                _1344 = 0u;
                for (; _1344 < 3u; _1344++)
                {
                    uint _1351 = (_1337 * 3u) + _1344;
                    uint _1353;
                    _1353 = 0u;
                    for (; _1353 != 16u; _1353++)
                    {
                        for (uint _1360 = 0u, _1363 = 0u; _1363 != 16u; )
                        {
                            uint _1373 = ((((256u * _1344) + (768u * _1337)) + _1363) + (16u * _1353)) >> 2u;
                            _1200[_1353] = reduce_add(int4(as_type<char4>(_1201[_1351][_1360])) * int4(as_type<char4>(_1097[_1373]))) + _1200[_1353];
                            _1200[_1353] = reduce_add(int4(as_type<char4>(_1201[_1351][_1360 + 1u])) * int4(as_type<char4>(_1097[_1373 + 1u]))) + _1200[_1353];
                            _1200[_1353] = reduce_add(int4(as_type<char4>(_1201[_1351][_1360 + 2u])) * int4(as_type<char4>(_1097[_1373 + 2u]))) + _1200[_1353];
                            _1200[_1353] = reduce_add(int4(as_type<char4>(_1201[_1351][_1360 + 3u])) * int4(as_type<char4>(_1097[_1373 + 3u]))) + _1200[_1353];
                            _1360 += 4u;
                            _1363 += 16u;
                            continue;
                        }
                    }
                }
            }
        }
        else
        {
            uint _1410;
            _1410 = 0u;
            spvUnsafeArray<uint, 4> _1202;
            for (; _1410 < 3u; _1410++)
            {
                uint _1417;
                _1417 = 0u;
                for (; _1417 < 3u; _1417++)
                {
                    int _1423 = int(_1417);
                    int _1424 = int(_1410);
                    int4 _1426 = _1245 + int4(_1423, _1424, 0, 0);
                    bool2 _1430 = bool2((_1426 >= int4(0)).xy);
                    bool2 _1435 = uint2(int2(_1426.xy)) < _1219;
                    if (!all(bool2(_1430.x && _1435.x, _1430.y && _1435.y)))
                    {
                        continue;
                    }
                    for (uint _1442 = 0u, _1445 = 0u; _1445 != 16u; )
                    {
                        uint4 _1453 = uint4(_1245 + int4(_1423, _1424, int(_1445), 0)) + uint4(1u, 1u, 0u, 0u);
                        uint _1465 = (((((16u * _1453.x) + (61472u * _1453.y)) + _1453.z) + (132902464u * _1453.w)) + 265804928u) >> 2u;
                        _1202[_1442] = ScratchBuffer._m0[_1465];
                        _1202[_1442 + 1u] = ScratchBuffer._m0[_1465 + 1u];
                        _1202[_1442 + 2u] = ScratchBuffer._m0[_1465 + 2u];
                        _1202[_1442 + 3u] = ScratchBuffer._m0[_1465 + 3u];
                        _1442 += 4u;
                        _1445 += 16u;
                        continue;
                    }
                    uint _1485;
                    _1485 = 0u;
                    for (; _1485 != 16u; _1485++)
                    {
                        for (uint _1492 = 0u, _1495 = 0u; _1495 != 16u; )
                        {
                            uint _1505 = ((((256u * _1417) + (768u * _1410)) + _1495) + (16u * _1485)) >> 2u;
                            _1200[_1485] = reduce_add(int4(as_type<char4>(_1202[_1492])) * int4(as_type<char4>(_1097[_1505]))) + _1200[_1485];
                            _1200[_1485] = reduce_add(int4(as_type<char4>(_1202[_1492 + 1u])) * int4(as_type<char4>(_1097[_1505 + 1u]))) + _1200[_1485];
                            _1200[_1485] = reduce_add(int4(as_type<char4>(_1202[_1492 + 2u])) * int4(as_type<char4>(_1097[_1505 + 2u]))) + _1200[_1485];
                            _1200[_1485] = reduce_add(int4(as_type<char4>(_1202[_1492 + 3u])) * int4(as_type<char4>(_1097[_1505 + 3u]))) + _1200[_1485];
                            _1492 += 4u;
                            _1495 += 16u;
                            continue;
                        }
                    }
                }
            }
        }
        spvUnsafeArray<uint, 4> _1203;
        for (uint _1542 = 0u; _1542 != 16u; )
        {
            int4 _1558 = int4(_1200[_1542], _1200[_1542 + 1u], _1200[_1542 + 2u], _1200[_1542 + 3u]);
            int4 _1563 = ((_1558 + int4(127)) + ((_1558 >> int4(8)) & int4(1))) >> int4(8);
            _1203[_1542 / 4u] = (((uint(clamp(_1563.x, -128, 127)) & 255u) | ((uint(clamp(_1563.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1563.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1563.w, -128, 127)) & 255u) << 24u);
            _1542 += 4u;
            continue;
        }
        int4 _1977 = max(int4(reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(538581545u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(886701304u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(3756852697u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(3438542389u))) + 251))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(1009317871u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(4293543162u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(3876836836u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(4240319931u))) + 1308))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(136377610u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(3372417559u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(704253743u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(285150937u))) + 246))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(1108013606u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(1310145009u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(3893291829u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(2091841814u))) + 78)))), int4(0));
        int4 _1982 = ((_1977 + int4(127)) + ((_1977 >> int4(8)) & int4(1))) >> int4(8);
        uint _2004 = (((uint(clamp(_1982.x, -128, 127)) & 255u) | ((uint(clamp(_1982.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1982.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1982.w, -128, 127)) & 255u) << 24u);
        int4 _2006 = max(int4(reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(3327519418u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(3602768106u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(3812183253u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(2149562307u))) + 70))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(356877948u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(2864261013u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(1674569422u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(4096202630u))) + (-1971)))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(73845415u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(62440667u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(3007970086u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(3454570477u))) + 826))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(2517043482u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(3604537904u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(3538321468u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(2774909236u))) + 82)))), int4(0));
        int4 _2011 = ((_2006 + int4(127)) + ((_2006 >> int4(8)) & int4(1))) >> int4(8);
        uint _2033 = (((uint(clamp(_2011.x, -128, 127)) & 255u) | ((uint(clamp(_2011.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2011.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2011.w, -128, 127)) & 255u) << 24u);
        int4 _2035 = max(int4(reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(486474256u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(3924376269u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(3961138659u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(608110419u))) + 358))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(4093556469u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(3170375641u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(4005426966u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(871500501u))) + 100))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(2132015779u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(3570788325u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(890535917u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(3322271051u))) + 117))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(2047931883u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(3738163441u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(3725875957u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(3708091970u))) + 67)))), int4(0));
        int4 _2040 = ((_2035 + int4(127)) + ((_2035 >> int4(8)) & int4(1))) >> int4(8);
        uint _2062 = (((uint(clamp(_2040.x, -128, 127)) & 255u) | ((uint(clamp(_2040.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2040.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2040.w, -128, 127)) & 255u) << 24u);
        int4 _2064 = max(int4(reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(3979214620u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(15408163u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(454758178u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(285274184u))) + (-259)))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(2870790911u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(874964793u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(149154249u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(64300529u))) + (-7)))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(318440958u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(1076181761u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(1055851050u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(984289827u))) + 28))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(3004152594u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(656264728u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(3506292935u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(1122127651u))) + 441)))), int4(0));
        int4 _2069 = ((_2064 + int4(127)) + ((_2064 >> int4(8)) & int4(1))) >> int4(8);
        uint _2091 = (((uint(clamp(_2069.x, -128, 127)) & 255u) | ((uint(clamp(_2069.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2069.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2069.w, -128, 127)) & 255u) << 24u);
        int4 _2093 = max(int4(reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(1812663979u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(3874999049u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(788291821u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(3035216099u))) + 151))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(3190225184u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(3771201828u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(2262599022u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(3174222194u))) + 197))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(3069444894u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(3824418332u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(956812473u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(4250192363u))) + 200))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(3821531579u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(4241593509u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(3957114625u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(1338832037u))) + 1211)))), int4(0));
        int4 _2098 = ((_2093 + int4(127)) + ((_2093 >> int4(8)) & int4(1))) >> int4(8);
        uint _2120 = (((uint(clamp(_2098.x, -128, 127)) & 255u) | ((uint(clamp(_2098.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2098.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2098.w, -128, 127)) & 255u) << 24u);
        int4 _2122 = max(int4(reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(4243384514u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(738264573u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(686095582u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(3542357510u))) + 888))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(1521827110u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(3808320277u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(4034976322u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(2537147406u))) + (-27)))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(151068683u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(659029545u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(4095878113u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(3911914470u))) + 40))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(3974163211u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(3922922262u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(4144572169u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(218691823u))) + 219)))), int4(0));
        int4 _2127 = ((_2122 + int4(127)) + ((_2122 >> int4(8)) & int4(1))) >> int4(8);
        uint _2149 = (((uint(clamp(_2127.x, -128, 127)) & 255u) | ((uint(clamp(_2127.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2127.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2127.w, -128, 127)) & 255u) << 24u);
        int4 _2151 = max(int4(reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(1972255763u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(3636557050u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(159624539u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(3712801629u))) + (-3)))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(2953201095u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(3539870207u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(133958635u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(115672546u))) + 520))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(1285621727u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(146146778u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(200650058u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(1009856092u))) + (-160)))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(3423985649u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(4075818496u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(420085291u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(3940549405u))) + (-23))))), int4(0));
        int4 _2156 = ((_2151 + int4(127)) + ((_2151 >> int4(8)) & int4(1))) >> int4(8);
        uint _2178 = (((uint(clamp(_2156.x, -128, 127)) & 255u) | ((uint(clamp(_2156.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2156.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2156.w, -128, 127)) & 255u) << 24u);
        int4 _2180 = max(int4(reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(505161986u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(571663604u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(486788591u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(217251101u))) + (-251)))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(453120512u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(4092069641u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(200073971u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(1307838507u))) + 66))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(4210816534u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(3527476209u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(588776169u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(4007721775u))) + 742))), reduce_add(int4(as_type<char4>(_1203[3])) * int4(as_type<char4>(4278130938u))) + (reduce_add(int4(as_type<char4>(_1203[2])) * int4(as_type<char4>(351344396u))) + (reduce_add(int4(as_type<char4>(_1203[1])) * int4(as_type<char4>(1438904u))) + (reduce_add(int4(as_type<char4>(_1203[0])) * int4(as_type<char4>(4245353253u))) + 436)))), int4(0));
        int4 _2185 = ((_2180 + int4(127)) + ((_2180 >> int4(8)) & int4(1))) >> int4(8);
        uint _2207 = (((uint(clamp(_2185.x, -128, 127)) & 255u) | ((uint(clamp(_2185.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2185.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2185.w, -128, 127)) & 255u) << 24u);
        uint4 _2465 = uint4(_1244) + uint4(1u, 1u, 0u, 0u);
        uint _2477 = (((((16u * _2465.x) + (61472u * _2465.y)) + _2465.z) + (132902464u * _2465.w)) + 265804928u) >> 2u;
        uint _2480 = _2477 + 1u;
        uint _2483 = _2477 + 2u;
        uint _2486 = _2477 + 3u;
        float4 _2504 = float4(int4(reduce_add(int4(as_type<char4>(_2207)) * int4(as_type<char4>(33759016u))) + (reduce_add(int4(as_type<char4>(_2178)) * int4(as_type<char4>(3856594695u))) + (reduce_add(int4(as_type<char4>(_2149)) * int4(as_type<char4>(3674149410u))) + (reduce_add(int4(as_type<char4>(_2120)) * int4(as_type<char4>(3909254076u))) + (reduce_add(int4(as_type<char4>(_2091)) * int4(as_type<char4>(264827635u))) + (reduce_add(int4(as_type<char4>(_2062)) * int4(as_type<char4>(3346006199u))) + (reduce_add(int4(as_type<char4>(_2033)) * int4(as_type<char4>(2161968151u))) + (reduce_add(int4(as_type<char4>(_2004)) * int4(as_type<char4>(1579357662u))) + (-11)))))))), reduce_add(int4(as_type<char4>(_2207)) * int4(as_type<char4>(419502127u))) + (reduce_add(int4(as_type<char4>(_2178)) * int4(as_type<char4>(3707693534u))) + (reduce_add(int4(as_type<char4>(_2149)) * int4(as_type<char4>(47590376u))) + (reduce_add(int4(as_type<char4>(_2120)) * int4(as_type<char4>(2515331379u))) + (reduce_add(int4(as_type<char4>(_2091)) * int4(as_type<char4>(22214920u))) + (reduce_add(int4(as_type<char4>(_2062)) * int4(as_type<char4>(1786826809u))) + (reduce_add(int4(as_type<char4>(_2033)) * int4(as_type<char4>(282753610u))) + (reduce_add(int4(as_type<char4>(_2004)) * int4(as_type<char4>(3289909211u))) + 36))))))), reduce_add(int4(as_type<char4>(_2207)) * int4(as_type<char4>(3175093755u))) + (reduce_add(int4(as_type<char4>(_2178)) * int4(as_type<char4>(458469595u))) + (reduce_add(int4(as_type<char4>(_2149)) * int4(as_type<char4>(320666086u))) + (reduce_add(int4(as_type<char4>(_2120)) * int4(as_type<char4>(237731096u))) + (reduce_add(int4(as_type<char4>(_2091)) * int4(as_type<char4>(3258469053u))) + (reduce_add(int4(as_type<char4>(_2062)) * int4(as_type<char4>(2469869568u))) + (reduce_add(int4(as_type<char4>(_2033)) * int4(as_type<char4>(3249272143u))) + (reduce_add(int4(as_type<char4>(_2004)) * int4(as_type<char4>(2246591768u))) + 210))))))), reduce_add(int4(as_type<char4>(_2207)) * int4(as_type<char4>(252633830u))) + (reduce_add(int4(as_type<char4>(_2178)) * int4(as_type<char4>(485893440u))) + (reduce_add(int4(as_type<char4>(_2149)) * int4(as_type<char4>(234474277u))) + (reduce_add(int4(as_type<char4>(_2120)) * int4(as_type<char4>(491251218u))) + (reduce_add(int4(as_type<char4>(_2091)) * int4(as_type<char4>(3692245455u))) + (reduce_add(int4(as_type<char4>(_2062)) * int4(as_type<char4>(1120468241u))) + (reduce_add(int4(as_type<char4>(_2033)) * int4(as_type<char4>(3950100865u))) + (reduce_add(int4(as_type<char4>(_2004)) * int4(as_type<char4>(4190837023u))) + 202)))))))));
        int4 _2509 = int4(rint(((float4(int4(int(ScratchBuffer._m0[_2477] << 24u) >> 24, int(ScratchBuffer._m0[_2477] << 16u) >> 24, int(ScratchBuffer._m0[_2477] << 8u) >> 24, int(ScratchBuffer._m0[_2477]) >> 24)) * 0.03125) + (_2504 * 0.0009765625)) * 16.0));
        uint _2531 = (((uint(clamp(_2509.x, -128, 127)) & 255u) | ((uint(clamp(_2509.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2509.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2509.w, -128, 127)) & 255u) << 24u);
        float4 _2547 = float4(int4(reduce_add(int4(as_type<char4>(_2207)) * int4(as_type<char4>(688918234u))) + (reduce_add(int4(as_type<char4>(_2178)) * int4(as_type<char4>(3977966286u))) + (reduce_add(int4(as_type<char4>(_2149)) * int4(as_type<char4>(340277744u))) + (reduce_add(int4(as_type<char4>(_2120)) * int4(as_type<char4>(471100934u))) + (reduce_add(int4(as_type<char4>(_2091)) * int4(as_type<char4>(4044624334u))) + (reduce_add(int4(as_type<char4>(_2062)) * int4(as_type<char4>(300993789u))) + (reduce_add(int4(as_type<char4>(_2033)) * int4(as_type<char4>(2786520040u))) + (reduce_add(int4(as_type<char4>(_2004)) * int4(as_type<char4>(3688830933u))) + (-13)))))))), reduce_add(int4(as_type<char4>(_2207)) * int4(as_type<char4>(468169481u))) + (reduce_add(int4(as_type<char4>(_2178)) * int4(as_type<char4>(701553169u))) + (reduce_add(int4(as_type<char4>(_2149)) * int4(as_type<char4>(689116222u))) + (reduce_add(int4(as_type<char4>(_2120)) * int4(as_type<char4>(289816205u))) + (reduce_add(int4(as_type<char4>(_2091)) * int4(as_type<char4>(347010801u))) + (reduce_add(int4(as_type<char4>(_2062)) * int4(as_type<char4>(3531427030u))) + (reduce_add(int4(as_type<char4>(_2033)) * int4(as_type<char4>(2950814750u))) + (reduce_add(int4(as_type<char4>(_2004)) * int4(as_type<char4>(1275920594u))) + (-2)))))))), reduce_add(int4(as_type<char4>(_2207)) * int4(as_type<char4>(114426414u))) + (reduce_add(int4(as_type<char4>(_2178)) * int4(as_type<char4>(14494244u))) + (reduce_add(int4(as_type<char4>(_2149)) * int4(as_type<char4>(4195938564u))) + (reduce_add(int4(as_type<char4>(_2120)) * int4(as_type<char4>(4229719703u))) + (reduce_add(int4(as_type<char4>(_2091)) * int4(as_type<char4>(451205366u))) + (reduce_add(int4(as_type<char4>(_2062)) * int4(as_type<char4>(1261377784u))) + (reduce_add(int4(as_type<char4>(_2033)) * int4(as_type<char4>(2398087965u))) + (reduce_add(int4(as_type<char4>(_2004)) * int4(as_type<char4>(4146264524u))) + (-65)))))))), reduce_add(int4(as_type<char4>(_2207)) * int4(as_type<char4>(1139480554u))) + (reduce_add(int4(as_type<char4>(_2178)) * int4(as_type<char4>(3960535774u))) + (reduce_add(int4(as_type<char4>(_2149)) * int4(as_type<char4>(202251531u))) + (reduce_add(int4(as_type<char4>(_2120)) * int4(as_type<char4>(3911024606u))) + (reduce_add(int4(as_type<char4>(_2091)) * int4(as_type<char4>(3855885293u))) + (reduce_add(int4(as_type<char4>(_2062)) * int4(as_type<char4>(3995597045u))) + (reduce_add(int4(as_type<char4>(_2033)) * int4(as_type<char4>(2162360854u))) + (reduce_add(int4(as_type<char4>(_2004)) * int4(as_type<char4>(905111019u))) + (-164))))))))));
        int4 _2552 = int4(rint(((float4(int4(int(ScratchBuffer._m0[_2480] << 24u) >> 24, int(ScratchBuffer._m0[_2480] << 16u) >> 24, int(ScratchBuffer._m0[_2480] << 8u) >> 24, int(ScratchBuffer._m0[_2480]) >> 24)) * 0.03125) + (_2547 * 0.0009765625)) * 16.0));
        uint _2574 = (((uint(clamp(_2552.x, -128, 127)) & 255u) | ((uint(clamp(_2552.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2552.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2552.w, -128, 127)) & 255u) << 24u);
        float4 _2590 = float4(int4(reduce_add(int4(as_type<char4>(_2207)) * int4(as_type<char4>(722388991u))) + (reduce_add(int4(as_type<char4>(_2178)) * int4(as_type<char4>(566817828u))) + (reduce_add(int4(as_type<char4>(_2149)) * int4(as_type<char4>(484967449u))) + (reduce_add(int4(as_type<char4>(_2120)) * int4(as_type<char4>(4263912115u))) + (reduce_add(int4(as_type<char4>(_2091)) * int4(as_type<char4>(653323491u))) + (reduce_add(int4(as_type<char4>(_2062)) * int4(as_type<char4>(942156972u))) + (reduce_add(int4(as_type<char4>(_2033)) * int4(as_type<char4>(3271228176u))) + (reduce_add(int4(as_type<char4>(_2004)) * int4(as_type<char4>(451088891u))) + (-198)))))))), reduce_add(int4(as_type<char4>(_2207)) * int4(as_type<char4>(942868772u))) + (reduce_add(int4(as_type<char4>(_2178)) * int4(as_type<char4>(183244547u))) + (reduce_add(int4(as_type<char4>(_2149)) * int4(as_type<char4>(163320521u))) + (reduce_add(int4(as_type<char4>(_2120)) * int4(as_type<char4>(3905610457u))) + (reduce_add(int4(as_type<char4>(_2091)) * int4(as_type<char4>(405133595u))) + (reduce_add(int4(as_type<char4>(_2062)) * int4(as_type<char4>(772599039u))) + (reduce_add(int4(as_type<char4>(_2033)) * int4(as_type<char4>(286662637u))) + (reduce_add(int4(as_type<char4>(_2004)) * int4(as_type<char4>(136635094u))) + 213))))))), reduce_add(int4(as_type<char4>(_2207)) * int4(as_type<char4>(3320977433u))) + (reduce_add(int4(as_type<char4>(_2178)) * int4(as_type<char4>(754724434u))) + (reduce_add(int4(as_type<char4>(_2149)) * int4(as_type<char4>(3558317285u))) + (reduce_add(int4(as_type<char4>(_2120)) * int4(as_type<char4>(4213080174u))) + (reduce_add(int4(as_type<char4>(_2091)) * int4(as_type<char4>(417721860u))) + (reduce_add(int4(as_type<char4>(_2062)) * int4(as_type<char4>(4205049592u))) + (reduce_add(int4(as_type<char4>(_2033)) * int4(as_type<char4>(1765340601u))) + (reduce_add(int4(as_type<char4>(_2004)) * int4(as_type<char4>(201325858u))) + (-155)))))))), reduce_add(int4(as_type<char4>(_2207)) * int4(as_type<char4>(3323861756u))) + (reduce_add(int4(as_type<char4>(_2178)) * int4(as_type<char4>(3443324546u))) + (reduce_add(int4(as_type<char4>(_2149)) * int4(as_type<char4>(69959678u))) + (reduce_add(int4(as_type<char4>(_2120)) * int4(as_type<char4>(1697924319u))) + (reduce_add(int4(as_type<char4>(_2091)) * int4(as_type<char4>(267446202u))) + (reduce_add(int4(as_type<char4>(_2062)) * int4(as_type<char4>(3008033065u))) + (reduce_add(int4(as_type<char4>(_2033)) * int4(as_type<char4>(3740578812u))) + (reduce_add(int4(as_type<char4>(_2004)) * int4(as_type<char4>(3657169137u))) + (-65))))))))));
        int4 _2595 = int4(rint(((float4(int4(int(ScratchBuffer._m0[_2483] << 24u) >> 24, int(ScratchBuffer._m0[_2483] << 16u) >> 24, int(ScratchBuffer._m0[_2483] << 8u) >> 24, int(ScratchBuffer._m0[_2483]) >> 24)) * 0.03125) + (_2590 * 0.0009765625)) * 16.0));
        uint _2617 = (((uint(clamp(_2595.x, -128, 127)) & 255u) | ((uint(clamp(_2595.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2595.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2595.w, -128, 127)) & 255u) << 24u);
        float4 _2633 = float4(int4(reduce_add(int4(as_type<char4>(_2207)) * int4(as_type<char4>(891042054u))) + (reduce_add(int4(as_type<char4>(_2178)) * int4(as_type<char4>(3793952195u))) + (reduce_add(int4(as_type<char4>(_2149)) * int4(as_type<char4>(3790615266u))) + (reduce_add(int4(as_type<char4>(_2120)) * int4(as_type<char4>(534202609u))) + (reduce_add(int4(as_type<char4>(_2091)) * int4(as_type<char4>(266525942u))) + (reduce_add(int4(as_type<char4>(_2062)) * int4(as_type<char4>(2372199145u))) + (reduce_add(int4(as_type<char4>(_2033)) * int4(as_type<char4>(3571708164u))) + (reduce_add(int4(as_type<char4>(_2004)) * int4(as_type<char4>(737414098u))) + (-78)))))))), reduce_add(int4(as_type<char4>(_2207)) * int4(as_type<char4>(434118171u))) + (reduce_add(int4(as_type<char4>(_2178)) * int4(as_type<char4>(4230080411u))) + (reduce_add(int4(as_type<char4>(_2149)) * int4(as_type<char4>(99047883u))) + (reduce_add(int4(as_type<char4>(_2120)) * int4(as_type<char4>(866971581u))) + (reduce_add(int4(as_type<char4>(_2091)) * int4(as_type<char4>(2974961961u))) + (reduce_add(int4(as_type<char4>(_2062)) * int4(as_type<char4>(706551044u))) + (reduce_add(int4(as_type<char4>(_2033)) * int4(as_type<char4>(1105786640u))) + (reduce_add(int4(as_type<char4>(_2004)) * int4(as_type<char4>(3155953644u))) + (-116)))))))), reduce_add(int4(as_type<char4>(_2207)) * int4(as_type<char4>(4079009050u))) + (reduce_add(int4(as_type<char4>(_2178)) * int4(as_type<char4>(4020497012u))) + (reduce_add(int4(as_type<char4>(_2149)) * int4(as_type<char4>(34248449u))) + (reduce_add(int4(as_type<char4>(_2120)) * int4(as_type<char4>(2599574776u))) + (reduce_add(int4(as_type<char4>(_2091)) * int4(as_type<char4>(4030011650u))) + (reduce_add(int4(as_type<char4>(_2062)) * int4(as_type<char4>(719319863u))) + (reduce_add(int4(as_type<char4>(_2033)) * int4(as_type<char4>(2500355613u))) + (reduce_add(int4(as_type<char4>(_2004)) * int4(as_type<char4>(4094943713u))) + (-188)))))))), reduce_add(int4(as_type<char4>(_2207)) * int4(as_type<char4>(3087520245u))) + (reduce_add(int4(as_type<char4>(_2178)) * int4(as_type<char4>(3789498919u))) + (reduce_add(int4(as_type<char4>(_2149)) * int4(as_type<char4>(4064012798u))) + (reduce_add(int4(as_type<char4>(_2120)) * int4(as_type<char4>(1144867234u))) + (reduce_add(int4(as_type<char4>(_2091)) * int4(as_type<char4>(269553139u))) + (reduce_add(int4(as_type<char4>(_2062)) * int4(as_type<char4>(89005512u))) + (reduce_add(int4(as_type<char4>(_2033)) * int4(as_type<char4>(2923604417u))) + (reduce_add(int4(as_type<char4>(_2004)) * int4(as_type<char4>(3908307714u))) + 131)))))))));
        int4 _2638 = int4(rint(((float4(int4(int(ScratchBuffer._m0[_2486] << 24u) >> 24, int(ScratchBuffer._m0[_2486] << 16u) >> 24, int(ScratchBuffer._m0[_2486] << 8u) >> 24, int(ScratchBuffer._m0[_2486]) >> 24)) * 0.03125) + (_2633 * 0.0009765625)) * 16.0));
        uint _2660 = (((uint(clamp(_2638.x, -128, 127)) & 255u) | ((uint(clamp(_2638.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2638.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2638.w, -128, 127)) & 255u) << 24u);
        bool _2663 = MLSR_Optimized_Constants.rcas_enabled == 0u;
        spvUnsafeArray<float4, 4> _1205;
        spvUnsafeArray<float3, 4> _1206;
        spvUnsafeArray<float3, 4> _1207;
        for (int _2665 = 0; _2665 < 4; _2665++)
        {
            uint2 _2675 = (_1235 * uint2(2u)) + uint2(_1104[_2665]);
            uint _2682 = (128u * uint(_1104[_2665].x)) + (256u * uint(_1104[_2665].y));
            int4 _2685;
            uint _2688;
            _2685 = int4(-114, -154, -399, -147);
            _2688 = _2682 + 64u;
            for (uint _2690 = 0u; _2690 != 16u; )
            {
                uint _2694 = _2688 >> 2u;
                int4 _2686 = _2685;
                _2686.x = reduce_add(int4(as_type<char4>(_2660)) * int4(as_type<char4>(_1098[_2694 + 3u]))) + (reduce_add(int4(as_type<char4>(_2617)) * int4(as_type<char4>(_1098[_2694 + 2u]))) + (reduce_add(int4(as_type<char4>(_2574)) * int4(as_type<char4>(_1098[_2694 + 1u]))) + (reduce_add(int4(as_type<char4>(_2531)) * int4(as_type<char4>(_1098[_2694]))) + _2685.x)));
                _2685 = _2686;
                _2688 += 16u;
                _2690 += 16u;
                continue;
            }
            int4 _2716;
            uint _2719;
            _2716 = _2685;
            _2719 = _2688;
            for (uint _2721 = 0u; _2721 != 16u; )
            {
                uint _2725 = _2719 >> 2u;
                int4 _2717 = _2716;
                _2717.y = reduce_add(int4(as_type<char4>(_2660)) * int4(as_type<char4>(_1098[_2725 + 3u]))) + (reduce_add(int4(as_type<char4>(_2617)) * int4(as_type<char4>(_1098[_2725 + 2u]))) + (reduce_add(int4(as_type<char4>(_2574)) * int4(as_type<char4>(_1098[_2725 + 1u]))) + (reduce_add(int4(as_type<char4>(_2531)) * int4(as_type<char4>(_1098[_2725]))) + _2716.y)));
                _2716 = _2717;
                _2719 += 16u;
                _2721 += 16u;
                continue;
            }
            int4 _2747;
            uint _2750;
            _2747 = _2716;
            _2750 = _2719;
            for (uint _2752 = 0u; _2752 != 16u; )
            {
                uint _2756 = _2750 >> 2u;
                int4 _2748 = _2747;
                _2748.z = reduce_add(int4(as_type<char4>(_2660)) * int4(as_type<char4>(_1098[_2756 + 3u]))) + (reduce_add(int4(as_type<char4>(_2617)) * int4(as_type<char4>(_1098[_2756 + 2u]))) + (reduce_add(int4(as_type<char4>(_2574)) * int4(as_type<char4>(_1098[_2756 + 1u]))) + (reduce_add(int4(as_type<char4>(_2531)) * int4(as_type<char4>(_1098[_2756]))) + _2747.z)));
                _2747 = _2748;
                _2750 += 16u;
                _2752 += 16u;
                continue;
            }
            int4 _2778;
            _2778 = _2747;
            for (uint _2781 = _2750, _2783 = 0u; _2783 != 16u; )
            {
                uint _2787 = _2781 >> 2u;
                int4 _2779 = _2778;
                _2779.w = reduce_add(int4(as_type<char4>(_2660)) * int4(as_type<char4>(_1098[_2787 + 3u]))) + (reduce_add(int4(as_type<char4>(_2617)) * int4(as_type<char4>(_1098[_2787 + 2u]))) + (reduce_add(int4(as_type<char4>(_2574)) * int4(as_type<char4>(_1098[_2787 + 1u]))) + (reduce_add(int4(as_type<char4>(_2531)) * int4(as_type<char4>(_1098[_2787]))) + _2778.w)));
                _2778 = _2779;
                _2781 += 16u;
                _2783 += 16u;
                continue;
            }
            _1205[_2665] = float4(1.0) / (float4(1.0) + exp(-(float4(_2778) * 0.0009765625)));
            int4 _2816;
            uint _2819;
            _2816 = int4(119, -300, -154, -92);
            _2819 = _2682;
            for (uint _2821 = 0u; _2821 != 16u; )
            {
                uint _2825 = _2819 >> 2u;
                int4 _2817 = _2816;
                _2817.x = reduce_add(int4(as_type<char4>(_2660)) * int4(as_type<char4>(_1098[_2825 + 3u]))) + (reduce_add(int4(as_type<char4>(_2617)) * int4(as_type<char4>(_1098[_2825 + 2u]))) + (reduce_add(int4(as_type<char4>(_2574)) * int4(as_type<char4>(_1098[_2825 + 1u]))) + (reduce_add(int4(as_type<char4>(_2531)) * int4(as_type<char4>(_1098[_2825]))) + _2816.x)));
                _2816 = _2817;
                _2819 += 16u;
                _2821 += 16u;
                continue;
            }
            int4 _2847;
            uint _2850;
            _2847 = _2816;
            _2850 = _2819;
            for (uint _2852 = 0u; _2852 != 16u; )
            {
                uint _2856 = _2850 >> 2u;
                int4 _2848 = _2847;
                _2848.y = reduce_add(int4(as_type<char4>(_2660)) * int4(as_type<char4>(_1098[_2856 + 3u]))) + (reduce_add(int4(as_type<char4>(_2617)) * int4(as_type<char4>(_1098[_2856 + 2u]))) + (reduce_add(int4(as_type<char4>(_2574)) * int4(as_type<char4>(_1098[_2856 + 1u]))) + (reduce_add(int4(as_type<char4>(_2531)) * int4(as_type<char4>(_1098[_2856]))) + _2847.y)));
                _2847 = _2848;
                _2850 += 16u;
                _2852 += 16u;
                continue;
            }
            int4 _2878;
            uint _2881;
            _2878 = _2847;
            _2881 = _2850;
            for (uint _2883 = 0u; _2883 != 16u; )
            {
                uint _2887 = _2881 >> 2u;
                int4 _2879 = _2878;
                _2879.z = reduce_add(int4(as_type<char4>(_2660)) * int4(as_type<char4>(_1098[_2887 + 3u]))) + (reduce_add(int4(as_type<char4>(_2617)) * int4(as_type<char4>(_1098[_2887 + 2u]))) + (reduce_add(int4(as_type<char4>(_2574)) * int4(as_type<char4>(_1098[_2887 + 1u]))) + (reduce_add(int4(as_type<char4>(_2531)) * int4(as_type<char4>(_1098[_2887]))) + _2878.z)));
                _2878 = _2879;
                _2881 += 16u;
                _2883 += 16u;
                continue;
            }
            int4 _2909;
            _2909 = _2878;
            for (uint _2912 = _2881, _2914 = 0u; _2914 != 16u; )
            {
                uint _2918 = _2912 >> 2u;
                int4 _2910 = _2909;
                _2910.w = reduce_add(int4(as_type<char4>(_2660)) * int4(as_type<char4>(_1098[_2918 + 3u]))) + (reduce_add(int4(as_type<char4>(_2617)) * int4(as_type<char4>(_1098[_2918 + 2u]))) + (reduce_add(int4(as_type<char4>(_2574)) * int4(as_type<char4>(_1098[_2918 + 1u]))) + (reduce_add(int4(as_type<char4>(_2531)) * int4(as_type<char4>(_1098[_2918]))) + _2909.w)));
                _2909 = _2910;
                _2912 += 16u;
                _2914 += 16u;
                continue;
            }
            float4 _2940 = float4(_2909) * 0.0009765625;
            float _2943 = _2940.x;
            float _2944 = exp(_2943);
            float _2946 = exp(-_2943);
            float _2954 = 2.0 / (1.0 + exp(-_2940.y));
            float _2959 = 2.0 / (1.0 + exp(-_2940.z));
            float _2960 = _2954 * _2954;
            float _2961 = _2959 * _2959;
            float _2962 = _2954 * _2959;
            float2 _2974 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + (float2(float(_2675.x), float(_2675.y)) * MLSR_Optimized_Constants.inv_scale)) + MLSR_Optimized_Constants.jitter;
            int2 _2976 = int2(rint(_2974));
            uint _2978 = uint(_2976.y);
            uint _2979 = _2978 - 1u;
            float _2981 = _2974.y;
            float _2985 = (float(_2979) - _2981) * MLSR_Optimized_Constants.scale.y;
            uint _2988 = uint(_2976.x);
            uint _2989 = _2988 - 1u;
            float _2991 = _2974.x;
            float _2995 = (float(_2989) - _2991) * MLSR_Optimized_Constants.scale.x;
            float _2997 = (_2995 * _2995) * _2960;
            float _2998 = 2.0 * ((_2944 - _2946) / (_2944 + _2946));
            float _3003 = (_2985 * _2985) * _2961;
            float _3006 = exp((-2.2634675502777099609375) * ((_2997 + ((_2998 * (_2995 * _2985)) * _2962)) + _3003));
            int2 _3017 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
            float3 _3025 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_2989, _2979)), int2(0), _3017))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
            float _3042 = (float(_2988) - _2991) * MLSR_Optimized_Constants.scale.x;
            float _3044 = (_3042 * _3042) * _2960;
            float _3051 = exp((-2.2634675502777099609375) * ((_3044 + ((_2998 * (_3042 * _2985)) * _2962)) + _3003));
            float3 _3062 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_2988, _2979)), int2(0), _3017))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
            uint _3078 = _2988 + 1u;
            float _3081 = (float(_3078) - _2991) * MLSR_Optimized_Constants.scale.x;
            float _3083 = (_3081 * _3081) * _2960;
            float _3090 = exp((-2.2634675502777099609375) * ((_3083 + ((_2998 * (_3081 * _2985)) * _2962)) + _3003));
            float3 _3101 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_3078, _2979)), int2(0), _3017))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
            float _3119 = (float(_2978) - _2981) * MLSR_Optimized_Constants.scale.y;
            float _3125 = (_3119 * _3119) * _2961;
            float _3128 = exp((-2.2634675502777099609375) * ((_2997 + ((_2998 * (_2995 * _3119)) * _2962)) + _3125));
            float3 _3139 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_2989, _2978)), int2(0), _3017))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
            float _3161 = exp((-2.2634675502777099609375) * ((_3044 + ((_2998 * (_3042 * _3119)) * _2962)) + _3125));
            float3 _3172 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_2988, _2978)), int2(0), _3017))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
            float3 _3187 = ((((precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_3025 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_3025 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3006) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_3062 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_3062 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3051)) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_3101 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_3101 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3090)) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_3139 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_3139 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3128)) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_3172 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_3172 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3161);
            float _3194 = exp((-2.2634675502777099609375) * ((_3083 + ((_2998 * (_3081 * _3119)) * _2962)) + _3125));
            float3 _3205 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_3078, _2978)), int2(0), _3017))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
            uint _3221 = _2978 + 1u;
            float _3224 = (float(_3221) - _2981) * MLSR_Optimized_Constants.scale.y;
            float _3230 = (_3224 * _3224) * _2961;
            float _3233 = exp((-2.2634675502777099609375) * ((_2997 + ((_2998 * (_2995 * _3224)) * _2962)) + _3230));
            float3 _3244 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_2989, _3221)), int2(0), _3017))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
            float _3266 = exp((-2.2634675502777099609375) * ((_3044 + ((_2998 * (_3042 * _3224)) * _2962)) + _3230));
            float3 _3277 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_2988, _3221)), int2(0), _3017))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
            float _3299 = exp((-2.2634675502777099609375) * ((_3083 + ((_2998 * (_3081 * _3224)) * _2962)) + _3230));
            float3 _3310 = powr(fast::clamp(r_input_color.read(uint2(uint2(clamp(int2(uint2(_3078, _3221)), int2(0), _3017))), 0u).xyz * 1.0, float3(0.0), float3(1.0)), float3(0.0126833133399486541748046875));
            float3 _3327 = ((((_3187 + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_3205 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_3205 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3194)) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_3244 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_3244 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3233)) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_3277 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_3277 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3266)) + (precise::max(log(float3(1.0) + (precise::max(powr(precise::max(_3310 - float3(0.8359375), float3(0.0)) / (float3(18.8515625) - (_3310 * 18.6875)), float3(6.277394771575927734375)) * 33.333332061767578125, float3(0.0)) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3299)) / float3((((((((_3006 + _3051) + _3090) + _3128) + _3161) + _3194) + _3233) + _3266) + _3299);
            float _3332 = 1.0 / (1.0 + exp(-_2940.w));
            float3 _3340 = (_3327 * (1.0 - _3332)) + (float3(r_reprojected_color.read(uint2(_2675), 0u).xyz) * _3332);
            _1206[_2665] = _3340;
            float3 _3359;
            if (_2663)
            {
                float3 _3351 = powr(precise::max(precise::max((exp(_3340 * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0)) * 0.02999999932944774627685546875, float3(1.0000000133514319600180897396058e-10)), float3(0.1593017578125));
                _3359 = precise::max(powr((float3(0.8359375) + (_3351 * 18.8515625)) / (float3(1.0) + (_3351 * 18.6875)), float3(78.84375)), float3(0.0));
            }
            else
            {
                _3359 = _3340;
            }
            _1207[_2665] = fast::clamp(_3359, float3(0.0), float3(64000.0));
        }
        uint2 _3362 = _1235 * uint2(2u);
        rw_recurrent_0.write(half4(_1205[0]), uint2((_3362 + uint2(_1104[0]))));
        rw_recurrent_0.write(half4(_1205[1]), uint2((_3362 + uint2(_1104[1]))));
        rw_recurrent_0.write(half4(_1205[2]), uint2((_3362 + uint2(_1104[2]))));
        rw_recurrent_0.write(half4(_1205[3]), uint2((_3362 + uint2(_1104[3]))));
        rw_history_color.write(_1206[0].xyzz, uint2((_3362 + uint2(_1104[0]))));
        rw_history_color.write(_1206[1].xyzz, uint2((_3362 + uint2(_1104[1]))));
        rw_history_color.write(_1206[2].xyzz, uint2((_3362 + uint2(_1104[2]))));
        rw_history_color.write(_1206[3].xyzz, uint2((_3362 + uint2(_1104[3]))));
        rw_mlsr_output_color.write(_1207[0].xyzz, uint2((_3362 + uint2(_1104[0]))));
        rw_mlsr_output_color.write(_1207[1].xyzz, uint2((_3362 + uint2(_1104[1]))));
        rw_mlsr_output_color.write(_1207[2].xyzz, uint2((_3362 + uint2(_1104[2]))));
        rw_mlsr_output_color.write(_1207[3].xyzz, uint2((_3362 + uint2(_1104[3]))));
        break;
    } while(false);
}

