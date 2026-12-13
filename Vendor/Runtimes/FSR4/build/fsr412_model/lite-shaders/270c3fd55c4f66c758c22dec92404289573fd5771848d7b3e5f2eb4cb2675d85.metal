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

constant spvUnsafeArray<uint, 576> _1098 = spvUnsafeArray<uint, 576>({ 168558335u, 420744453u, 4128176897u, 50528016u, 4212263412u, 4043764986u, 4227399165u, 4278385927u, 4193847802u, 3489205507u, 4043111157u, 4009496071u, 4227465207u, 49740278u, 4228511226u, 4210822148u, 4194965501u, 4009621502u, 16450307u, 4060612617u, 4077066512u, 420931845u, 4245418748u, 4278842089u, 268893189u, 469697794u, 117645332u, 32566028u, 4211409413u, 4160295425u, 4195023619u, 4177854735u, 4278985479u, 554886171u, 3993765348u, 4244298712u, 33757955u, 134481666u, 4227270409u, 50395133u, 4143117072u, 3371700996u, 4144036596u, 117965576u, 4227727609u, 4161215492u, 4210881024u, 3941989133u, 4261474311u, 520161270u, 395541u, 234557197u, 66319622u, 320801292u, 101317630u, 33033987u, 3974298383u, 3203732221u, 4210030582u, 419110384u, 185338366u, 201980432u, 4127852798u, 4127325958u, 4177329907u, 4211345913u, 284559868u, 4210947058u, 3960279540u, 3875720191u, 3908753406u, 4093419030u, 4143577849u, 537191412u, 419039231u, 4159887591u, 34151179u, 454223622u, 4061855999u, 16838655u, 218566156u, 16647424u, 117970440u, 151136261u, 14996754u, 3973189628u, 4293263861u, 268186890u, 69017338u, 251397109u, 352187160u, 4177462807u, 4278917378u, 386136828u, 167906055u, 4161076215u, 4074757095u, 3386119916u, 13957869u, 334969359u, 51651841u, 1006563065u, 4111466771u, 3843095821u, 4176336123u, 4009490940u, 4243324653u, 269022721u, 185073672u, 184821257u, 4178115058u, 4194176775u, 4246270472u, 535883272u, 3759459828u, 3843218987u, 286588394u, 1157039872u, 417799666u, 3892453916u, 3926055941u, 4278254069u, 4243523062u, 4261999865u, 184349154u, 3940548081u, 551226362u, 3958969868u, 118096649u, 369758214u, 68092165u, 268960002u, 4179170032u, 4045403113u, 4211080720u, 4210882810u, 34156530u, 453436914u, 118298903u, 4059826437u, 4076927990u, 217510393u, 4144234484u, 4244764420u, 4228194818u, 3790663420u, 16390413u, 67569661u, 202252284u, 335539725u, 118100733u, 168626677u, 167504915u, 4026208014u, 49219069u, 4176540414u, 4194303231u, 250544123u, 133891082u, 4177788162u, 3825209377u, 3724872989u, 3724081368u, 50190569u, 4294241029u, 100532222u, 4144035580u, 134083317u, 84216325u, 3942120959u, 50468362u, 84999434u, 4277466366u, 201722872u, 50394884u, 33230588u, 17751785u, 235211256u, 49871099u, 4244634384u, 66319360u, 67696654u, 134087173u, 351146237u, 66980089u, 151320322u, 4262394622u, 16716806u, 335808258u, 302384140u, 34279166u, 4093187589u, 4228845573u, 587859721u, 4245489178u, 4009948696u, 99479543u, 3809474805u, 351479815u, 65745126u, 116723184u, 151518211u, 4060154606u, 32573450u, 4192853007u, 283697660u, 84999934u, 133821920u, 50463470u, 4125749247u, 4261742834u, 134805243u, 68035827u, 285739773u, 4143580671u, 4278781727u, 4196473078u, 3371438095u, 4160870126u, 4094224674u, 4210556945u, 4159964660u, 418190347u, 100537058u, 4111602445u, 823127543u, 133626395u, 3740666633u, 167249135u, 4043044607u, 14681834u, 1573854u, 167637756u, 235074805u, 81928182u, 252377082u, 66188519u, 99621121u, 217710070u, 4092659462u, 4261873645u, 3841470706u, 16061182u, 150287888u, 100317964u, 789109744u, 819726548u, 119411133u, 4110008626u, 302964462u, 4142987252u, 454095815u, 845839u, 4277137911u, 134344452u, 3892770568u, 3842372653u, 3235896085u, 4260073409u, 3560153824u, 3299271140u, 2361421057u, 654334729u, 3079718408u, 892334859u, 4007725586u, 4010335199u, 657942036u, 3772832270u, 2150309124u, 4076796699u, 3888367358u, 4212985118u, 4113752830u, 3708989417u, 119968779u, 4087709910u, 3002935222u, 382486293u, 920794323u, 347299098u, 2877946904u, 2127292862u, 3766573785u, 469557455u, 794567149u, 81134320u, 437856012u, 3994355403u, 165064897u, 211677991u, 3794137437u, 2370291694u, 3627074557u, 3122257402u, 3813183972u, 3640397006u, 3287485668u, 3937805085u, 3504738309u, 2952333780u, 3792372693u, 1288839486u, 2931348008u, 3574257439u, 506184154u, 3691624493u, 4159671646u, 3883057839u, 571897809u, 4120498602u, 3396157723u, 549730102u, 1806891588u, 1338572577u, 801242597u, 4027812224u, 4246669815u, 3891535774u, 488776086u, 252708097u, 453057028u, 336266501u, 595460u, 550574590u, 2919105044u, 620896781u, 79571197u, 437381380u, 3943833339u, 33677515u, 3960936712u, 15592701u, 116977657u, 4228384503u, 49743360u, 4261417222u, 4044487415u, 4044029432u, 184940022u, 4227999763u, 404625663u, 4230874112u, 3842113797u, 4211471087u, 4090027525u, 533136911u, 217909509u, 4060148487u, 4075821047u, 4277733116u, 4212459269u, 4075426826u, 1707726858u, 67054108u, 552543467u, 4109042389u, 4242074368u, 4040750841u, 4026064891u, 185466364u, 596728u, 33817313u, 3927504657u, 4060016900u, 3993316084u, 4293846772u, 3975806980u, 48893441u, 3372948477u, 637338617u, 4173597184u, 3942776320u, 151716097u, 4259901945u, 4026200844u, 53342463u, 420811759u, 4227785447u, 3743021072u, 538052094u, 468647681u, 587405065u, 3875943689u, 84473352u, 638519805u, 201457667u, 134873857u, 4093838595u, 4144226558u, 4210360337u, 4077122311u, 4109956615u, 4193708289u, 4043503600u, 34075894u, 4193978093u, 367980543u, 51382534u, 4143450118u, 17306605u, 3925932793u, 100668159u, 4076733712u, 4194502645u, 151714566u, 4143972071u, 4177852416u, 33879827u, 4010674179u, 4143578367u, 133424133u, 4076802312u, 16186371u, 4278454287u, 4261475582u, 4144832508u, 687661831u, 4278457862u, 4227199737u, 16321285u, 4144236038u, 4160355578u, 4143704064u, 16778502u, 4210819332u, 151195139u, 4144431378u, 66713603u, 285481979u, 101118461u, 4126804226u, 4228058128u, 3942522120u, 4144103942u, 16448264u, 4076867582u, 538049555u, 67108869u, 4143708163u, 4127004159u, 4110415114u, 4077911293u, 16848381u, 117638141u, 4278386174u, 4262268690u, 66328838u, 4094953981u, 301864957u, 284489458u, 4212456176u, 4197053173u, 304535542u, 3724338403u, 137880813u, 3690917619u, 1039387642u, 3908364056u, 4227850784u, 251262979u, 4094099459u, 4212719860u, 50269697u, 184163586u, 3859219455u, 134814491u, 4192409368u, 49227027u, 4244180990u, 336474658u, 3924494851u, 3857710339u, 114359806u, 483856427u, 47970841u, 3993896207u, 118424572u, 3708418808u, 52678654u, 101053178u, 3942718704u, 4276212386u, 185922015u, 4109698803u, 1038410234u, 4210426395u, 3960268816u, 101579253u, 117574907u, 49872363u, 4263375122u, 1182736u, 185473288u, 386137095u, 3791854076u, 4228639003u, 419361795u, 4062575617u, 286061815u, 4094756868u, 554700286u, 216403966u, 4228255244u, 4194762752u, 167184636u, 234945791u, 4261287437u, 284687627u, 3036551939u, 268957925u, 4143577860u, 117110796u, 201394695u, 302119695u, 4294184706u, 3910539252u, 3942771707u, 4142530572u, 3892570894u, 3959621112u, 66973951u, 4126602734u, 4093251321u, 4210556660u, 335476222u, 4111202807u, 4110027522u, 4261549048u, 3840994807u, 66919421u, 17235974u, 201134834u, 251786999u, 134613508u, 50141441u, 980254u, 118162437u, 4193847814u, 167898619u, 3909290510u, 150405373u, 4177001222u, 4262129401u, 3875605007u, 98688776u, 4209444122u, 4192465912u, 16515079u, 66325498u, 15726328u, 4227722230u, 66711556u, 3975740667u, 251398391u, 4228255242u, 4227730686u, 67640581u, 33093624u, 4059368439u, 151383563u, 4246214663u, 4146131958u, 68221705u, 4144037645u, 538642437u, 4227594752u, 117375991u, 66973684u, 101380614u, 117433073u, 4143786490u, 194567u, 4210683656u, 167578393u, 4059042568u });
constant spvUnsafeArray<uint, 128> _1099 = spvUnsafeArray<uint, 128>({ 4026989042u, 452722946u, 68296957u, 151190779u, 4110677997u, 538571517u, 3993105147u, 4176676096u, 234880512u, 536089092u, 4077647332u, 4127332345u, 516763657u, 266204428u, 1221789696u, 4157733649u, 4210623488u, 4026992902u, 233827562u, 67433962u, 33488397u, 4245289973u, 168753661u, 4194897407u, 4210948339u, 251263743u, 83884304u, 4245029374u, 83755263u, 4127788049u, 118422527u, 4027056901u, 3976526064u, 486343427u, 34742778u, 184548089u, 4277537011u, 504952580u, 4144626947u, 49484016u, 301533187u, 569513736u, 4178443750u, 4211219439u, 183055367u, 417845772u, 568846586u, 3958947349u, 16912913u, 3976599041u, 68350702u, 201459455u, 4294768908u, 34142454u, 202046719u, 4178119158u, 83690743u, 234619644u, 17561359u, 395790u, 33488896u, 4194831884u, 50791420u, 4077127427u, 4026858225u, 519766276u, 18162426u, 218234614u, 3976066804u, 471791612u, 4143969795u, 4092393982u, 16055817u, 452467971u, 4178180590u, 4059497207u, 820248331u, 871687953u, 620100084u, 386136072u, 4227594494u, 3909752573u, 4076010456u, 17170181u, 4294901267u, 4228578296u, 202504191u, 4178054649u, 4227791342u, 117440768u, 150796811u, 4177984510u, 4278122496u, 4227991051u, 4194699003u, 4194501889u, 4026857970u, 452657666u, 85206013u, 167836665u, 4142859253u, 320469251u, 4127718408u, 4209770992u, 65929481u, 351672837u, 4178311922u, 4109960175u, 520101912u, 1393089289u, 351593721u, 287167513u, 4227137274u, 4059957247u, 4192529380u, 201651453u, 4244437264u, 17365497u, 235797758u, 4161276912u, 83756787u, 117574397u, 84539657u, 4245030157u, 4177196030u, 4261346574u, 66780159u, 4144430583u });
constant spvUnsafeArray<int2, 4> _1105 = spvUnsafeArray<int2, 4>({ int2(0), int2(1, 0), int2(0, 1), int2(1) });

