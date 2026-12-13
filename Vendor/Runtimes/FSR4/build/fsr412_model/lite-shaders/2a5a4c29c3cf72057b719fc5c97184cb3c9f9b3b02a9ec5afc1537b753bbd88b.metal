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

constant spvUnsafeArray<uint, 576> _1092 = spvUnsafeArray<uint, 576>({ 168558335u, 420744453u, 4128176897u, 50528016u, 4212263412u, 4043764986u, 4227399165u, 4278385927u, 4193847802u, 3489205507u, 4043111157u, 4009496071u, 4227465207u, 49740278u, 4228511226u, 4210822148u, 4194965501u, 4009621502u, 16450307u, 4060612617u, 4077066512u, 420931845u, 4245418748u, 4278842089u, 268893189u, 469697794u, 117645332u, 32566028u, 4211409413u, 4160295425u, 4195023619u, 4177854735u, 4278985479u, 554886171u, 3993765348u, 4244298712u, 33757955u, 134481666u, 4227270409u, 50395133u, 4143117072u, 3371700996u, 4144036596u, 117965576u, 4227727609u, 4161215492u, 4210881024u, 3941989133u, 4261474311u, 520161270u, 395541u, 234557197u, 66319622u, 320801292u, 101317630u, 33033987u, 3974298383u, 3203732221u, 4210030582u, 419110384u, 185338366u, 201980432u, 4127852798u, 4127325958u, 4177329907u, 4211345913u, 284559868u, 4210947058u, 3960279540u, 3875720191u, 3908753406u, 4093419030u, 4143577849u, 537191412u, 419039231u, 4159887591u, 34151179u, 454223622u, 4061855999u, 16838655u, 218566156u, 16647424u, 117970440u, 151136261u, 14996754u, 3973189628u, 4293263861u, 268186890u, 69017338u, 251397109u, 352187160u, 4177462807u, 4278917378u, 386136828u, 167906055u, 4161076215u, 4074757095u, 3386119916u, 13957869u, 334969359u, 51651841u, 1006563065u, 4111466771u, 3843095821u, 4176336123u, 4009490940u, 4243324653u, 269022721u, 185073672u, 184821257u, 4178115058u, 4194176775u, 4246270472u, 535883272u, 3759459828u, 3843218987u, 286588394u, 1157039872u, 417799666u, 3892453916u, 3926055941u, 4278254069u, 4243523062u, 4261999865u, 184349154u, 3940548081u, 551226362u, 3958969868u, 118096649u, 369758214u, 68092165u, 268960002u, 4179170032u, 4045403113u, 4211080720u, 4210882810u, 34156530u, 453436914u, 118298903u, 4059826437u, 4076927990u, 217510393u, 4144234484u, 4244764420u, 4228194818u, 3790663420u, 16390413u, 67569661u, 202252284u, 335539725u, 118100733u, 168626677u, 167504915u, 4026208014u, 49219069u, 4176540414u, 4194303231u, 250544123u, 133891082u, 4177788162u, 3825209377u, 3724872989u, 3724081368u, 50190569u, 4294241029u, 100532222u, 4144035580u, 134083317u, 84216325u, 3942120959u, 50468362u, 84999434u, 4277466366u, 201722872u, 50394884u, 33230588u, 17751785u, 235211256u, 49871099u, 4244634384u, 66319360u, 67696654u, 134087173u, 351146237u, 66980089u, 151320322u, 4262394622u, 16716806u, 335808258u, 302384140u, 34279166u, 4093187589u, 4228845573u, 587859721u, 4245489178u, 4009948696u, 99479543u, 3809474805u, 351479815u, 65745126u, 116723184u, 151518211u, 4060154606u, 32573450u, 4192853007u, 283697660u, 84999934u, 133821920u, 50463470u, 4125749247u, 4261742834u, 134805243u, 68035827u, 285739773u, 4143580671u, 4278781727u, 4196473078u, 3371438095u, 4160870126u, 4094224674u, 4210556945u, 4159964660u, 418190347u, 100537058u, 4111602445u, 823127543u, 133626395u, 3740666633u, 167249135u, 4043044607u, 14681834u, 1573854u, 167637756u, 235074805u, 81928182u, 252377082u, 66188519u, 99621121u, 217710070u, 4092659462u, 4261873645u, 3841470706u, 16061182u, 150287888u, 100317964u, 789109744u, 819726548u, 119411133u, 4110008626u, 302964462u, 4142987252u, 454095815u, 845839u, 4277137911u, 134344452u, 3892770568u, 3842372653u, 3235896085u, 4260073409u, 3560153824u, 3299271140u, 2361421057u, 654334729u, 3079718408u, 892334859u, 4007725586u, 4010335199u, 657942036u, 3772832270u, 2150309124u, 4076796699u, 3888367358u, 4212985118u, 4113752830u, 3708989417u, 119968779u, 4087709910u, 3002935222u, 382486293u, 920794323u, 347299098u, 2877946904u, 2127292862u, 3766573785u, 469557455u, 794567149u, 81134320u, 437856012u, 3994355403u, 165064897u, 211677991u, 3794137437u, 2370291694u, 3627074557u, 3122257402u, 3813183972u, 3640397006u, 3287485668u, 3937805085u, 3504738309u, 2952333780u, 3792372693u, 1288839486u, 2931348008u, 3574257439u, 506184154u, 3691624493u, 4159671646u, 3883057839u, 571897809u, 4120498602u, 3396157723u, 549730102u, 1806891588u, 1338572577u, 801242597u, 4027812224u, 4246669815u, 3891535774u, 488776086u, 252708097u, 453057028u, 336266501u, 595460u, 550574590u, 2919105044u, 620896781u, 79571197u, 437381380u, 3943833339u, 33677515u, 3960936712u, 15592701u, 116977657u, 4228384503u, 49743360u, 4261417222u, 4044487415u, 4044029432u, 184940022u, 4227999763u, 404625663u, 4230874112u, 3842113797u, 4211471087u, 4090027525u, 533136911u, 217909509u, 4060148487u, 4075821047u, 4277733116u, 4212459269u, 4075426826u, 1707726858u, 67054108u, 552543467u, 4109042389u, 4242074368u, 4040750841u, 4026064891u, 185466364u, 596728u, 33817313u, 3927504657u, 4060016900u, 3993316084u, 4293846772u, 3975806980u, 48893441u, 3372948477u, 637338617u, 4173597184u, 3942776320u, 151716097u, 4259901945u, 4026200844u, 53342463u, 420811759u, 4227785447u, 3743021072u, 538052094u, 468647681u, 587405065u, 3875943689u, 84473352u, 638519805u, 201457667u, 134873857u, 4093838595u, 4144226558u, 4210360337u, 4077122311u, 4109956615u, 4193708289u, 4043503600u, 34075894u, 4193978093u, 367980543u, 51382534u, 4143450118u, 17306605u, 3925932793u, 100668159u, 4076733712u, 4194502645u, 151714566u, 4143972071u, 4177852416u, 33879827u, 4010674179u, 4143578367u, 133424133u, 4076802312u, 16186371u, 4278454287u, 4261475582u, 4144832508u, 687661831u, 4278457862u, 4227199737u, 16321285u, 4144236038u, 4160355578u, 4143704064u, 16778502u, 4210819332u, 151195139u, 4144431378u, 66713603u, 285481979u, 101118461u, 4126804226u, 4228058128u, 3942522120u, 4144103942u, 16448264u, 4076867582u, 538049555u, 67108869u, 4143708163u, 4127004159u, 4110415114u, 4077911293u, 16848381u, 117638141u, 4278386174u, 4262268690u, 66328838u, 4094953981u, 301864957u, 284489458u, 4212456176u, 4197053173u, 304535542u, 3724338403u, 137880813u, 3690917619u, 1039387642u, 3908364056u, 4227850784u, 251262979u, 4094099459u, 4212719860u, 50269697u, 184163586u, 3859219455u, 134814491u, 4192409368u, 49227027u, 4244180990u, 336474658u, 3924494851u, 3857710339u, 114359806u, 483856427u, 47970841u, 3993896207u, 118424572u, 3708418808u, 52678654u, 101053178u, 3942718704u, 4276212386u, 185922015u, 4109698803u, 1038410234u, 4210426395u, 3960268816u, 101579253u, 117574907u, 49872363u, 4263375122u, 1182736u, 185473288u, 386137095u, 3791854076u, 4228639003u, 419361795u, 4062575617u, 286061815u, 4094756868u, 554700286u, 216403966u, 4228255244u, 4194762752u, 167184636u, 234945791u, 4261287437u, 284687627u, 3036551939u, 268957925u, 4143577860u, 117110796u, 201394695u, 302119695u, 4294184706u, 3910539252u, 3942771707u, 4142530572u, 3892570894u, 3959621112u, 66973951u, 4126602734u, 4093251321u, 4210556660u, 335476222u, 4111202807u, 4110027522u, 4261549048u, 3840994807u, 66919421u, 17235974u, 201134834u, 251786999u, 134613508u, 50141441u, 980254u, 118162437u, 4193847814u, 167898619u, 3909290510u, 150405373u, 4177001222u, 4262129401u, 3875605007u, 98688776u, 4209444122u, 4192465912u, 16515079u, 66325498u, 15726328u, 4227722230u, 66711556u, 3975740667u, 251398391u, 4228255242u, 4227730686u, 67640581u, 33093624u, 4059368439u, 151383563u, 4246214663u, 4146131958u, 68221705u, 4144037645u, 538642437u, 4227594752u, 117375991u, 66973684u, 101380614u, 117433073u, 4143786490u, 194567u, 4210683656u, 167578393u, 4059042568u });
constant spvUnsafeArray<uint, 128> _1093 = spvUnsafeArray<uint, 128>({ 4026989042u, 452722946u, 68296957u, 151190779u, 4110677997u, 538571517u, 3993105147u, 4176676096u, 234880512u, 536089092u, 4077647332u, 4127332345u, 516763657u, 266204428u, 1221789696u, 4157733649u, 4210623488u, 4026992902u, 233827562u, 67433962u, 33488397u, 4245289973u, 168753661u, 4194897407u, 4210948339u, 251263743u, 83884304u, 4245029374u, 83755263u, 4127788049u, 118422527u, 4027056901u, 3976526064u, 486343427u, 34742778u, 184548089u, 4277537011u, 504952580u, 4144626947u, 49484016u, 301533187u, 569513736u, 4178443750u, 4211219439u, 183055367u, 417845772u, 568846586u, 3958947349u, 16912913u, 3976599041u, 68350702u, 201459455u, 4294768908u, 34142454u, 202046719u, 4178119158u, 83690743u, 234619644u, 17561359u, 395790u, 33488896u, 4194831884u, 50791420u, 4077127427u, 4026858225u, 519766276u, 18162426u, 218234614u, 3976066804u, 471791612u, 4143969795u, 4092393982u, 16055817u, 452467971u, 4178180590u, 4059497207u, 820248331u, 871687953u, 620100084u, 386136072u, 4227594494u, 3909752573u, 4076010456u, 17170181u, 4294901267u, 4228578296u, 202504191u, 4178054649u, 4227791342u, 117440768u, 150796811u, 4177984510u, 4278122496u, 4227991051u, 4194699003u, 4194501889u, 4026857970u, 452657666u, 85206013u, 167836665u, 4142859253u, 320469251u, 4127718408u, 4209770992u, 65929481u, 351672837u, 4178311922u, 4109960175u, 520101912u, 1393089289u, 351593721u, 287167513u, 4227137274u, 4059957247u, 4192529380u, 201651453u, 4244437264u, 17365497u, 235797758u, 4161276912u, 83756787u, 117574397u, 84539657u, 4245030157u, 4177196030u, 4261346574u, 66780159u, 4144430583u });
constant spvUnsafeArray<int2, 4> _1099 = spvUnsafeArray<int2, 4>({ int2(0), int2(1, 0), int2(0, 1), int2(1) });