kernel void fsr4_model_v07_fp8_no_scale_postpass(const device type_RWByteAddressBuffer& ScratchBuffer [[buffer(0)]], constant type_MLSR_Optimized_Constants& MLSR_Optimized_Constants [[buffer(1)]], texture2d<float> r_input_color [[texture(0)]], texture2d<float> r_input_exposure [[texture(1)]], texture2d<half> r_reprojected_color [[texture(2)]], texture2d<float, access::write> rw_history_color [[texture(3)]], texture2d<float, access::write> rw_mlsr_output_color [[texture(4)]], texture2d<half, access::write> rw_recurrent_0 [[texture(5)]], texture2d<float, access::write> rw_auto_exposure_texture [[texture(6)]], uint3 gl_GlobalInvocationID [[thread_position_in_grid]], uint3 gl_WorkGroupID [[threadgroup_position_in_grid]], uint3 gl_LocalInvocationID [[thread_position_in_threadgroup]])
{
    do
    {
        if (all(gl_GlobalInvocationID.xy == uint2(0u)))
        {
            float _1218;
            if (r_input_exposure.read(uint2(uint2(0u)), 0u).x == 0.0)
            {
                _1218 = 1.0;
            }
            else
            {
                _1218 = r_input_exposure.read(uint2(uint2(0u)), 0u).x;
            }
            rw_auto_exposure_texture.write(float4(_1218), uint2(uint2(1u, 0u)));
        }
        uint2 _1228 = uint2(int2(int(MLSR_Optimized_Constants.width), int(MLSR_Optimized_Constants.height)) / int2(2));
        uint _1231 = gl_LocalInvocationID.x >> 2u;
        uint2 _1244 = uint2(((_1231 % 8u) << 1u) | (gl_LocalInvocationID.x & 1u), ((_1231 / 8u) << 1u) | ((gl_LocalInvocationID.x & 3u) >> 1u)) + (gl_WorkGroupID.xy * uint2(16u));
        if (any(_1244 >= _1228))
        {
            break;
        }
        int4 _1253 = int4(int(_1244.x), int(_1244.y), 0, 0);
        int4 _1254 = _1253 - int4(1, 1, 0, 0);
        spvUnsafeArray<int, 16> _1191;
        _1191[0u] = 12;
        _1191[1u] = -562;
        _1191[2u] = -410;
        _1191[3u] = 231;
        _1191[4u] = -757;
        _1191[5u] = 66;
        _1191[6u] = 685;
        _1191[7u] = -89;
        _1191[8u] = 305;
        _1191[9u] = 1062;
        _1191[10u] = 514;
        _1191[11u] = -1024;
        _1191[12u] = -225;
        _1191[13u] = -234;
        _1191[14u] = -377;
        _1191[15u] = -271;
        int2 _1271 = _1254.xy;
        bool _1280;
        if (all(_1271 >= int2(0)))
        {
            _1280 = all((uint2(_1271) + uint2(2u)) < _1228);
        }
        else
        {
            _1280 = false;
        }
        if (_1280)
        {
            uint _1285;
            _1285 = 0u;
            spvUnsafeArray<spvUnsafeArray<uint, 4>, 9> _1192;
            for (; _1285 < 3u; _1285++)
            {
                uint _1292;
                _1292 = 0u;
                for (; _1292 < 3u; _1292++)
                {
                    uint _1299 = (_1285 * 3u) + _1292;
                    for (uint _1301 = 0u, _1304 = 0u; _1304 != 16u; )
                    {
                        uint4 _1314 = uint4(_1254 + int4(int(_1292), int(_1285), int(_1304), 0)) + uint4(1u, 1u, 0u, 0u);
                        uint _1326 = (((((16u * _1314.x) + (61472u * _1314.y)) + _1314.z) + (132902464u * _1314.w)) + 265804928u) >> 2u;
                        _1192[_1299][_1301] = ScratchBuffer._m0[_1326];
                        _1192[_1299][_1301 + 1u] = ScratchBuffer._m0[_1326 + 1u];
                        _1192[_1299][_1301 + 2u] = ScratchBuffer._m0[_1326 + 2u];
                        _1192[_1299][_1301 + 3u] = ScratchBuffer._m0[_1326 + 3u];
                        _1301 += 4u;
                        _1304 += 16u;
                        continue;
                    }
                }
            }
            uint _1346;
            _1346 = 0u;
            for (; _1346 < 3u; _1346++)
            {
                uint _1353;
                _1353 = 0u;
                for (; _1353 < 3u; _1353++)
                {
                    uint _1360 = (_1346 * 3u) + _1353;
                    uint _1362;
                    _1362 = 0u;
                    for (; _1362 != 16u; _1362++)
                    {
                        for (uint _1369 = 0u, _1372 = 0u; _1372 != 16u; )
                        {
                            uint _1382 = ((((256u * _1353) + (768u * _1346)) + _1372) + (16u * _1362)) >> 2u;
                            _1191[_1362] = reduce_add(int4(as_type<char4>(_1192[_1360][_1369])) * int4(as_type<char4>(_1098[_1382]))) + _1191[_1362];
                            _1191[_1362] = reduce_add(int4(as_type<char4>(_1192[_1360][_1369 + 1u])) * int4(as_type<char4>(_1098[_1382 + 1u]))) + _1191[_1362];
                            _1191[_1362] = reduce_add(int4(as_type<char4>(_1192[_1360][_1369 + 2u])) * int4(as_type<char4>(_1098[_1382 + 2u]))) + _1191[_1362];
                            _1191[_1362] = reduce_add(int4(as_type<char4>(_1192[_1360][_1369 + 3u])) * int4(as_type<char4>(_1098[_1382 + 3u]))) + _1191[_1362];
                            _1369 += 4u;
                            _1372 += 16u;
                            continue;
                        }
                    }
                }
            }
        }
        else
        {
            uint _1419;
            _1419 = 0u;
            spvUnsafeArray<uint, 4> _1193;
            for (; _1419 < 3u; _1419++)
            {
                uint _1426;
                _1426 = 0u;
                for (; _1426 < 3u; _1426++)
                {
                    int _1432 = int(_1426);
                    int _1433 = int(_1419);
                    int4 _1435 = _1254 + int4(_1432, _1433, 0, 0);
                    bool2 _1439 = bool2((_1435 >= int4(0)).xy);
                    bool2 _1444 = uint2(int2(_1435.xy)) < _1228;
                    if (!all(bool2(_1439.x && _1444.x, _1439.y && _1444.y)))
                    {
                        continue;
                    }
                    for (uint _1451 = 0u, _1454 = 0u; _1454 != 16u; )
                    {
                        uint4 _1462 = uint4(_1254 + int4(_1432, _1433, int(_1454), 0)) + uint4(1u, 1u, 0u, 0u);
                        uint _1474 = (((((16u * _1462.x) + (61472u * _1462.y)) + _1462.z) + (132902464u * _1462.w)) + 265804928u) >> 2u;
                        _1193[_1451] = ScratchBuffer._m0[_1474];
                        _1193[_1451 + 1u] = ScratchBuffer._m0[_1474 + 1u];
                        _1193[_1451 + 2u] = ScratchBuffer._m0[_1474 + 2u];
                        _1193[_1451 + 3u] = ScratchBuffer._m0[_1474 + 3u];
                        _1451 += 4u;
                        _1454 += 16u;
                        continue;
                    }
                    uint _1494;
                    _1494 = 0u;
                    for (; _1494 != 16u; _1494++)
                    {
                        for (uint _1501 = 0u, _1504 = 0u; _1504 != 16u; )
                        {
                            uint _1514 = ((((256u * _1426) + (768u * _1419)) + _1504) + (16u * _1494)) >> 2u;
                            _1191[_1494] = reduce_add(int4(as_type<char4>(_1193[_1501])) * int4(as_type<char4>(_1098[_1514]))) + _1191[_1494];
                            _1191[_1494] = reduce_add(int4(as_type<char4>(_1193[_1501 + 1u])) * int4(as_type<char4>(_1098[_1514 + 1u]))) + _1191[_1494];
                            _1191[_1494] = reduce_add(int4(as_type<char4>(_1193[_1501 + 2u])) * int4(as_type<char4>(_1098[_1514 + 2u]))) + _1191[_1494];
                            _1191[_1494] = reduce_add(int4(as_type<char4>(_1193[_1501 + 3u])) * int4(as_type<char4>(_1098[_1514 + 3u]))) + _1191[_1494];
                            _1501 += 4u;
                            _1504 += 16u;
                            continue;
                        }
                    }
                }
            }
        }
        spvUnsafeArray<uint, 4> _1194;
        for (uint _1551 = 0u; _1551 != 16u; )
        {
            int4 _1567 = int4(_1191[_1551], _1191[_1551 + 1u], _1191[_1551 + 2u], _1191[_1551 + 3u]);
            int4 _1572 = ((_1567 + int4(127)) + ((_1567 >> int4(8)) & int4(1))) >> int4(8);
            _1194[_1551 / 4u] = (((uint(clamp(_1572.x, -128, 127)) & 255u) | ((uint(clamp(_1572.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1572.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1572.w, -128, 127)) & 255u) << 24u);
            _1551 += 4u;
            continue;
        }
        int4 _1986 = max(int4(reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(538581545u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(886701304u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(3756852697u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(3438542389u))) + 251))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(1009317871u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(4293543162u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(3876836836u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(4240319931u))) + 1308))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(136377610u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(3372417559u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(704253743u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(285150937u))) + 246))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(1108013606u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(1310145009u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(3893291829u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(2091841814u))) + 78)))), int4(0));
        int4 _1991 = ((_1986 + int4(127)) + ((_1986 >> int4(8)) & int4(1))) >> int4(8);
        uint _2013 = (((uint(clamp(_1991.x, -128, 127)) & 255u) | ((uint(clamp(_1991.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1991.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1991.w, -128, 127)) & 255u) << 24u);
        int4 _2015 = max(int4(reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(3327519418u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(3602768106u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(3812183253u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(2149562307u))) + 70))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(356877948u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(2864261013u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(1674569422u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(4096202630u))) + (-1971)))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(73845415u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(62440667u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(3007970086u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(3454570477u))) + 826))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(2517043482u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(3604537904u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(3538321468u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(2774909236u))) + 82)))), int4(0));
        int4 _2020 = ((_2015 + int4(127)) + ((_2015 >> int4(8)) & int4(1))) >> int4(8);
        uint _2042 = (((uint(clamp(_2020.x, -128, 127)) & 255u) | ((uint(clamp(_2020.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2020.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2020.w, -128, 127)) & 255u) << 24u);
        int4 _2044 = max(int4(reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(486474256u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(3924376269u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(3961138659u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(608110419u))) + 358))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(4093556469u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(3170375641u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(4005426966u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(871500501u))) + 100))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(2132015779u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(3570788325u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(890535917u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(3322271051u))) + 117))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(2047931883u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(3738163441u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(3725875957u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(3708091970u))) + 67)))), int4(0));
        int4 _2049 = ((_2044 + int4(127)) + ((_2044 >> int4(8)) & int4(1))) >> int4(8);
        uint _2071 = (((uint(clamp(_2049.x, -128, 127)) & 255u) | ((uint(clamp(_2049.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2049.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2049.w, -128, 127)) & 255u) << 24u);
        int4 _2073 = max(int4(reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(3979214620u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(15408163u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(454758178u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(285274184u))) + (-259)))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(2870790911u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(874964793u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(149154249u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(64300529u))) + (-7)))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(318440958u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(1076181761u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(1055851050u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(984289827u))) + 28))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(3004152594u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(656264728u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(3506292935u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(1122127651u))) + 441)))), int4(0));
        int4 _2078 = ((_2073 + int4(127)) + ((_2073 >> int4(8)) & int4(1))) >> int4(8);
        uint _2100 = (((uint(clamp(_2078.x, -128, 127)) & 255u) | ((uint(clamp(_2078.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2078.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2078.w, -128, 127)) & 255u) << 24u);
        int4 _2102 = max(int4(reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(1812663979u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(3874999049u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(788291821u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(3035216099u))) + 151))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(3190225184u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(3771201828u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(2262599022u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(3174222194u))) + 197))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(3069444894u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(3824418332u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(956812473u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(4250192363u))) + 200))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(3821531579u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(4241593509u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(3957114625u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(1338832037u))) + 1211)))), int4(0));
        int4 _2107 = ((_2102 + int4(127)) + ((_2102 >> int4(8)) & int4(1))) >> int4(8);
        uint _2129 = (((uint(clamp(_2107.x, -128, 127)) & 255u) | ((uint(clamp(_2107.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2107.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2107.w, -128, 127)) & 255u) << 24u);
        int4 _2131 = max(int4(reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(4243384514u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(738264573u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(686095582u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(3542357510u))) + 888))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(1521827110u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(3808320277u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(4034976322u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(2537147406u))) + (-27)))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(151068683u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(659029545u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(4095878113u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(3911914470u))) + 40))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(3974163211u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(3922922262u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(4144572169u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(218691823u))) + 219)))), int4(0));
        int4 _2136 = ((_2131 + int4(127)) + ((_2131 >> int4(8)) & int4(1))) >> int4(8);
        uint _2158 = (((uint(clamp(_2136.x, -128, 127)) & 255u) | ((uint(clamp(_2136.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2136.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2136.w, -128, 127)) & 255u) << 24u);
        int4 _2160 = max(int4(reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(1972255763u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(3636557050u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(159624539u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(3712801629u))) + (-3)))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(2953201095u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(3539870207u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(133958635u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(115672546u))) + 520))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(1285621727u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(146146778u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(200650058u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(1009856092u))) + (-160)))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(3423985649u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(4075818496u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(420085291u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(3940549405u))) + (-23))))), int4(0));
        int4 _2165 = ((_2160 + int4(127)) + ((_2160 >> int4(8)) & int4(1))) >> int4(8);
        uint _2187 = (((uint(clamp(_2165.x, -128, 127)) & 255u) | ((uint(clamp(_2165.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2165.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2165.w, -128, 127)) & 255u) << 24u);
        int4 _2189 = max(int4(reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(505161986u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(571663604u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(486788591u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(217251101u))) + (-251)))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(453120512u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(4092069641u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(200073971u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(1307838507u))) + 66))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(4210816534u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(3527476209u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(588776169u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(4007721775u))) + 742))), reduce_add(int4(as_type<char4>(_1194[3])) * int4(as_type<char4>(4278130938u))) + (reduce_add(int4(as_type<char4>(_1194[2])) * int4(as_type<char4>(351344396u))) + (reduce_add(int4(as_type<char4>(_1194[1])) * int4(as_type<char4>(1438904u))) + (reduce_add(int4(as_type<char4>(_1194[0])) * int4(as_type<char4>(4245353253u))) + 436)))), int4(0));
        int4 _2194 = ((_2189 + int4(127)) + ((_2189 >> int4(8)) & int4(1))) >> int4(8);
        uint _2216 = (((uint(clamp(_2194.x, -128, 127)) & 255u) | ((uint(clamp(_2194.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2194.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2194.w, -128, 127)) & 255u) << 24u);
        uint4 _2474 = uint4(_1253) + uint4(1u, 1u, 0u, 0u);
        uint _2486 = (((((16u * _2474.x) + (61472u * _2474.y)) + _2474.z) + (132902464u * _2474.w)) + 265804928u) >> 2u;
        uint _2489 = _2486 + 1u;
        uint _2492 = _2486 + 2u;
        uint _2495 = _2486 + 3u;
        float4 _2513 = float4(int4(reduce_add(int4(as_type<char4>(_2216)) * int4(as_type<char4>(33759016u))) + (reduce_add(int4(as_type<char4>(_2187)) * int4(as_type<char4>(3856594695u))) + (reduce_add(int4(as_type<char4>(_2158)) * int4(as_type<char4>(3674149410u))) + (reduce_add(int4(as_type<char4>(_2129)) * int4(as_type<char4>(3909254076u))) + (reduce_add(int4(as_type<char4>(_2100)) * int4(as_type<char4>(264827635u))) + (reduce_add(int4(as_type<char4>(_2071)) * int4(as_type<char4>(3346006199u))) + (reduce_add(int4(as_type<char4>(_2042)) * int4(as_type<char4>(2161968151u))) + (reduce_add(int4(as_type<char4>(_2013)) * int4(as_type<char4>(1579357662u))) + (-11)))))))), reduce_add(int4(as_type<char4>(_2216)) * int4(as_type<char4>(419502127u))) + (reduce_add(int4(as_type<char4>(_2187)) * int4(as_type<char4>(3707693534u))) + (reduce_add(int4(as_type<char4>(_2158)) * int4(as_type<char4>(47590376u))) + (reduce_add(int4(as_type<char4>(_2129)) * int4(as_type<char4>(2515331379u))) + (reduce_add(int4(as_type<char4>(_2100)) * int4(as_type<char4>(22214920u))) + (reduce_add(int4(as_type<char4>(_2071)) * int4(as_type<char4>(1786826809u))) + (reduce_add(int4(as_type<char4>(_2042)) * int4(as_type<char4>(282753610u))) + (reduce_add(int4(as_type<char4>(_2013)) * int4(as_type<char4>(3289909211u))) + 36))))))), reduce_add(int4(as_type<char4>(_2216)) * int4(as_type<char4>(3175093755u))) + (reduce_add(int4(as_type<char4>(_2187)) * int4(as_type<char4>(458469595u))) + (reduce_add(int4(as_type<char4>(_2158)) * int4(as_type<char4>(320666086u))) + (reduce_add(int4(as_type<char4>(_2129)) * int4(as_type<char4>(237731096u))) + (reduce_add(int4(as_type<char4>(_2100)) * int4(as_type<char4>(3258469053u))) + (reduce_add(int4(as_type<char4>(_2071)) * int4(as_type<char4>(2469869568u))) + (reduce_add(int4(as_type<char4>(_2042)) * int4(as_type<char4>(3249272143u))) + (reduce_add(int4(as_type<char4>(_2013)) * int4(as_type<char4>(2246591768u))) + 210))))))), reduce_add(int4(as_type<char4>(_2216)) * int4(as_type<char4>(252633830u))) + (reduce_add(int4(as_type<char4>(_2187)) * int4(as_type<char4>(485893440u))) + (reduce_add(int4(as_type<char4>(_2158)) * int4(as_type<char4>(234474277u))) + (reduce_add(int4(as_type<char4>(_2129)) * int4(as_type<char4>(491251218u))) + (reduce_add(int4(as_type<char4>(_2100)) * int4(as_type<char4>(3692245455u))) + (reduce_add(int4(as_type<char4>(_2071)) * int4(as_type<char4>(1120468241u))) + (reduce_add(int4(as_type<char4>(_2042)) * int4(as_type<char4>(3950100865u))) + (reduce_add(int4(as_type<char4>(_2013)) * int4(as_type<char4>(4190837023u))) + 202)))))))));
        int4 _2518 = int4(rint(((float4(int4(int(ScratchBuffer._m0[_2486] << 24u) >> 24, int(ScratchBuffer._m0[_2486] << 16u) >> 24, int(ScratchBuffer._m0[_2486] << 8u) >> 24, int(ScratchBuffer._m0[_2486]) >> 24)) * 0.03125) + (_2513 * 0.0009765625)) * 16.0));
        uint _2540 = (((uint(clamp(_2518.x, -128, 127)) & 255u) | ((uint(clamp(_2518.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2518.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2518.w, -128, 127)) & 255u) << 24u);
        float4 _2556 = float4(int4(reduce_add(int4(as_type<char4>(_2216)) * int4(as_type<char4>(688918234u))) + (reduce_add(int4(as_type<char4>(_2187)) * int4(as_type<char4>(3977966286u))) + (reduce_add(int4(as_type<char4>(_2158)) * int4(as_type<char4>(340277744u))) + (reduce_add(int4(as_type<char4>(_2129)) * int4(as_type<char4>(471100934u))) + (reduce_add(int4(as_type<char4>(_2100)) * int4(as_type<char4>(4044624334u))) + (reduce_add(int4(as_type<char4>(_2071)) * int4(as_type<char4>(300993789u))) + (reduce_add(int4(as_type<char4>(_2042)) * int4(as_type<char4>(2786520040u))) + (reduce_add(int4(as_type<char4>(_2013)) * int4(as_type<char4>(3688830933u))) + (-13)))))))), reduce_add(int4(as_type<char4>(_2216)) * int4(as_type<char4>(468169481u))) + (reduce_add(int4(as_type<char4>(_2187)) * int4(as_type<char4>(701553169u))) + (reduce_add(int4(as_type<char4>(_2158)) * int4(as_type<char4>(689116222u))) + (reduce_add(int4(as_type<char4>(_2129)) * int4(as_type<char4>(289816205u))) + (reduce_add(int4(as_type<char4>(_2100)) * int4(as_type<char4>(347010801u))) + (reduce_add(int4(as_type<char4>(_2071)) * int4(as_type<char4>(3531427030u))) + (reduce_add(int4(as_type<char4>(_2042)) * int4(as_type<char4>(2950814750u))) + (reduce_add(int4(as_type<char4>(_2013)) * int4(as_type<char4>(1275920594u))) + (-2)))))))), reduce_add(int4(as_type<char4>(_2216)) * int4(as_type<char4>(114426414u))) + (reduce_add(int4(as_type<char4>(_2187)) * int4(as_type<char4>(14494244u))) + (reduce_add(int4(as_type<char4>(_2158)) * int4(as_type<char4>(4195938564u))) + (reduce_add(int4(as_type<char4>(_2129)) * int4(as_type<char4>(4229719703u))) + (reduce_add(int4(as_type<char4>(_2100)) * int4(as_type<char4>(451205366u))) + (reduce_add(int4(as_type<char4>(_2071)) * int4(as_type<char4>(1261377784u))) + (reduce_add(int4(as_type<char4>(_2042)) * int4(as_type<char4>(2398087965u))) + (reduce_add(int4(as_type<char4>(_2013)) * int4(as_type<char4>(4146264524u))) + (-65)))))))), reduce_add(int4(as_type<char4>(_2216)) * int4(as_type<char4>(1139480554u))) + (reduce_add(int4(as_type<char4>(_2187)) * int4(as_type<char4>(3960535774u))) + (reduce_add(int4(as_type<char4>(_2158)) * int4(as_type<char4>(202251531u))) + (reduce_add(int4(as_type<char4>(_2129)) * int4(as_type<char4>(3911024606u))) + (reduce_add(int4(as_type<char4>(_2100)) * int4(as_type<char4>(3855885293u))) + (reduce_add(int4(as_type<char4>(_2071)) * int4(as_type<char4>(3995597045u))) + (reduce_add(int4(as_type<char4>(_2042)) * int4(as_type<char4>(2162360854u))) + (reduce_add(int4(as_type<char4>(_2013)) * int4(as_type<char4>(905111019u))) + (-164))))))))));
        int4 _2561 = int4(rint(((float4(int4(int(ScratchBuffer._m0[_2489] << 24u) >> 24, int(ScratchBuffer._m0[_2489] << 16u) >> 24, int(ScratchBuffer._m0[_2489] << 8u) >> 24, int(ScratchBuffer._m0[_2489]) >> 24)) * 0.03125) + (_2556 * 0.0009765625)) * 16.0));
        uint _2583 = (((uint(clamp(_2561.x, -128, 127)) & 255u) | ((uint(clamp(_2561.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2561.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2561.w, -128, 127)) & 255u) << 24u);
        float4 _2599 = float4(int4(reduce_add(int4(as_type<char4>(_2216)) * int4(as_type<char4>(722388991u))) + (reduce_add(int4(as_type<char4>(_2187)) * int4(as_type<char4>(566817828u))) + (reduce_add(int4(as_type<char4>(_2158)) * int4(as_type<char4>(484967449u))) + (reduce_add(int4(as_type<char4>(_2129)) * int4(as_type<char4>(4263912115u))) + (reduce_add(int4(as_type<char4>(_2100)) * int4(as_type<char4>(653323491u))) + (reduce_add(int4(as_type<char4>(_2071)) * int4(as_type<char4>(942156972u))) + (reduce_add(int4(as_type<char4>(_2042)) * int4(as_type<char4>(3271228176u))) + (reduce_add(int4(as_type<char4>(_2013)) * int4(as_type<char4>(451088891u))) + (-198)))))))), reduce_add(int4(as_type<char4>(_2216)) * int4(as_type<char4>(942868772u))) + (reduce_add(int4(as_type<char4>(_2187)) * int4(as_type<char4>(183244547u))) + (reduce_add(int4(as_type<char4>(_2158)) * int4(as_type<char4>(163320521u))) + (reduce_add(int4(as_type<char4>(_2129)) * int4(as_type<char4>(3905610457u))) + (reduce_add(int4(as_type<char4>(_2100)) * int4(as_type<char4>(405133595u))) + (reduce_add(int4(as_type<char4>(_2071)) * int4(as_type<char4>(772599039u))) + (reduce_add(int4(as_type<char4>(_2042)) * int4(as_type<char4>(286662637u))) + (reduce_add(int4(as_type<char4>(_2013)) * int4(as_type<char4>(136635094u))) + 213))))))), reduce_add(int4(as_type<char4>(_2216)) * int4(as_type<char4>(3320977433u))) + (reduce_add(int4(as_type<char4>(_2187)) * int4(as_type<char4>(754724434u))) + (reduce_add(int4(as_type<char4>(_2158)) * int4(as_type<char4>(3558317285u))) + (reduce_add(int4(as_type<char4>(_2129)) * int4(as_type<char4>(4213080174u))) + (reduce_add(int4(as_type<char4>(_2100)) * int4(as_type<char4>(417721860u))) + (reduce_add(int4(as_type<char4>(_2071)) * int4(as_type<char4>(4205049592u))) + (reduce_add(int4(as_type<char4>(_2042)) * int4(as_type<char4>(1765340601u))) + (reduce_add(int4(as_type<char4>(_2013)) * int4(as_type<char4>(201325858u))) + (-155)))))))), reduce_add(int4(as_type<char4>(_2216)) * int4(as_type<char4>(3323861756u))) + (reduce_add(int4(as_type<char4>(_2187)) * int4(as_type<char4>(3443324546u))) + (reduce_add(int4(as_type<char4>(_2158)) * int4(as_type<char4>(69959678u))) + (reduce_add(int4(as_type<char4>(_2129)) * int4(as_type<char4>(1697924319u))) + (reduce_add(int4(as_type<char4>(_2100)) * int4(as_type<char4>(267446202u))) + (reduce_add(int4(as_type<char4>(_2071)) * int4(as_type<char4>(3008033065u))) + (reduce_add(int4(as_type<char4>(_2042)) * int4(as_type<char4>(3740578812u))) + (reduce_add(int4(as_type<char4>(_2013)) * int4(as_type<char4>(3657169137u))) + (-65))))))))));
        int4 _2604 = int4(rint(((float4(int4(int(ScratchBuffer._m0[_2492] << 24u) >> 24, int(ScratchBuffer._m0[_2492] << 16u) >> 24, int(ScratchBuffer._m0[_2492] << 8u) >> 24, int(ScratchBuffer._m0[_2492]) >> 24)) * 0.03125) + (_2599 * 0.0009765625)) * 16.0));
        uint _2626 = (((uint(clamp(_2604.x, -128, 127)) & 255u) | ((uint(clamp(_2604.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2604.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2604.w, -128, 127)) & 255u) << 24u);
        float4 _2642 = float4(int4(reduce_add(int4(as_type<char4>(_2216)) * int4(as_type<char4>(891042054u))) + (reduce_add(int4(as_type<char4>(_2187)) * int4(as_type<char4>(3793952195u))) + (reduce_add(int4(as_type<char4>(_2158)) * int4(as_type<char4>(3790615266u))) + (reduce_add(int4(as_type<char4>(_2129)) * int4(as_type<char4>(534202609u))) + (reduce_add(int4(as_type<char4>(_2100)) * int4(as_type<char4>(266525942u))) + (reduce_add(int4(as_type<char4>(_2071)) * int4(as_type<char4>(2372199145u))) + (reduce_add(int4(as_type<char4>(_2042)) * int4(as_type<char4>(3571708164u))) + (reduce_add(int4(as_type<char4>(_2013)) * int4(as_type<char4>(737414098u))) + (-78)))))))), reduce_add(int4(as_type<char4>(_2216)) * int4(as_type<char4>(434118171u))) + (reduce_add(int4(as_type<char4>(_2187)) * int4(as_type<char4>(4230080411u))) + (reduce_add(int4(as_type<char4>(_2158)) * int4(as_type<char4>(99047883u))) + (reduce_add(int4(as_type<char4>(_2129)) * int4(as_type<char4>(866971581u))) + (reduce_add(int4(as_type<char4>(_2100)) * int4(as_type<char4>(2974961961u))) + (reduce_add(int4(as_type<char4>(_2071)) * int4(as_type<char4>(706551044u))) + (reduce_add(int4(as_type<char4>(_2042)) * int4(as_type<char4>(1105786640u))) + (reduce_add(int4(as_type<char4>(_2013)) * int4(as_type<char4>(3155953644u))) + (-116)))))))), reduce_add(int4(as_type<char4>(_2216)) * int4(as_type<char4>(4079009050u))) + (reduce_add(int4(as_type<char4>(_2187)) * int4(as_type<char4>(4020497012u))) + (reduce_add(int4(as_type<char4>(_2158)) * int4(as_type<char4>(34248449u))) + (reduce_add(int4(as_type<char4>(_2129)) * int4(as_type<char4>(2599574776u))) + (reduce_add(int4(as_type<char4>(_2100)) * int4(as_type<char4>(4030011650u))) + (reduce_add(int4(as_type<char4>(_2071)) * int4(as_type<char4>(719319863u))) + (reduce_add(int4(as_type<char4>(_2042)) * int4(as_type<char4>(2500355613u))) + (reduce_add(int4(as_type<char4>(_2013)) * int4(as_type<char4>(4094943713u))) + (-188)))))))), reduce_add(int4(as_type<char4>(_2216)) * int4(as_type<char4>(3087520245u))) + (reduce_add(int4(as_type<char4>(_2187)) * int4(as_type<char4>(3789498919u))) + (reduce_add(int4(as_type<char4>(_2158)) * int4(as_type<char4>(4064012798u))) + (reduce_add(int4(as_type<char4>(_2129)) * int4(as_type<char4>(1144867234u))) + (reduce_add(int4(as_type<char4>(_2100)) * int4(as_type<char4>(269553139u))) + (reduce_add(int4(as_type<char4>(_2071)) * int4(as_type<char4>(89005512u))) + (reduce_add(int4(as_type<char4>(_2042)) * int4(as_type<char4>(2923604417u))) + (reduce_add(int4(as_type<char4>(_2013)) * int4(as_type<char4>(3908307714u))) + 131)))))))));
        int4 _2647 = int4(rint(((float4(int4(int(ScratchBuffer._m0[_2495] << 24u) >> 24, int(ScratchBuffer._m0[_2495] << 16u) >> 24, int(ScratchBuffer._m0[_2495] << 8u) >> 24, int(ScratchBuffer._m0[_2495]) >> 24)) * 0.03125) + (_2642 * 0.0009765625)) * 16.0));
        uint _2669 = (((uint(clamp(_2647.x, -128, 127)) & 255u) | ((uint(clamp(_2647.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2647.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2647.w, -128, 127)) & 255u) << 24u);
        float _2680;
        if (r_input_exposure.read(uint2(uint2(0u)), 0u).x == 0.0)
        {
            _2680 = 1.0;
        }
        else
        {
            _2680 = r_input_exposure.read(uint2(uint2(0u)), 0u).x;
        }
        float _2683 = _2680 / MLSR_Optimized_Constants.preExposure;
        bool _2686 = MLSR_Optimized_Constants.rcas_enabled == 0u;
        spvUnsafeArray<float4, 4> _1196;
        spvUnsafeArray<float3, 4> _1197;
        spvUnsafeArray<float3, 4> _1198;
        for (int _2688 = 0; _2688 < 4; _2688++)
        {
            uint2 _2698 = (_1244 * uint2(2u)) + uint2(_1105[_2688]);
            uint _2705 = (128u * uint(_1105[_2688].x)) + (256u * uint(_1105[_2688].y));
            int4 _2708;
            uint _2711;
            _2708 = int4(-114, -154, -399, -147);
            _2711 = _2705 + 64u;
            for (uint _2713 = 0u; _2713 != 16u; )
            {
                uint _2717 = _2711 >> 2u;
                int4 _2709 = _2708;
                _2709.x = reduce_add(int4(as_type<char4>(_2669)) * int4(as_type<char4>(_1099[_2717 + 3u]))) + (reduce_add(int4(as_type<char4>(_2626)) * int4(as_type<char4>(_1099[_2717 + 2u]))) + (reduce_add(int4(as_type<char4>(_2583)) * int4(as_type<char4>(_1099[_2717 + 1u]))) + (reduce_add(int4(as_type<char4>(_2540)) * int4(as_type<char4>(_1099[_2717]))) + _2708.x)));
                _2708 = _2709;
                _2711 += 16u;
                _2713 += 16u;
                continue;
            }
            int4 _2739;
            uint _2742;
            _2739 = _2708;
            _2742 = _2711;
            for (uint _2744 = 0u; _2744 != 16u; )
            {
                uint _2748 = _2742 >> 2u;
                int4 _2740 = _2739;
                _2740.y = reduce_add(int4(as_type<char4>(_2669)) * int4(as_type<char4>(_1099[_2748 + 3u]))) + (reduce_add(int4(as_type<char4>(_2626)) * int4(as_type<char4>(_1099[_2748 + 2u]))) + (reduce_add(int4(as_type<char4>(_2583)) * int4(as_type<char4>(_1099[_2748 + 1u]))) + (reduce_add(int4(as_type<char4>(_2540)) * int4(as_type<char4>(_1099[_2748]))) + _2739.y)));
                _2739 = _2740;
                _2742 += 16u;
                _2744 += 16u;
                continue;
            }
            int4 _2770;
            uint _2773;
            _2770 = _2739;
            _2773 = _2742;
            for (uint _2775 = 0u; _2775 != 16u; )
            {
                uint _2779 = _2773 >> 2u;
                int4 _2771 = _2770;
                _2771.z = reduce_add(int4(as_type<char4>(_2669)) * int4(as_type<char4>(_1099[_2779 + 3u]))) + (reduce_add(int4(as_type<char4>(_2626)) * int4(as_type<char4>(_1099[_2779 + 2u]))) + (reduce_add(int4(as_type<char4>(_2583)) * int4(as_type<char4>(_1099[_2779 + 1u]))) + (reduce_add(int4(as_type<char4>(_2540)) * int4(as_type<char4>(_1099[_2779]))) + _2770.z)));
                _2770 = _2771;
                _2773 += 16u;
                _2775 += 16u;
                continue;
            }
            int4 _2801;
            _2801 = _2770;
            for (uint _2804 = _2773, _2806 = 0u; _2806 != 16u; )
            {
                uint _2810 = _2804 >> 2u;
                int4 _2802 = _2801;
                _2802.w = reduce_add(int4(as_type<char4>(_2669)) * int4(as_type<char4>(_1099[_2810 + 3u]))) + (reduce_add(int4(as_type<char4>(_2626)) * int4(as_type<char4>(_1099[_2810 + 2u]))) + (reduce_add(int4(as_type<char4>(_2583)) * int4(as_type<char4>(_1099[_2810 + 1u]))) + (reduce_add(int4(as_type<char4>(_2540)) * int4(as_type<char4>(_1099[_2810]))) + _2801.w)));
                _2801 = _2802;
                _2804 += 16u;
                _2806 += 16u;
                continue;
            }
            _1196[_2688] = float4(1.0) / (float4(1.0) + exp(-(float4(_2801) * 0.0009765625)));
            int4 _2839;
            uint _2842;
            _2839 = int4(119, -300, -154, -92);
            _2842 = _2705;
            for (uint _2844 = 0u; _2844 != 16u; )
            {
                uint _2848 = _2842 >> 2u;
                int4 _2840 = _2839;
                _2840.x = reduce_add(int4(as_type<char4>(_2669)) * int4(as_type<char4>(_1099[_2848 + 3u]))) + (reduce_add(int4(as_type<char4>(_2626)) * int4(as_type<char4>(_1099[_2848 + 2u]))) + (reduce_add(int4(as_type<char4>(_2583)) * int4(as_type<char4>(_1099[_2848 + 1u]))) + (reduce_add(int4(as_type<char4>(_2540)) * int4(as_type<char4>(_1099[_2848]))) + _2839.x)));
                _2839 = _2840;
                _2842 += 16u;
                _2844 += 16u;
                continue;
            }
            int4 _2870;
            uint _2873;
            _2870 = _2839;
            _2873 = _2842;
            for (uint _2875 = 0u; _2875 != 16u; )
            {
                uint _2879 = _2873 >> 2u;
                int4 _2871 = _2870;
                _2871.y = reduce_add(int4(as_type<char4>(_2669)) * int4(as_type<char4>(_1099[_2879 + 3u]))) + (reduce_add(int4(as_type<char4>(_2626)) * int4(as_type<char4>(_1099[_2879 + 2u]))) + (reduce_add(int4(as_type<char4>(_2583)) * int4(as_type<char4>(_1099[_2879 + 1u]))) + (reduce_add(int4(as_type<char4>(_2540)) * int4(as_type<char4>(_1099[_2879]))) + _2870.y)));
                _2870 = _2871;
                _2873 += 16u;
                _2875 += 16u;
                continue;
            }
            int4 _2901;
            uint _2904;
            _2901 = _2870;
            _2904 = _2873;
            for (uint _2906 = 0u; _2906 != 16u; )
            {
                uint _2910 = _2904 >> 2u;
                int4 _2902 = _2901;
                _2902.z = reduce_add(int4(as_type<char4>(_2669)) * int4(as_type<char4>(_1099[_2910 + 3u]))) + (reduce_add(int4(as_type<char4>(_2626)) * int4(as_type<char4>(_1099[_2910 + 2u]))) + (reduce_add(int4(as_type<char4>(_2583)) * int4(as_type<char4>(_1099[_2910 + 1u]))) + (reduce_add(int4(as_type<char4>(_2540)) * int4(as_type<char4>(_1099[_2910]))) + _2901.z)));
                _2901 = _2902;
                _2904 += 16u;
                _2906 += 16u;
                continue;
            }
            int4 _2932;
            _2932 = _2901;
            for (uint _2935 = _2904, _2937 = 0u; _2937 != 16u; )
            {
                uint _2941 = _2935 >> 2u;
                int4 _2933 = _2932;
                _2933.w = reduce_add(int4(as_type<char4>(_2669)) * int4(as_type<char4>(_1099[_2941 + 3u]))) + (reduce_add(int4(as_type<char4>(_2626)) * int4(as_type<char4>(_1099[_2941 + 2u]))) + (reduce_add(int4(as_type<char4>(_2583)) * int4(as_type<char4>(_1099[_2941 + 1u]))) + (reduce_add(int4(as_type<char4>(_2540)) * int4(as_type<char4>(_1099[_2941]))) + _2932.w)));
                _2932 = _2933;
                _2935 += 16u;
                _2937 += 16u;
                continue;
            }
            float4 _2963 = float4(_2932) * 0.0009765625;
            float _2966 = _2963.x;
            float _2967 = exp(_2966);
            float _2969 = exp(-_2966);
            float _2977 = 2.0 / (1.0 + exp(-_2963.y));
            float _2982 = 2.0 / (1.0 + exp(-_2963.z));
            float _2983 = _2977 * _2977;
            float _2984 = _2982 * _2982;
            float _2985 = _2977 * _2982;
            float2 _2997 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + (float2(float(_2698.x), float(_2698.y)) * MLSR_Optimized_Constants.inv_scale)) + MLSR_Optimized_Constants.jitter;
            int2 _2999 = int2(rint(_2997));
            uint _3001 = uint(_2999.y);
            uint _3002 = _3001 - 1u;
            float _3004 = _2997.y;
            float _3008 = (float(_3002) - _3004) * MLSR_Optimized_Constants.scale.y;
            uint _3011 = uint(_2999.x);
            uint _3012 = _3011 - 1u;
            float _3014 = _2997.x;
            float _3018 = (float(_3012) - _3014) * MLSR_Optimized_Constants.scale.x;
            float _3020 = (_3018 * _3018) * _2983;
            float _3021 = 2.0 * ((_2967 - _2969) / (_2967 + _2969));
            float _3026 = (_3008 * _3008) * _2984;
            float _3029 = exp((-2.2634675502777099609375) * ((_3020 + ((_3021 * (_3018 * _3008)) * _2985)) + _3026));
            int2 _3040 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
            float _3055 = (float(_3011) - _3014) * MLSR_Optimized_Constants.scale.x;
            float _3057 = (_3055 * _3055) * _2983;
            float _3064 = exp((-2.2634675502777099609375) * ((_3057 + ((_3021 * (_3055 * _3008)) * _2985)) + _3026));
            uint _3081 = _3011 + 1u;
            float _3084 = (float(_3081) - _3014) * MLSR_Optimized_Constants.scale.x;
            float _3086 = (_3084 * _3084) * _2983;
            float _3093 = exp((-2.2634675502777099609375) * ((_3086 + ((_3021 * (_3084 * _3008)) * _2985)) + _3026));
            float _3112 = (float(_3001) - _3004) * MLSR_Optimized_Constants.scale.y;
            float _3118 = (_3112 * _3112) * _2984;
            float _3121 = exp((-2.2634675502777099609375) * ((_3020 + ((_3021 * (_3018 * _3112)) * _2985)) + _3118));
            float _3144 = exp((-2.2634675502777099609375) * ((_3057 + ((_3021 * (_3055 * _3112)) * _2985)) + _3118));
            float3 _3160 = ((((precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_3012, _3002)), int2(0), _3040))), 0u).xyz * _2683) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3029) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_3011, _3002)), int2(0), _3040))), 0u).xyz * _2683) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3064)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_3081, _3002)), int2(0), _3040))), 0u).xyz * _2683) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3093)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_3012, _3001)), int2(0), _3040))), 0u).xyz * _2683) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3121)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_3011, _3001)), int2(0), _3040))), 0u).xyz * _2683) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3144);
            float _3167 = exp((-2.2634675502777099609375) * ((_3086 + ((_3021 * (_3084 * _3112)) * _2985)) + _3118));
            uint _3184 = _3001 + 1u;
            float _3187 = (float(_3184) - _3004) * MLSR_Optimized_Constants.scale.y;
            float _3193 = (_3187 * _3187) * _2984;
            float _3196 = exp((-2.2634675502777099609375) * ((_3020 + ((_3021 * (_3018 * _3187)) * _2985)) + _3193));
            float _3219 = exp((-2.2634675502777099609375) * ((_3057 + ((_3021 * (_3055 * _3187)) * _2985)) + _3193));
            float _3242 = exp((-2.2634675502777099609375) * ((_3086 + ((_3021 * (_3084 * _3187)) * _2985)) + _3193));
            float3 _3260 = ((((_3160 + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_3081, _3001)), int2(0), _3040))), 0u).xyz * _2683) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3167)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_3012, _3184)), int2(0), _3040))), 0u).xyz * _2683) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3196)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_3011, _3184)), int2(0), _3040))), 0u).xyz * _2683) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3219)) + (precise::max(log(float3(1.0) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_3081, _3184)), int2(0), _3040))), 0u).xyz * _2683) * 150.0)) * 0.117399998009204864501953125, float3(0.0)) * _3242)) / float3((((((((_3029 + _3064) + _3093) + _3121) + _3144) + _3167) + _3196) + _3219) + _3242);
            float _3265 = 1.0 / (1.0 + exp(-_2963.w));
            float3 _3273 = (_3260 * (1.0 - _3265)) + (float3(r_reprojected_color.read(uint2(_2698), 0u).xyz) * _3265);
            _1197[_2688] = _3273;
            float3 _3284;
            if (_2686)
            {
                _3284 = precise::max((exp(_3273 * 8.51788043975830078125) - float3(1.0)) * float3(0.006666666828095912933349609375), float3(0.0)) / float3(_2683);
            }
            else
            {
                _3284 = _3273;
            }
            _1198[_2688] = fast::clamp(_3284, float3(0.0), float3(64000.0));
        }
        uint2 _3287 = _1244 * uint2(2u);
        rw_recurrent_0.write(half4(_1196[0]), uint2((_3287 + uint2(_1105[0]))));
        rw_recurrent_0.write(half4(_1196[1]), uint2((_3287 + uint2(_1105[1]))));
        rw_recurrent_0.write(half4(_1196[2]), uint2((_3287 + uint2(_1105[2]))));
        rw_recurrent_0.write(half4(_1196[3]), uint2((_3287 + uint2(_1105[3]))));
        rw_history_color.write(_1197[0].xyzz, uint2((_3287 + uint2(_1105[0]))));
        rw_history_color.write(_1197[1].xyzz, uint2((_3287 + uint2(_1105[1]))));
        rw_history_color.write(_1197[2].xyzz, uint2((_3287 + uint2(_1105[2]))));
        rw_history_color.write(_1197[3].xyzz, uint2((_3287 + uint2(_1105[3]))));
        rw_mlsr_output_color.write(_1198[0].xyzz, uint2((_3287 + uint2(_1105[0]))));
        rw_mlsr_output_color.write(_1198[1].xyzz, uint2((_3287 + uint2(_1105[1]))));
        rw_mlsr_output_color.write(_1198[2].xyzz, uint2((_3287 + uint2(_1105[2]))));
        rw_mlsr_output_color.write(_1198[3].xyzz, uint2((_3287 + uint2(_1105[3]))));
        break;
    } while(false);
}