kernel void fsr4_model_v07_fp8_no_scale_postpass(const device type_RWByteAddressBuffer& ScratchBuffer [[buffer(0)]], constant type_MLSR_Optimized_Constants& MLSR_Optimized_Constants [[buffer(1)]], texture2d<float> r_input_color [[texture(0)]], texture2d<float> r_input_exposure [[texture(1)]], texture2d<half> r_reprojected_color [[texture(2)]], texture2d<float, access::write> rw_history_color [[texture(3)]], texture2d<float, access::write> rw_mlsr_output_color [[texture(4)]], texture2d<half, access::write> rw_recurrent_0 [[texture(5)]], texture2d<float, access::write> rw_auto_exposure_texture [[texture(6)]], uint3 gl_GlobalInvocationID [[thread_position_in_grid]], uint3 gl_WorkGroupID [[threadgroup_position_in_grid]], uint3 gl_LocalInvocationID [[thread_position_in_threadgroup]])
{
    do
    {
        if (all(gl_GlobalInvocationID.xy == uint2(0u)))
        {
            float _1210;
            if (r_input_exposure.read(uint2(uint2(0u)), 0u).x == 0.0)
            {
                _1210 = 1.0;
            }
            else
            {
                _1210 = r_input_exposure.read(uint2(uint2(0u)), 0u).x;
            }
            rw_auto_exposure_texture.write(float4(_1210), uint2(uint2(1u, 0u)));
        }
        uint2 _1220 = uint2(int2(int(MLSR_Optimized_Constants.width), int(MLSR_Optimized_Constants.height)) / int2(2));
        uint _1223 = gl_LocalInvocationID.x >> 2u;
        uint2 _1236 = uint2(((_1223 % 8u) << 1u) | (gl_LocalInvocationID.x & 1u), ((_1223 / 8u) << 1u) | ((gl_LocalInvocationID.x & 3u) >> 1u)) + (gl_WorkGroupID.xy * uint2(16u));
        if (any(_1236 >= _1220))
        {
            break;
        }
        int4 _1245 = int4(int(_1236.x), int(_1236.y), 0, 0);
        int4 _1246 = _1245 - int4(1, 1, 0, 0);
        spvUnsafeArray<int, 16> _1183;
        _1183[0u] = 12;
        _1183[1u] = -562;
        _1183[2u] = -410;
        _1183[3u] = 231;
        _1183[4u] = -757;
        _1183[5u] = 66;
        _1183[6u] = 685;
        _1183[7u] = -89;
        _1183[8u] = 305;
        _1183[9u] = 1062;
        _1183[10u] = 514;
        _1183[11u] = -1024;
        _1183[12u] = -225;
        _1183[13u] = -234;
        _1183[14u] = -377;
        _1183[15u] = -271;
        int2 _1263 = _1246.xy;
        bool _1272;
        if (all(_1263 >= int2(0)))
        {
            _1272 = all((uint2(_1263) + uint2(2u)) < _1220);
        }
        else
        {
            _1272 = false;
        }
        if (_1272)
        {
            uint _1277;
            _1277 = 0u;
            spvUnsafeArray<spvUnsafeArray<uint, 4>, 9> _1184;
            for (; _1277 < 3u; _1277++)
            {
                uint _1284;
                _1284 = 0u;
                for (; _1284 < 3u; _1284++)
                {
                    uint _1291 = (_1277 * 3u) + _1284;
                    for (uint _1293 = 0u, _1296 = 0u; _1296 != 16u; )
                    {
                        uint4 _1306 = uint4(_1246 + int4(int(_1284), int(_1277), int(_1296), 0)) + uint4(1u, 1u, 0u, 0u);
                        uint _1318 = (((((16u * _1306.x) + (61472u * _1306.y)) + _1306.z) + (132902464u * _1306.w)) + 265804928u) >> 2u;
                        _1184[_1291][_1293] = ScratchBuffer._m0[_1318];
                        _1184[_1291][_1293 + 1u] = ScratchBuffer._m0[_1318 + 1u];
                        _1184[_1291][_1293 + 2u] = ScratchBuffer._m0[_1318 + 2u];
                        _1184[_1291][_1293 + 3u] = ScratchBuffer._m0[_1318 + 3u];
                        _1293 += 4u;
                        _1296 += 16u;
                        continue;
                    }
                }
            }
            uint _1338;
            _1338 = 0u;
            for (; _1338 < 3u; _1338++)
            {
                uint _1345;
                _1345 = 0u;
                for (; _1345 < 3u; _1345++)
                {
                    uint _1352 = (_1338 * 3u) + _1345;
                    uint _1354;
                    _1354 = 0u;
                    for (; _1354 != 16u; _1354++)
                    {
                        for (uint _1361 = 0u, _1364 = 0u; _1364 != 16u; )
                        {
                            uint _1374 = ((((256u * _1345) + (768u * _1338)) + _1364) + (16u * _1354)) >> 2u;
                            _1183[_1354] = reduce_add(int4(as_type<char4>(_1184[_1352][_1361])) * int4(as_type<char4>(_1092[_1374]))) + _1183[_1354];
                            _1183[_1354] = reduce_add(int4(as_type<char4>(_1184[_1352][_1361 + 1u])) * int4(as_type<char4>(_1092[_1374 + 1u]))) + _1183[_1354];
                            _1183[_1354] = reduce_add(int4(as_type<char4>(_1184[_1352][_1361 + 2u])) * int4(as_type<char4>(_1092[_1374 + 2u]))) + _1183[_1354];
                            _1183[_1354] = reduce_add(int4(as_type<char4>(_1184[_1352][_1361 + 3u])) * int4(as_type<char4>(_1092[_1374 + 3u]))) + _1183[_1354];
                            _1361 += 4u;
                            _1364 += 16u;
                            continue;
                        }
                    }
                }
            }
        }
        else
        {
            uint _1411;
            _1411 = 0u;
            spvUnsafeArray<uint, 4> _1185;
            for (; _1411 < 3u; _1411++)
            {
                uint _1418;
                _1418 = 0u;
                for (; _1418 < 3u; _1418++)
                {
                    int _1424 = int(_1418);
                    int _1425 = int(_1411);
                    int4 _1427 = _1246 + int4(_1424, _1425, 0, 0);
                    bool2 _1431 = bool2((_1427 >= int4(0)).xy);
                    bool2 _1436 = uint2(int2(_1427.xy)) < _1220;
                    if (!all(bool2(_1431.x && _1436.x, _1431.y && _1436.y)))
                    {
                        continue;
                    }
                    for (uint _1443 = 0u, _1446 = 0u; _1446 != 16u; )
                    {
                        uint4 _1454 = uint4(_1246 + int4(_1424, _1425, int(_1446), 0)) + uint4(1u, 1u, 0u, 0u);
                        uint _1466 = (((((16u * _1454.x) + (61472u * _1454.y)) + _1454.z) + (132902464u * _1454.w)) + 265804928u) >> 2u;
                        _1185[_1443] = ScratchBuffer._m0[_1466];
                        _1185[_1443 + 1u] = ScratchBuffer._m0[_1466 + 1u];
                        _1185[_1443 + 2u] = ScratchBuffer._m0[_1466 + 2u];
                        _1185[_1443 + 3u] = ScratchBuffer._m0[_1466 + 3u];
                        _1443 += 4u;
                        _1446 += 16u;
                        continue;
                    }
                    uint _1486;
                    _1486 = 0u;
                    for (; _1486 != 16u; _1486++)
                    {
                        for (uint _1493 = 0u, _1496 = 0u; _1496 != 16u; )
                        {
                            uint _1506 = ((((256u * _1418) + (768u * _1411)) + _1496) + (16u * _1486)) >> 2u;
                            _1183[_1486] = reduce_add(int4(as_type<char4>(_1185[_1493])) * int4(as_type<char4>(_1092[_1506]))) + _1183[_1486];
                            _1183[_1486] = reduce_add(int4(as_type<char4>(_1185[_1493 + 1u])) * int4(as_type<char4>(_1092[_1506 + 1u]))) + _1183[_1486];
                            _1183[_1486] = reduce_add(int4(as_type<char4>(_1185[_1493 + 2u])) * int4(as_type<char4>(_1092[_1506 + 2u]))) + _1183[_1486];
                            _1183[_1486] = reduce_add(int4(as_type<char4>(_1185[_1493 + 3u])) * int4(as_type<char4>(_1092[_1506 + 3u]))) + _1183[_1486];
                            _1493 += 4u;
                            _1496 += 16u;
                            continue;
                        }
                    }
                }
            }
        }
        spvUnsafeArray<uint, 4> _1186;
        for (uint _1543 = 0u; _1543 != 16u; )
        {
            int4 _1559 = int4(_1183[_1543], _1183[_1543 + 1u], _1183[_1543 + 2u], _1183[_1543 + 3u]);
            int4 _1564 = ((_1559 + int4(127)) + ((_1559 >> int4(8)) & int4(1))) >> int4(8);
            _1186[_1543 / 4u] = (((uint(clamp(_1564.x, -128, 127)) & 255u) | ((uint(clamp(_1564.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1564.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1564.w, -128, 127)) & 255u) << 24u);
            _1543 += 4u;
            continue;
        }
        int4 _1978 = max(int4(reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(538581545u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(886701304u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(3756852697u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3438542389u))) + 251))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(1009317871u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(4293543162u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(3876836836u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(4240319931u))) + 1308))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(136377610u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3372417559u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(704253743u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(285150937u))) + 246))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(1108013606u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(1310145009u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(3893291829u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(2091841814u))) + 78)))), int4(0));
        int4 _1983 = ((_1978 + int4(127)) + ((_1978 >> int4(8)) & int4(1))) >> int4(8);
        uint _2005 = (((uint(clamp(_1983.x, -128, 127)) & 255u) | ((uint(clamp(_1983.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1983.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1983.w, -128, 127)) & 255u) << 24u);
        int4 _2007 = max(int4(reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3327519418u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3602768106u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(3812183253u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(2149562307u))) + 70))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(356877948u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(2864261013u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(1674569422u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(4096202630u))) + (-1971)))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(73845415u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(62440667u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(3007970086u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3454570477u))) + 826))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(2517043482u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3604537904u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(3538321468u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(2774909236u))) + 82)))), int4(0));
        int4 _2012 = ((_2007 + int4(127)) + ((_2007 >> int4(8)) & int4(1))) >> int4(8);
        uint _2034 = (((uint(clamp(_2012.x, -128, 127)) & 255u) | ((uint(clamp(_2012.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2012.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2012.w, -128, 127)) & 255u) << 24u);
        int4 _2036 = max(int4(reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(486474256u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3924376269u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(3961138659u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(608110419u))) + 358))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(4093556469u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3170375641u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(4005426966u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(871500501u))) + 100))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(2132015779u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3570788325u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(890535917u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3322271051u))) + 117))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(2047931883u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3738163441u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(3725875957u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3708091970u))) + 67)))), int4(0));
        int4 _2041 = ((_2036 + int4(127)) + ((_2036 >> int4(8)) & int4(1))) >> int4(8);
        uint _2063 = (((uint(clamp(_2041.x, -128, 127)) & 255u) | ((uint(clamp(_2041.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2041.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2041.w, -128, 127)) & 255u) << 24u);
        int4 _2065 = max(int4(reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3979214620u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(15408163u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(454758178u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(285274184u))) + (-259)))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(2870790911u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(874964793u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(149154249u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(64300529u))) + (-7)))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(318440958u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(1076181761u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(1055851050u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(984289827u))) + 28))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3004152594u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(656264728u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(3506292935u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(1122127651u))) + 441)))), int4(0));
        int4 _2070 = ((_2065 + int4(127)) + ((_2065 >> int4(8)) & int4(1))) >> int4(8);
        uint _2092 = (((uint(clamp(_2070.x, -128, 127)) & 255u) | ((uint(clamp(_2070.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2070.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2070.w, -128, 127)) & 255u) << 24u);
        int4 _2094 = max(int4(reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(1812663979u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3874999049u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(788291821u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3035216099u))) + 151))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3190225184u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3771201828u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(2262599022u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3174222194u))) + 197))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3069444894u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3824418332u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(956812473u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(4250192363u))) + 200))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3821531579u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(4241593509u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(3957114625u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(1338832037u))) + 1211)))), int4(0));
        int4 _2099 = ((_2094 + int4(127)) + ((_2094 >> int4(8)) & int4(1))) >> int4(8);
        uint _2121 = (((uint(clamp(_2099.x, -128, 127)) & 255u) | ((uint(clamp(_2099.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2099.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2099.w, -128, 127)) & 255u) << 24u);
        int4 _2123 = max(int4(reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(4243384514u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(738264573u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(686095582u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3542357510u))) + 888))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(1521827110u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3808320277u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(4034976322u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(2537147406u))) + (-27)))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(151068683u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(659029545u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(4095878113u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3911914470u))) + 40))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3974163211u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3922922262u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(4144572169u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(218691823u))) + 219)))), int4(0));
        int4 _2128 = ((_2123 + int4(127)) + ((_2123 >> int4(8)) & int4(1))) >> int4(8);
        uint _2150 = (((uint(clamp(_2128.x, -128, 127)) & 255u) | ((uint(clamp(_2128.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2128.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2128.w, -128, 127)) & 255u) << 24u);
        int4 _2152 = max(int4(reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(1972255763u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3636557050u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(159624539u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3712801629u))) + (-3)))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(2953201095u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3539870207u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(133958635u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(115672546u))) + 520))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(1285621727u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(146146778u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(200650058u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(1009856092u))) + (-160)))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3423985649u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(4075818496u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(420085291u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3940549405u))) + (-23))))), int4(0));
        int4 _2157 = ((_2152 + int4(127)) + ((_2152 >> int4(8)) & int4(1))) >> int4(8);
        uint _2179 = (((uint(clamp(_2157.x, -128, 127)) & 255u) | ((uint(clamp(_2157.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2157.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2157.w, -128, 127)) & 255u) << 24u);
        int4 _2181 = max(int4(reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(505161986u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(571663604u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(486788591u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(217251101u))) + (-251)))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(453120512u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(4092069641u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(200073971u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(1307838507u))) + 66))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(4210816534u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3527476209u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(588776169u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(4007721775u))) + 742))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(4278130938u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(351344396u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(1438904u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(4245353253u))) + 436)))), int4(0));
        int4 _2186 = ((_2181 + int4(127)) + ((_2181 >> int4(8)) & int4(1))) >> int4(8);
        uint _2208 = (((uint(clamp(_2186.x, -128, 127)) & 255u) | ((uint(clamp(_2186.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2186.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2186.w, -128, 127)) & 255u) << 24u);
        uint4 _2466 = uint4(_1245) + uint4(1u, 1u, 0u, 0u);
        uint _2478 = (((((16u * _2466.x) + (61472u * _2466.y)) + _2466.z) + (132902464u * _2466.w)) + 265804928u) >> 2u;
        uint _2481 = _2478 + 1u;
        uint _2484 = _2478 + 2u;
        uint _2487 = _2478 + 3u;
        float4 _2505 = float4(int4(reduce_add(int4(as_type<char4>(_2208)) * int4(as_type<char4>(33759016u))) + (reduce_add(int4(as_type<char4>(_2179)) * int4(as_type<char4>(3856594695u))) + (reduce_add(int4(as_type<char4>(_2150)) * int4(as_type<char4>(3674149410u))) + (reduce_add(int4(as_type<char4>(_2121)) * int4(as_type<char4>(3909254076u))) + (reduce_add(int4(as_type<char4>(_2092)) * int4(as_type<char4>(264827635u))) + (reduce_add(int4(as_type<char4>(_2063)) * int4(as_type<char4>(3346006199u))) + (reduce_add(int4(as_type<char4>(_2034)) * int4(as_type<char4>(2161968151u))) + (reduce_add(int4(as_type<char4>(_2005)) * int4(as_type<char4>(1579357662u))) + (-11)))))))), reduce_add(int4(as_type<char4>(_2208)) * int4(as_type<char4>(419502127u))) + (reduce_add(int4(as_type<char4>(_2179)) * int4(as_type<char4>(3707693534u))) + (reduce_add(int4(as_type<char4>(_2150)) * int4(as_type<char4>(47590376u))) + (reduce_add(int4(as_type<char4>(_2121)) * int4(as_type<char4>(2515331379u))) + (reduce_add(int4(as_type<char4>(_2092)) * int4(as_type<char4>(22214920u))) + (reduce_add(int4(as_type<char4>(_2063)) * int4(as_type<char4>(1786826809u))) + (reduce_add(int4(as_type<char4>(_2034)) * int4(as_type<char4>(282753610u))) + (reduce_add(int4(as_type<char4>(_2005)) * int4(as_type<char4>(3289909211u))) + 36))))))), reduce_add(int4(as_type<char4>(_2208)) * int4(as_type<char4>(3175093755u))) + (reduce_add(int4(as_type<char4>(_2179)) * int4(as_type<char4>(458469595u))) + (reduce_add(int4(as_type<char4>(_2150)) * int4(as_type<char4>(320666086u))) + (reduce_add(int4(as_type<char4>(_2121)) * int4(as_type<char4>(237731096u))) + (reduce_add(int4(as_type<char4>(_2092)) * int4(as_type<char4>(3258469053u))) + (reduce_add(int4(as_type<char4>(_2063)) * int4(as_type<char4>(2469869568u))) + (reduce_add(int4(as_type<char4>(_2034)) * int4(as_type<char4>(3249272143u))) + (reduce_add(int4(as_type<char4>(_2005)) * int4(as_type<char4>(2246591768u))) + 210))))))), reduce_add(int4(as_type<char4>(_2208)) * int4(as_type<char4>(252633830u))) + (reduce_add(int4(as_type<char4>(_2179)) * int4(as_type<char4>(485893440u))) + (reduce_add(int4(as_type<char4>(_2150)) * int4(as_type<char4>(234474277u))) + (reduce_add(int4(as_type<char4>(_2121)) * int4(as_type<char4>(491251218u))) + (reduce_add(int4(as_type<char4>(_2092)) * int4(as_type<char4>(3692245455u))) + (reduce_add(int4(as_type<char4>(_2063)) * int4(as_type<char4>(1120468241u))) + (reduce_add(int4(as_type<char4>(_2034)) * int4(as_type<char4>(3950100865u))) + (reduce_add(int4(as_type<char4>(_2005)) * int4(as_type<char4>(4190837023u))) + 202)))))))));
        int4 _2510 = int4(rint(((float4(int4(int(ScratchBuffer._m0[_2478] << 24u) >> 24, int(ScratchBuffer._m0[_2478] << 16u) >> 24, int(ScratchBuffer._m0[_2478] << 8u) >> 24, int(ScratchBuffer._m0[_2478]) >> 24)) * 0.03125) + (_2505 * 0.0009765625)) * 16.0));
        uint _2532 = (((uint(clamp(_2510.x, -128, 127)) & 255u) | ((uint(clamp(_2510.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2510.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2510.w, -128, 127)) & 255u) << 24u);
        float4 _2548 = float4(int4(reduce_add(int4(as_type<char4>(_2208)) * int4(as_type<char4>(688918234u))) + (reduce_add(int4(as_type<char4>(_2179)) * int4(as_type<char4>(3977966286u))) + (reduce_add(int4(as_type<char4>(_2150)) * int4(as_type<char4>(340277744u))) + (reduce_add(int4(as_type<char4>(_2121)) * int4(as_type<char4>(471100934u))) + (reduce_add(int4(as_type<char4>(_2092)) * int4(as_type<char4>(4044624334u))) + (reduce_add(int4(as_type<char4>(_2063)) * int4(as_type<char4>(300993789u))) + (reduce_add(int4(as_type<char4>(_2034)) * int4(as_type<char4>(2786520040u))) + (reduce_add(int4(as_type<char4>(_2005)) * int4(as_type<char4>(3688830933u))) + (-13)))))))), reduce_add(int4(as_type<char4>(_2208)) * int4(as_type<char4>(468169481u))) + (reduce_add(int4(as_type<char4>(_2179)) * int4(as_type<char4>(701553169u))) + (reduce_add(int4(as_type<char4>(_2150)) * int4(as_type<char4>(689116222u))) + (reduce_add(int4(as_type<char4>(_2121)) * int4(as_type<char4>(289816205u))) + (reduce_add(int4(as_type<char4>(_2092)) * int4(as_type<char4>(347010801u))) + (reduce_add(int4(as_type<char4>(_2063)) * int4(as_type<char4>(3531427030u))) + (reduce_add(int4(as_type<char4>(_2034)) * int4(as_type<char4>(2950814750u))) + (reduce_add(int4(as_type<char4>(_2005)) * int4(as_type<char4>(1275920594u))) + (-2)))))))), reduce_add(int4(as_type<char4>(_2208)) * int4(as_type<char4>(114426414u))) + (reduce_add(int4(as_type<char4>(_2179)) * int4(as_type<char4>(14494244u))) + (reduce_add(int4(as_type<char4>(_2150)) * int4(as_type<char4>(4195938564u))) + (reduce_add(int4(as_type<char4>(_2121)) * int4(as_type<char4>(4229719703u))) + (reduce_add(int4(as_type<char4>(_2092)) * int4(as_type<char4>(451205366u))) + (reduce_add(int4(as_type<char4>(_2063)) * int4(as_type<char4>(1261377784u))) + (reduce_add(int4(as_type<char4>(_2034)) * int4(as_type<char4>(2398087965u))) + (reduce_add(int4(as_type<char4>(_2005)) * int4(as_type<char4>(4146264524u))) + (-65)))))))), reduce_add(int4(as_type<char4>(_2208)) * int4(as_type<char4>(1139480554u))) + (reduce_add(int4(as_type<char4>(_2179)) * int4(as_type<char4>(3960535774u))) + (reduce_add(int4(as_type<char4>(_2150)) * int4(as_type<char4>(202251531u))) + (reduce_add(int4(as_type<char4>(_2121)) * int4(as_type<char4>(3911024606u))) + (reduce_add(int4(as_type<char4>(_2092)) * int4(as_type<char4>(3855885293u))) + (reduce_add(int4(as_type<char4>(_2063)) * int4(as_type<char4>(3995597045u))) + (reduce_add(int4(as_type<char4>(_2034)) * int4(as_type<char4>(2162360854u))) + (reduce_add(int4(as_type<char4>(_2005)) * int4(as_type<char4>(905111019u))) + (-164))))))))));
        int4 _2553 = int4(rint(((float4(int4(int(ScratchBuffer._m0[_2481] << 24u) >> 24, int(ScratchBuffer._m0[_2481] << 16u) >> 24, int(ScratchBuffer._m0[_2481] << 8u) >> 24, int(ScratchBuffer._m0[_2481]) >> 24)) * 0.03125) + (_2548 * 0.0009765625)) * 16.0));
        uint _2575 = (((uint(clamp(_2553.x, -128, 127)) & 255u) | ((uint(clamp(_2553.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2553.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2553.w, -128, 127)) & 255u) << 24u);
        float4 _2591 = float4(int4(reduce_add(int4(as_type<char4>(_2208)) * int4(as_type<char4>(722388991u))) + (reduce_add(int4(as_type<char4>(_2179)) * int4(as_type<char4>(566817828u))) + (reduce_add(int4(as_type<char4>(_2150)) * int4(as_type<char4>(484967449u))) + (reduce_add(int4(as_type<char4>(_2121)) * int4(as_type<char4>(4263912115u))) + (reduce_add(int4(as_type<char4>(_2092)) * int4(as_type<char4>(653323491u))) + (reduce_add(int4(as_type<char4>(_2063)) * int4(as_type<char4>(942156972u))) + (reduce_add(int4(as_type<char4>(_2034)) * int4(as_type<char4>(3271228176u))) + (reduce_add(int4(as_type<char4>(_2005)) * int4(as_type<char4>(451088891u))) + (-198)))))))), reduce_add(int4(as_type<char4>(_2208)) * int4(as_type<char4>(942868772u))) + (reduce_add(int4(as_type<char4>(_2179)) * int4(as_type<char4>(183244547u))) + (reduce_add(int4(as_type<char4>(_2150)) * int4(as_type<char4>(163320521u))) + (reduce_add(int4(as_type<char4>(_2121)) * int4(as_type<char4>(3905610457u))) + (reduce_add(int4(as_type<char4>(_2092)) * int4(as_type<char4>(405133595u))) + (reduce_add(int4(as_type<char4>(_2063)) * int4(as_type<char4>(772599039u))) + (reduce_add(int4(as_type<char4>(_2034)) * int4(as_type<char4>(286662637u))) + (reduce_add(int4(as_type<char4>(_2005)) * int4(as_type<char4>(136635094u))) + 213))))))), reduce_add(int4(as_type<char4>(_2208)) * int4(as_type<char4>(3320977433u))) + (reduce_add(int4(as_type<char4>(_2179)) * int4(as_type<char4>(754724434u))) + (reduce_add(int4(as_type<char4>(_2150)) * int4(as_type<char4>(3558317285u))) + (reduce_add(int4(as_type<char4>(_2121)) * int4(as_type<char4>(4213080174u))) + (reduce_add(int4(as_type<char4>(_2092)) * int4(as_type<char4>(417721860u))) + (reduce_add(int4(as_type<char4>(_2063)) * int4(as_type<char4>(4205049592u))) + (reduce_add(int4(as_type<char4>(_2034)) * int4(as_type<char4>(1765340601u))) + (reduce_add(int4(as_type<char4>(_2005)) * int4(as_type<char4>(201325858u))) + (-155)))))))), reduce_add(int4(as_type<char4>(_2208)) * int4(as_type<char4>(3323861756u))) + (reduce_add(int4(as_type<char4>(_2179)) * int4(as_type<char4>(3443324546u))) + (reduce_add(int4(as_type<char4>(_2150)) * int4(as_type<char4>(69959678u))) + (reduce_add(int4(as_type<char4>(_2121)) * int4(as_type<char4>(1697924319u))) + (reduce_add(int4(as_type<char4>(_2092)) * int4(as_type<char4>(267446202u))) + (reduce_add(int4(as_type<char4>(_2063)) * int4(as_type<char4>(3008033065u))) + (reduce_add(int4(as_type<char4>(_2034)) * int4(as_type<char4>(3740578812u))) + (reduce_add(int4(as_type<char4>(_2005)) * int4(as_type<char4>(3657169137u))) + (-65))))))))));
        int4 _2596 = int4(rint(((float4(int4(int(ScratchBuffer._m0[_2484] << 24u) >> 24, int(ScratchBuffer._m0[_2484] << 16u) >> 24, int(ScratchBuffer._m0[_2484] << 8u) >> 24, int(ScratchBuffer._m0[_2484]) >> 24)) * 0.03125) + (_2591 * 0.0009765625)) * 16.0));
        uint _2618 = (((uint(clamp(_2596.x, -128, 127)) & 255u) | ((uint(clamp(_2596.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2596.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2596.w, -128, 127)) & 255u) << 24u);
        float4 _2634 = float4(int4(reduce_add(int4(as_type<char4>(_2208)) * int4(as_type<char4>(891042054u))) + (reduce_add(int4(as_type<char4>(_2179)) * int4(as_type<char4>(3793952195u))) + (reduce_add(int4(as_type<char4>(_2150)) * int4(as_type<char4>(3790615266u))) + (reduce_add(int4(as_type<char4>(_2121)) * int4(as_type<char4>(534202609u))) + (reduce_add(int4(as_type<char4>(_2092)) * int4(as_type<char4>(266525942u))) + (reduce_add(int4(as_type<char4>(_2063)) * int4(as_type<char4>(2372199145u))) + (reduce_add(int4(as_type<char4>(_2034)) * int4(as_type<char4>(3571708164u))) + (reduce_add(int4(as_type<char4>(_2005)) * int4(as_type<char4>(737414098u))) + (-78)))))))), reduce_add(int4(as_type<char4>(_2208)) * int4(as_type<char4>(434118171u))) + (reduce_add(int4(as_type<char4>(_2179)) * int4(as_type<char4>(4230080411u))) + (reduce_add(int4(as_type<char4>(_2150)) * int4(as_type<char4>(99047883u))) + (reduce_add(int4(as_type<char4>(_2121)) * int4(as_type<char4>(866971581u))) + (reduce_add(int4(as_type<char4>(_2092)) * int4(as_type<char4>(2974961961u))) + (reduce_add(int4(as_type<char4>(_2063)) * int4(as_type<char4>(706551044u))) + (reduce_add(int4(as_type<char4>(_2034)) * int4(as_type<char4>(1105786640u))) + (reduce_add(int4(as_type<char4>(_2005)) * int4(as_type<char4>(3155953644u))) + (-116)))))))), reduce_add(int4(as_type<char4>(_2208)) * int4(as_type<char4>(4079009050u))) + (reduce_add(int4(as_type<char4>(_2179)) * int4(as_type<char4>(4020497012u))) + (reduce_add(int4(as_type<char4>(_2150)) * int4(as_type<char4>(34248449u))) + (reduce_add(int4(as_type<char4>(_2121)) * int4(as_type<char4>(2599574776u))) + (reduce_add(int4(as_type<char4>(_2092)) * int4(as_type<char4>(4030011650u))) + (reduce_add(int4(as_type<char4>(_2063)) * int4(as_type<char4>(719319863u))) + (reduce_add(int4(as_type<char4>(_2034)) * int4(as_type<char4>(2500355613u))) + (reduce_add(int4(as_type<char4>(_2005)) * int4(as_type<char4>(4094943713u))) + (-188)))))))), reduce_add(int4(as_type<char4>(_2208)) * int4(as_type<char4>(3087520245u))) + (reduce_add(int4(as_type<char4>(_2179)) * int4(as_type<char4>(3789498919u))) + (reduce_add(int4(as_type<char4>(_2150)) * int4(as_type<char4>(4064012798u))) + (reduce_add(int4(as_type<char4>(_2121)) * int4(as_type<char4>(1144867234u))) + (reduce_add(int4(as_type<char4>(_2092)) * int4(as_type<char4>(269553139u))) + (reduce_add(int4(as_type<char4>(_2063)) * int4(as_type<char4>(89005512u))) + (reduce_add(int4(as_type<char4>(_2034)) * int4(as_type<char4>(2923604417u))) + (reduce_add(int4(as_type<char4>(_2005)) * int4(as_type<char4>(3908307714u))) + 131)))))))));
        int4 _2639 = int4(rint(((float4(int4(int(ScratchBuffer._m0[_2487] << 24u) >> 24, int(ScratchBuffer._m0[_2487] << 16u) >> 24, int(ScratchBuffer._m0[_2487] << 8u) >> 24, int(ScratchBuffer._m0[_2487]) >> 24)) * 0.03125) + (_2634 * 0.0009765625)) * 16.0));
        uint _2661 = (((uint(clamp(_2639.x, -128, 127)) & 255u) | ((uint(clamp(_2639.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2639.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2639.w, -128, 127)) & 255u) << 24u);
        spvUnsafeArray<float4, 4> _1188;
        spvUnsafeArray<float3, 4> _1189;
        spvUnsafeArray<float3, 4> _1190;
        for (int _2663 = 0; _2663 < 4; _2663++)
        {
            uint2 _2673 = (_1236 * uint2(2u)) + uint2(_1099[_2663]);
            uint _2680 = (128u * uint(_1099[_2663].x)) + (256u * uint(_1099[_2663].y));
            int4 _2683;
            uint _2686;
            _2683 = int4(-114, -154, -399, -147);
            _2686 = _2680 + 64u;
            for (uint _2688 = 0u; _2688 != 16u; )
            {
                uint _2692 = _2686 >> 2u;
                int4 _2684 = _2683;
                _2684.x = reduce_add(int4(as_type<char4>(_2661)) * int4(as_type<char4>(_1093[_2692 + 3u]))) + (reduce_add(int4(as_type<char4>(_2618)) * int4(as_type<char4>(_1093[_2692 + 2u]))) + (reduce_add(int4(as_type<char4>(_2575)) * int4(as_type<char4>(_1093[_2692 + 1u]))) + (reduce_add(int4(as_type<char4>(_2532)) * int4(as_type<char4>(_1093[_2692]))) + _2683.x)));
                _2683 = _2684;
                _2686 += 16u;
                _2688 += 16u;
                continue;
            }
            int4 _2714;
            uint _2717;
            _2714 = _2683;
            _2717 = _2686;
            for (uint _2719 = 0u; _2719 != 16u; )
            {
                uint _2723 = _2717 >> 2u;
                int4 _2715 = _2714;
                _2715.y = reduce_add(int4(as_type<char4>(_2661)) * int4(as_type<char4>(_1093[_2723 + 3u]))) + (reduce_add(int4(as_type<char4>(_2618)) * int4(as_type<char4>(_1093[_2723 + 2u]))) + (reduce_add(int4(as_type<char4>(_2575)) * int4(as_type<char4>(_1093[_2723 + 1u]))) + (reduce_add(int4(as_type<char4>(_2532)) * int4(as_type<char4>(_1093[_2723]))) + _2714.y)));
                _2714 = _2715;
                _2717 += 16u;
                _2719 += 16u;
                continue;
            }
            int4 _2745;
            uint _2748;
            _2745 = _2714;
            _2748 = _2717;
            for (uint _2750 = 0u; _2750 != 16u; )
            {
                uint _2754 = _2748 >> 2u;
                int4 _2746 = _2745;
                _2746.z = reduce_add(int4(as_type<char4>(_2661)) * int4(as_type<char4>(_1093[_2754 + 3u]))) + (reduce_add(int4(as_type<char4>(_2618)) * int4(as_type<char4>(_1093[_2754 + 2u]))) + (reduce_add(int4(as_type<char4>(_2575)) * int4(as_type<char4>(_1093[_2754 + 1u]))) + (reduce_add(int4(as_type<char4>(_2532)) * int4(as_type<char4>(_1093[_2754]))) + _2745.z)));
                _2745 = _2746;
                _2748 += 16u;
                _2750 += 16u;
                continue;
            }
            int4 _2776;
            _2776 = _2745;
            for (uint _2779 = _2748, _2781 = 0u; _2781 != 16u; )
            {
                uint _2785 = _2779 >> 2u;
                int4 _2777 = _2776;
                _2777.w = reduce_add(int4(as_type<char4>(_2661)) * int4(as_type<char4>(_1093[_2785 + 3u]))) + (reduce_add(int4(as_type<char4>(_2618)) * int4(as_type<char4>(_1093[_2785 + 2u]))) + (reduce_add(int4(as_type<char4>(_2575)) * int4(as_type<char4>(_1093[_2785 + 1u]))) + (reduce_add(int4(as_type<char4>(_2532)) * int4(as_type<char4>(_1093[_2785]))) + _2776.w)));
                _2776 = _2777;
                _2779 += 16u;
                _2781 += 16u;
                continue;
            }
            _1188[_2663] = float4(1.0) / (float4(1.0) + exp(-(float4(_2776) * 0.0009765625)));
            int4 _2814;
            uint _2817;
            _2814 = int4(119, -300, -154, -92);
            _2817 = _2680;
            for (uint _2819 = 0u; _2819 != 16u; )
            {
                uint _2823 = _2817 >> 2u;
                int4 _2815 = _2814;
                _2815.x = reduce_add(int4(as_type<char4>(_2661)) * int4(as_type<char4>(_1093[_2823 + 3u]))) + (reduce_add(int4(as_type<char4>(_2618)) * int4(as_type<char4>(_1093[_2823 + 2u]))) + (reduce_add(int4(as_type<char4>(_2575)) * int4(as_type<char4>(_1093[_2823 + 1u]))) + (reduce_add(int4(as_type<char4>(_2532)) * int4(as_type<char4>(_1093[_2823]))) + _2814.x)));
                _2814 = _2815;
                _2817 += 16u;
                _2819 += 16u;
                continue;
            }
            int4 _2845;
            uint _2848;
            _2845 = _2814;
            _2848 = _2817;
            for (uint _2850 = 0u; _2850 != 16u; )
            {
                uint _2854 = _2848 >> 2u;
                int4 _2846 = _2845;
                _2846.y = reduce_add(int4(as_type<char4>(_2661)) * int4(as_type<char4>(_1093[_2854 + 3u]))) + (reduce_add(int4(as_type<char4>(_2618)) * int4(as_type<char4>(_1093[_2854 + 2u]))) + (reduce_add(int4(as_type<char4>(_2575)) * int4(as_type<char4>(_1093[_2854 + 1u]))) + (reduce_add(int4(as_type<char4>(_2532)) * int4(as_type<char4>(_1093[_2854]))) + _2845.y)));
                _2845 = _2846;
                _2848 += 16u;
                _2850 += 16u;
                continue;
            }
            int4 _2876;
            uint _2879;
            _2876 = _2845;
            _2879 = _2848;
            for (uint _2881 = 0u; _2881 != 16u; )
            {
                uint _2885 = _2879 >> 2u;
                int4 _2877 = _2876;
                _2877.z = reduce_add(int4(as_type<char4>(_2661)) * int4(as_type<char4>(_1093[_2885 + 3u]))) + (reduce_add(int4(as_type<char4>(_2618)) * int4(as_type<char4>(_1093[_2885 + 2u]))) + (reduce_add(int4(as_type<char4>(_2575)) * int4(as_type<char4>(_1093[_2885 + 1u]))) + (reduce_add(int4(as_type<char4>(_2532)) * int4(as_type<char4>(_1093[_2885]))) + _2876.z)));
                _2876 = _2877;
                _2879 += 16u;
                _2881 += 16u;
                continue;
            }
            int4 _2907;
            _2907 = _2876;
            for (uint _2910 = _2879, _2912 = 0u; _2912 != 16u; )
            {
                uint _2916 = _2910 >> 2u;
                int4 _2908 = _2907;
                _2908.w = reduce_add(int4(as_type<char4>(_2661)) * int4(as_type<char4>(_1093[_2916 + 3u]))) + (reduce_add(int4(as_type<char4>(_2618)) * int4(as_type<char4>(_1093[_2916 + 2u]))) + (reduce_add(int4(as_type<char4>(_2575)) * int4(as_type<char4>(_1093[_2916 + 1u]))) + (reduce_add(int4(as_type<char4>(_2532)) * int4(as_type<char4>(_1093[_2916]))) + _2907.w)));
                _2907 = _2908;
                _2910 += 16u;
                _2912 += 16u;
                continue;
            }
            float4 _2938 = float4(_2907) * 0.0009765625;
            float _2941 = _2938.x;
            float _2942 = exp(_2941);
            float _2944 = exp(-_2941);
            float _2952 = 2.0 / (1.0 + exp(-_2938.y));
            float _2957 = 2.0 / (1.0 + exp(-_2938.z));
            float _2958 = _2952 * _2952;
            float _2959 = _2957 * _2957;
            float _2960 = _2952 * _2957;
            float2 _2972 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + (float2(float(_2673.x), float(_2673.y)) * MLSR_Optimized_Constants.inv_scale)) + MLSR_Optimized_Constants.jitter;
            int2 _2974 = int2(rint(_2972));
            uint _2976 = uint(_2974.y);
            uint _2977 = _2976 - 1u;
            float _2979 = _2972.y;
            float _2983 = (float(_2977) - _2979) * MLSR_Optimized_Constants.scale.y;
            uint _2986 = uint(_2974.x);
            uint _2987 = _2986 - 1u;
            float _2989 = _2972.x;
            float _2993 = (float(_2987) - _2989) * MLSR_Optimized_Constants.scale.x;
            float _2995 = (_2993 * _2993) * _2958;
            float _2996 = 2.0 * ((_2942 - _2944) / (_2942 + _2944));
            float _3001 = (_2983 * _2983) * _2959;
            float _3004 = exp((-2.2634675502777099609375) * ((_2995 + ((_2996 * (_2993 * _2983)) * _2960)) + _3001));
            int2 _3015 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
            float _3025 = (float(_2986) - _2989) * MLSR_Optimized_Constants.scale.x;
            float _3027 = (_3025 * _3025) * _2958;
            float _3034 = exp((-2.2634675502777099609375) * ((_3027 + ((_2996 * (_3025 * _2983)) * _2960)) + _3001));
            uint _3046 = _2986 + 1u;
            float _3049 = (float(_3046) - _2989) * MLSR_Optimized_Constants.scale.x;
            float _3051 = (_3049 * _3049) * _2958;
            float _3058 = exp((-2.2634675502777099609375) * ((_3051 + ((_2996 * (_3049 * _2983)) * _2960)) + _3001));
            float _3072 = (float(_2976) - _2979) * MLSR_Optimized_Constants.scale.y;
            float _3078 = (_3072 * _3072) * _2959;
            float _3081 = exp((-2.2634675502777099609375) * ((_2995 + ((_2996 * (_2993 * _3072)) * _2960)) + _3078));
            float _3099 = exp((-2.2634675502777099609375) * ((_3027 + ((_2996 * (_3025 * _3072)) * _2960)) + _3078));
            float _3117 = exp((-2.2634675502777099609375) * ((_3051 + ((_2996 * (_3049 * _3072)) * _2960)) + _3078));
            uint _3129 = _2976 + 1u;
            float _3132 = (float(_3129) - _2979) * MLSR_Optimized_Constants.scale.y;
            float _3138 = (_3132 * _3132) * _2959;
            float _3141 = exp((-2.2634675502777099609375) * ((_2995 + ((_2996 * (_2993 * _3132)) * _2960)) + _3138));
            float3 _3152 = (((((((r_input_color.read(uint2(uint2(clamp(int2(uint2(_2987, _2977)), int2(0), _3015))), 0u).xyz * 1.0) * _3004) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_2986, _2977)), int2(0), _3015))), 0u).xyz * 1.0) * _3034)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_3046, _2977)), int2(0), _3015))), 0u).xyz * 1.0) * _3058)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_2987, _2976)), int2(0), _3015))), 0u).xyz * 1.0) * _3081)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_2986, _2976)), int2(0), _3015))), 0u).xyz * 1.0) * _3099)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_3046, _2976)), int2(0), _3015))), 0u).xyz * 1.0) * _3117)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_2987, _3129)), int2(0), _3015))), 0u).xyz * 1.0) * _3141);
            float _3159 = exp((-2.2634675502777099609375) * ((_3027 + ((_2996 * (_3025 * _3132)) * _2960)) + _3138));
            float _3177 = exp((-2.2634675502777099609375) * ((_3051 + ((_2996 * (_3049 * _3132)) * _2960)) + _3138));
            float _3195 = 1.0 / (1.0 + exp(-_2938.w));
            float3 _3203 = ((((_3152 + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_2986, _3129)), int2(0), _3015))), 0u).xyz * 1.0) * _3159)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_3046, _3129)), int2(0), _3015))), 0u).xyz * 1.0) * _3177)) / float3((((((((_3004 + _3034) + _3058) + _3081) + _3099) + _3117) + _3141) + _3159) + _3177)) * (1.0 - _3195)) + (float3(r_reprojected_color.read(uint2(_2673), 0u).xyz) * _3195);
            _1189[_2663] = _3203;
            _1190[_2663] = fast::clamp(_3203, float3(0.0), float3(64000.0));
        }
        uint2 _3207 = _1236 * uint2(2u);
        rw_recurrent_0.write(half4(_1188[0]), uint2((_3207 + uint2(_1099[0]))));
        rw_recurrent_0.write(half4(_1188[1]), uint2((_3207 + uint2(_1099[1]))));
        rw_recurrent_0.write(half4(_1188[2]), uint2((_3207 + uint2(_1099[2]))));
        rw_recurrent_0.write(half4(_1188[3]), uint2((_3207 + uint2(_1099[3]))));
        rw_history_color.write(_1189[0].xyzz, uint2((_3207 + uint2(_1099[0]))));
        rw_history_color.write(_1189[1].xyzz, uint2((_3207 + uint2(_1099[1]))));
        rw_history_color.write(_1189[2].xyzz, uint2((_3207 + uint2(_1099[2]))));
        rw_history_color.write(_1189[3].xyzz, uint2((_3207 + uint2(_1099[3]))));
        rw_mlsr_output_color.write(_1190[0].xyzz, uint2((_3207 + uint2(_1099[0]))));
        rw_mlsr_output_color.write(_1190[1].xyzz, uint2((_3207 + uint2(_1099[1]))));
        rw_mlsr_output_color.write(_1190[2].xyzz, uint2((_3207 + uint2(_1099[2]))));
        rw_mlsr_output_color.write(_1190[3].xyzz, uint2((_3207 + uint2(_1099[3]))));
        break;
    } while(false);
}

