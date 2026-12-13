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

constant spvUnsafeArray<uint, 576> _1086 = spvUnsafeArray<uint, 576>({ 184219398u, 18024448u, 301666582u, 4209245402u, 50338038u, 18017039u, 4211801348u, 68092677u, 655602u, 3942512118u, 134481156u, 4042191875u, 321110769u, 4211146756u, 702223339u, 4124835812u, 4261343235u, 3908438260u, 83299834u, 4244045314u, 4076787218u, 268181467u, 84020765u, 3859149563u, 168559366u, 64621053u, 4028302846u, 16380140u, 3742551570u, 17425671u, 534521811u, 4261218032u, 67442943u, 17167113u, 4262326252u, 4077716491u, 50466829u, 402982393u, 68356836u, 35260682u, 4228964596u, 3908244726u, 602805014u, 182187763u, 4059757316u, 33092612u, 4259447552u, 67175425u, 4042393851u, 201785079u, 4061133060u, 117967108u, 117511404u, 184485914u, 84346112u, 4228254460u, 285416939u, 4244960258u, 153613559u, 101644805u, 4277134584u, 32637711u, 4210166511u, 4059956220u, 3973839612u, 4293132260u, 100919057u, 4025277737u, 320136689u, 4143119118u, 301601302u, 284163566u, 4144103177u, 3892513022u, 118029315u, 3825597694u, 4244834834u, 286523915u, 3825923831u, 3710844682u, 4042271991u, 3842114305u, 3860724737u, 3993239569u, 4160163088u, 354022158u, 3909289993u, 3825596675u, 136126975u, 49613833u, 3892968219u, 3976002043u, 3338419428u, 4176409808u, 3511740162u, 738528769u, 4211083769u, 4276287219u, 4111726089u, 83164950u, 319625704u, 150139893u, 4278912781u, 334757909u, 3925995293u, 152049900u, 352062426u, 3794207241u, 3959156741u, 15659016u, 249693432u, 132776428u, 3991801339u, 303363580u, 4212128238u, 83561213u, 236518903u, 421654826u, 601296336u, 200604369u, 236650029u, 339607033u, 467275502u, 252904654u, 536614669u, 271580944u, 4226283990u, 4212003807u, 4260567542u, 354286601u, 4128109322u, 200931578u, 135528680u, 4043308545u, 84544254u, 4059363837u, 150340367u, 4245679109u, 284559346u, 3892705787u, 4227402473u, 4278251262u, 4162250003u, 67309318u, 4293921301u, 4077128183u, 83559935u, 4111271165u, 200281852u, 436731381u, 67370521u, 536082189u, 4027776522u, 4209115643u, 3942909173u, 4211667443u, 924403u, 118349588u, 402653158u, 537067005u, 67567879u, 4261738506u, 101121018u, 3858957825u, 252704013u, 134286844u, 301335796u, 4195418109u, 4110100964u, 65722901u, 4094427918u, 871957036u, 4059036922u, 4144103167u, 4277338372u, 4294184189u, 3907779586u, 117503490u, 4161407224u, 1278u, 50068463u, 33226515u, 251204867u, 99156473u, 4060017653u, 4126860535u, 67110383u, 117046787u, 467996404u, 183761400u, 4178443788u, 218106625u, 4075041524u, 487910416u, 4277989163u, 4144562453u, 570952701u, 336456226u, 4126476346u, 4161339135u, 3824488448u, 3623816425u, 203356893u, 4026728189u, 3858150887u, 3821406953u, 403377399u, 787216586u, 4244177157u, 4059628528u, 4278323942u, 116917229u, 3606581018u, 3942849761u, 3693347839u, 3138516016u, 305131007u, 217973517u, 4125886701u, 15528153u, 3288864527u, 454553585u, 4128182999u, 53220081u, 336137231u, 167511050u, 268894960u, 3842443270u, 185265945u, 504497379u, 267851994u, 4211345412u, 4143534043u, 4076011036u, 4229100580u, 4245946417u, 202300422u, 3975809808u, 300356610u, 4093309946u, 317051407u, 151455219u, 702878201u, 318701001u, 167181534u, 4192924932u, 738396648u, 517142237u, 755763967u, 4043571940u, 4195810862u, 434763002u, 133509605u, 3958768137u, 3760450826u, 4227532829u, 3656575472u, 3133543690u, 88393654u, 4106415198u, 4043223568u, 3639287715u, 170197453u, 367846914u, 626122690u, 455218005u, 4061604458u, 3685482481u, 4027504699u, 3352698111u, 3825478630u, 3609324803u, 1674600725u, 419617785u, 1121438486u, 268765156u, 4258591570u, 3607022322u, 1167841790u, 923594232u, 136964354u, 4112593607u, 1220086806u, 552543733u, 385480476u, 29426948u, 387574771u, 875559209u, 4207627558u, 3927697697u, 397206532u, 186454804u, 3998622435u, 538587902u, 3411095793u, 3926729462u, 275099420u, 777920252u, 433537983u, 3304065967u, 3741962500u, 84284436u, 3976726236u, 2517824295u, 139111740u, 843654158u, 284111300u, 3979410643u, 2748901355u, 3669363668u, 890429335u, 115600900u, 600461628u, 100859650u, 469028104u, 4181981997u, 4026059530u, 68559329u, 4113428393u, 422521305u, 418978263u, 152894200u, 585106472u, 264044514u, 4244307980u, 4092531218u, 3827174408u, 3846106378u, 4009094922u, 4145546220u, 352717031u, 3857516265u, 503379665u, 167699939u, 100336180u, 667225074u, 335154944u, 4212453892u, 250020097u, 183176690u, 4261526320u, 68098032u, 317593585u, 3808881925u, 3759613434u, 48102679u, 3708745446u, 3976329986u, 707394062u, 4213704945u, 986517524u, 286191843u, 4294705659u, 252310273u, 66976514u, 4177333506u, 252712703u, 3993963492u, 201591295u, 4243849228u, 4177461729u, 283635972u, 269423091u, 854652951u, 4278904858u, 67242754u, 4226222069u, 3692101115u, 32246535u, 571009807u, 4278579972u, 202115342u, 3976009451u, 4210229004u, 1507564u, 83099651u, 3741649923u, 66580202u, 3694067455u, 571015936u, 654181137u, 234749181u, 4092590835u, 4278649332u, 83235090u, 488567049u, 199622383u, 269222645u, 4144562168u, 4244894989u, 4278061826u, 4043768312u, 4294312438u, 4110806253u, 34341618u, 4109827325u, 469766390u, 779028u, 167112482u, 4194960143u, 4243785982u, 4076797947u, 4294639621u, 4177723400u, 49813774u, 454821641u, 4144624363u, 3927570436u, 3909752579u, 4260494879u, 3875864064u, 3993042681u, 102114558u, 170382131u, 267187666u, 252837385u, 270006009u, 101320186u, 252183029u, 4059694838u, 4228185350u, 117505291u, 201527523u, 4244244245u, 554770949u, 151848725u, 250478075u, 438107139u, 4193912314u, 4177989630u, 4294572297u, 4143778038u, 4244568818u, 218497537u, 35061270u, 4243520242u, 4277997042u, 4176742422u, 184355607u, 368377594u, 4110936822u, 4261083639u, 185795309u, 15858416u, 552078086u, 100011512u, 4110874641u, 4111664118u, 16383741u, 738263528u, 334361847u, 65407224u, 4227599611u, 4143773447u, 4112582425u, 654857u, 3826516216u, 185728012u, 216987863u, 3943108086u, 4144230400u, 167047960u, 4093381629u, 4061855478u, 4109889785u, 3824485115u, 4246145253u, 200144392u, 285210093u, 135979305u, 181145934u, 165146868u, 3489537057u, 3892842755u, 3929079536u, 4011329539u, 218372045u, 3671324395u, 36698950u, 1473639148u, 235996664u, 4276815102u, 67106278u, 4126997517u, 186260751u, 436733449u, 4110291703u, 4096133396u, 185270525u, 85658871u, 702482432u, 217518582u, 353113084u, 3926921482u, 199492622u, 3991996131u, 4192401161u, 3891269870u, 4196203004u, 4211206408u, 4211877093u, 66713387u, 167577073u, 260586u, 220599061u, 289602814u, 132912637u, 4161998050u, 687871465u, 118551310u, 132251429u, 131860949u, 4059626515u, 150477286u, 4011195904u, 4044159737u, 217908727u, 846347u, 66909697u, 4244568057u, 4143905787u, 4094356728u, 67176418u, 4059628284u, 4027246330u, 4209833986u, 4262267629u, 3994025749u, 4243848194u, 3891856881u, 83562740u, 4193255680u, 3656448526u, 51780595u, 4245492246u, 3456959985u, 3859091978u, 4209702148u, 3909285361u, 4294771201u, 3709928946u, 3675527933u, 421203410u, 3389388509u, 487653368u, 167770120u, 302250991u, 4177263860u, 336923128u, 335219463u, 286328570u, 168427529u, 3422676510u, 4109372923u, 4094104283u, 4112647199u, 151328247u, 4094235134u, 234224128u, 4243784695u, 284360696u, 352779255u, 654613u, 4294245615u, 83630326u, 168165913u, 267387650u, 284758515u, 50200565u, 252041217u, 4278842881u, 335608837u, 4092328963u, 4176742680u, 4193915121u, 4010872062u });
constant spvUnsafeArray<uint, 128> _1087 = spvUnsafeArray<uint, 128>({ 4194696178u, 168360448u, 17826547u, 217645051u, 3856209910u, 351925723u, 3958834203u, 3725920252u, 84409602u, 486084317u, 3945070592u, 3641179379u, 1693657332u, 653516343u, 872087013u, 3908361997u, 3974682603u, 4195421459u, 67236593u, 3925540358u, 4175825161u, 82772731u, 252506370u, 186452481u, 4261159665u, 4260430839u, 4260492281u, 286849552u, 135395838u, 234291691u, 185401627u, 32442372u, 4211408626u, 168426239u, 4279370483u, 234553339u, 3939900400u, 418969821u, 3908697889u, 3859615479u, 185008637u, 536482270u, 3894869254u, 3758227951u, 1440296176u, 298307629u, 588833780u, 4175613727u, 50130678u, 203885318u, 4144886317u, 4060477709u, 4125424648u, 65668094u, 319353338u, 169347833u, 184884200u, 4293656563u, 4210095367u, 370211849u, 101186047u, 285015533u, 84277784u, 4294313740u, 4211474161u, 151518207u, 4279436530u, 217841659u, 3755414265u, 368831711u, 4125752345u, 3742435061u, 4211471879u, 519767011u, 4145214972u, 3657693930u, 1006835695u, 803332693u, 402654968u, 3725518357u, 3724148727u, 4077064717u, 419954176u, 4043045115u, 4024368907u, 82903038u, 335867378u, 85330938u, 167768056u, 234289912u, 4193055492u, 135065604u, 101382654u, 233964013u, 268828697u, 65996036u, 4161076724u, 168557058u, 34669042u, 234553083u, 3923055603u, 419164894u, 4025416226u, 3876064241u, 67630593u, 553388002u, 4078236930u, 3774676710u, 871112168u, 498193225u, 186773764u, 4009612842u, 3975422446u, 4026993409u, 185068806u, 1508631u, 4108514059u, 82838016u, 369488374u, 118491382u, 4159890419u, 149945093u, 65073893u, 325365u, 16774912u, 234618867u, 201456402u, 15927049u });
constant spvUnsafeArray<int2, 4> _1095 = spvUnsafeArray<int2, 4>({ int2(0), int2(1, 0), int2(0, 1), int2(1) });

kernel void fsr4_model_v07_fp8_no_scale_postpass(const device type_RWByteAddressBuffer& ScratchBuffer [[buffer(0)]], constant type_MLSR_Optimized_Constants& MLSR_Optimized_Constants [[buffer(1)]], texture2d<float> r_input_color [[texture(0)]], texture2d<half> r_reprojected_color [[texture(1)]], texture2d<float, access::write> rw_history_color [[texture(2)]], texture2d<float, access::write> rw_mlsr_output_color [[texture(3)]], texture2d<half, access::write> rw_recurrent_0 [[texture(4)]], uint3 gl_WorkGroupID [[threadgroup_position_in_grid]], uint3 gl_LocalInvocationID [[thread_position_in_threadgroup]])
{
    do
    {
        uint2 _1202 = uint2(int2(int(MLSR_Optimized_Constants.width), int(MLSR_Optimized_Constants.height)) / int2(2));
        uint _1205 = gl_LocalInvocationID.x >> 2u;
        uint2 _1218 = uint2(((_1205 % 8u) << 1u) | (gl_LocalInvocationID.x & 1u), ((_1205 / 8u) << 1u) | ((gl_LocalInvocationID.x & 3u) >> 1u)) + (gl_WorkGroupID.xy * uint2(16u));
        if (any(_1218 >= _1202))
        {
            break;
        }
        int4 _1227 = int4(int(_1218.x), int(_1218.y), 0, 0);
        int4 _1228 = _1227 - int4(1, 1, 0, 0);
        spvUnsafeArray<int, 16> _1183;
        _1183[0u] = 404;
        _1183[1u] = 201;
        _1183[2u] = -214;
        _1183[3u] = -126;
        _1183[4u] = 396;
        _1183[5u] = 748;
        _1183[6u] = 139;
        _1183[7u] = -630;
        _1183[8u] = -192;
        _1183[9u] = 6;
        _1183[10u] = -279;
        _1183[11u] = 137;
        _1183[12u] = 66;
        _1183[13u] = 84;
        _1183[14u] = 30;
        _1183[15u] = -148;
        int2 _1245 = _1228.xy;
        bool _1254;
        if (all(_1245 >= int2(0)))
        {
            _1254 = all((uint2(_1245) + uint2(2u)) < _1202);
        }
        else
        {
            _1254 = false;
        }
        if (_1254)
        {
            uint _1259;
            _1259 = 0u;
            spvUnsafeArray<spvUnsafeArray<uint, 4>, 9> _1184;
            for (; _1259 < 3u; _1259++)
            {
                uint _1266;
                _1266 = 0u;
                for (; _1266 < 3u; _1266++)
                {
                    uint _1273 = (_1259 * 3u) + _1266;
                    for (uint _1275 = 0u, _1278 = 0u; _1278 != 16u; )
                    {
                        uint4 _1288 = uint4(_1228 + int4(int(_1266), int(_1259), int(_1278), 0)) + uint4(1u, 1u, 0u, 0u);
                        uint _1300 = (((((16u * _1288.x) + (61472u * _1288.y)) + _1288.z) + (132902464u * _1288.w)) + 265804928u) >> 2u;
                        _1184[_1273][_1275] = ScratchBuffer._m0[_1300];
                        _1184[_1273][_1275 + 1u] = ScratchBuffer._m0[_1300 + 1u];
                        _1184[_1273][_1275 + 2u] = ScratchBuffer._m0[_1300 + 2u];
                        _1184[_1273][_1275 + 3u] = ScratchBuffer._m0[_1300 + 3u];
                        _1275 += 4u;
                        _1278 += 16u;
                        continue;
                    }
                }
            }
            uint _1320;
            _1320 = 0u;
            for (; _1320 < 3u; _1320++)
            {
                uint _1327;
                _1327 = 0u;
                for (; _1327 < 3u; _1327++)
                {
                    uint _1334 = (_1320 * 3u) + _1327;
                    uint _1336;
                    _1336 = 0u;
                    for (; _1336 != 16u; _1336++)
                    {
                        for (uint _1343 = 0u, _1346 = 0u; _1346 != 16u; )
                        {
                            uint _1356 = ((((256u * _1327) + (768u * _1320)) + _1346) + (16u * _1336)) >> 2u;
                            _1183[_1336] = reduce_add(int4(as_type<char4>(_1184[_1334][_1343])) * int4(as_type<char4>(_1086[_1356]))) + _1183[_1336];
                            _1183[_1336] = reduce_add(int4(as_type<char4>(_1184[_1334][_1343 + 1u])) * int4(as_type<char4>(_1086[_1356 + 1u]))) + _1183[_1336];
                            _1183[_1336] = reduce_add(int4(as_type<char4>(_1184[_1334][_1343 + 2u])) * int4(as_type<char4>(_1086[_1356 + 2u]))) + _1183[_1336];
                            _1183[_1336] = reduce_add(int4(as_type<char4>(_1184[_1334][_1343 + 3u])) * int4(as_type<char4>(_1086[_1356 + 3u]))) + _1183[_1336];
                            _1343 += 4u;
                            _1346 += 16u;
                            continue;
                        }
                    }
                }
            }
        }
        else
        {
            uint _1393;
            _1393 = 0u;
            spvUnsafeArray<uint, 4> _1185;
            for (; _1393 < 3u; _1393++)
            {
                uint _1400;
                _1400 = 0u;
                for (; _1400 < 3u; _1400++)
                {
                    int _1406 = int(_1400);
                    int _1407 = int(_1393);
                    int4 _1409 = _1228 + int4(_1406, _1407, 0, 0);
                    bool2 _1413 = bool2((_1409 >= int4(0)).xy);
                    bool2 _1418 = uint2(int2(_1409.xy)) < _1202;
                    if (!all(bool2(_1413.x && _1418.x, _1413.y && _1418.y)))
                    {
                        continue;
                    }
                    for (uint _1425 = 0u, _1428 = 0u; _1428 != 16u; )
                    {
                        uint4 _1436 = uint4(_1228 + int4(_1406, _1407, int(_1428), 0)) + uint4(1u, 1u, 0u, 0u);
                        uint _1448 = (((((16u * _1436.x) + (61472u * _1436.y)) + _1436.z) + (132902464u * _1436.w)) + 265804928u) >> 2u;
                        _1185[_1425] = ScratchBuffer._m0[_1448];
                        _1185[_1425 + 1u] = ScratchBuffer._m0[_1448 + 1u];
                        _1185[_1425 + 2u] = ScratchBuffer._m0[_1448 + 2u];
                        _1185[_1425 + 3u] = ScratchBuffer._m0[_1448 + 3u];
                        _1425 += 4u;
                        _1428 += 16u;
                        continue;
                    }
                    uint _1468;
                    _1468 = 0u;
                    for (; _1468 != 16u; _1468++)
                    {
                        for (uint _1475 = 0u, _1478 = 0u; _1478 != 16u; )
                        {
                            uint _1488 = ((((256u * _1400) + (768u * _1393)) + _1478) + (16u * _1468)) >> 2u;
                            _1183[_1468] = reduce_add(int4(as_type<char4>(_1185[_1475])) * int4(as_type<char4>(_1086[_1488]))) + _1183[_1468];
                            _1183[_1468] = reduce_add(int4(as_type<char4>(_1185[_1475 + 1u])) * int4(as_type<char4>(_1086[_1488 + 1u]))) + _1183[_1468];
                            _1183[_1468] = reduce_add(int4(as_type<char4>(_1185[_1475 + 2u])) * int4(as_type<char4>(_1086[_1488 + 2u]))) + _1183[_1468];
                            _1183[_1468] = reduce_add(int4(as_type<char4>(_1185[_1475 + 3u])) * int4(as_type<char4>(_1086[_1488 + 3u]))) + _1183[_1468];
                            _1475 += 4u;
                            _1478 += 16u;
                            continue;
                        }
                    }
                }
            }
        }
        spvUnsafeArray<uint, 4> _1186;
        for (uint _1525 = 0u; _1525 != 16u; )
        {
            int4 _1541 = int4(_1183[_1525], _1183[_1525 + 1u], _1183[_1525 + 2u], _1183[_1525 + 3u]);
            int4 _1546 = ((_1541 + int4(63)) + ((_1541 >> int4(7)) & int4(1))) >> int4(7);
            _1186[_1525 / 4u] = (((uint(clamp(_1546.x, -128, 127)) & 255u) | ((uint(clamp(_1546.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1546.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1546.w, -128, 127)) & 255u) << 24u);
            _1525 += 4u;
            continue;
        }
        int4 _1960 = max(int4(reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(372361014u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(1693438693u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(586680004u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3956925432u))) + 1363))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3626226648u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(132902415u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(4060157268u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3807821332u))) + 1211))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(1007740681u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(4276217903u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(34932515u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(302985232u))) + 209))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3639874297u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(772071871u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(3992579078u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3976912876u))) + 878)))), int4(0));
        int4 _1965 = ((_1960 + int4(127)) + ((_1960 >> int4(8)) & int4(1))) >> int4(8);
        uint _1987 = (((uint(clamp(_1965.x, -128, 127)) & 255u) | ((uint(clamp(_1965.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1965.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1965.w, -128, 127)) & 255u) << 24u);
        int4 _1989 = max(int4(reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3325433155u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3589081343u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(385754085u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3843425038u))) + 333))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(414422358u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3136633036u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(702802364u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3524520636u))) + (-953)))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(4041137135u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3740921101u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(100081442u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3207135461u))) + (-151)))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3979078625u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(4009820434u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(268433664u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(603995369u))) + 285)))), int4(0));
        int4 _1994 = ((_1989 + int4(127)) + ((_1989 >> int4(8)) & int4(1))) >> int4(8);
        uint _2016 = (((uint(clamp(_1994.x, -128, 127)) & 255u) | ((uint(clamp(_1994.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_1994.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_1994.w, -128, 127)) & 255u) << 24u);
        int4 _2018 = max(int4(reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3403478316u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(469428431u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(4026726907u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(425856506u))) + (-140)))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(282913055u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(4196221115u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(4144224966u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(54319590u))) + 87))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(1276776651u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(51694545u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(215552979u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3573876732u))) + 1524))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(1174078276u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(2805903641u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(116189427u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3136249348u))) + 237)))), int4(0));
        int4 _2023 = ((_2018 + int4(127)) + ((_2018 >> int4(8)) & int4(1))) >> int4(8);
        uint _2045 = (((uint(clamp(_2023.x, -128, 127)) & 255u) | ((uint(clamp(_2023.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2023.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2023.w, -128, 127)) & 255u) << 24u);
        int4 _2047 = max(int4(reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(604235067u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(400171505u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(3809747748u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(4079019322u))) + 881))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(189915458u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(4247970510u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(2849518318u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(451860188u))) + (-382)))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3604920282u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(1346956976u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(436808432u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(842651195u))) + (-156)))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3988843810u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(1126048961u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(3759400884u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(307374342u))) + 464)))), int4(0));
        int4 _2052 = ((_2047 + int4(127)) + ((_2047 >> int4(8)) & int4(1))) >> int4(8);
        uint _2074 = (((uint(clamp(_2052.x, -128, 127)) & 255u) | ((uint(clamp(_2052.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2052.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2052.w, -128, 127)) & 255u) << 24u);
        int4 _2076 = max(int4(reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(790823134u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(4076803365u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(251528962u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3904172810u))) + 152))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(2881076263u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(35698999u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(4230346032u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(4009097193u))) + 1038))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3992574694u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(2547966907u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(3724870357u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(553517079u))) + 978))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(273192720u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(4078056685u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(4194699743u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(887299816u))) + (-662))))), int4(0));
        int4 _2081 = ((_2076 + int4(127)) + ((_2076 >> int4(8)) & int4(1))) >> int4(8);
        uint _2103 = (((uint(clamp(_2081.x, -128, 127)) & 255u) | ((uint(clamp(_2081.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2081.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2081.w, -128, 127)) & 255u) << 24u);
        int4 _2105 = max(int4(reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3136609751u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(1559225578u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(3355431680u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3728600804u))) + 664))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(725084232u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3304846061u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(366582823u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(396570463u))) + 1629))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(615569923u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3775063267u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(301468219u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(1136980731u))) + 170))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3621699137u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(586197278u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(64041961u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(4002946031u))) + (-1052))))), int4(0));
        int4 _2110 = ((_2105 + int4(127)) + ((_2105 >> int4(8)) & int4(1))) >> int4(8);
        uint _2132 = (((uint(clamp(_2110.x, -128, 127)) & 255u) | ((uint(clamp(_2110.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2110.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2110.w, -128, 127)) & 255u) << 24u);
        int4 _2134 = max(int4(reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3635468026u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3986297784u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(297079814u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(4276239402u))) + 684))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3843296000u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(1209544950u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(3790283619u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(418398210u))) + 845))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(4177396220u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(3857977774u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(37493031u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3774035189u))) + 362))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(4014006473u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(301661471u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(151193169u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(4040807706u))) + 39)))), int4(0));
        int4 _2139 = ((_2134 + int4(127)) + ((_2134 >> int4(8)) & int4(1))) >> int4(8);
        uint _2161 = (((uint(clamp(_2139.x, -128, 127)) & 255u) | ((uint(clamp(_2139.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2139.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2139.w, -128, 127)) & 255u) << 24u);
        int4 _2163 = max(int4(reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(334695196u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(806221764u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(117370029u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(604853011u))) + (-445)))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(3810342694u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(652739274u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(253482518u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(1273471991u))) + 806))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(185788942u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(2917463825u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(182254647u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(3539192562u))) + 341))), reduce_add(int4(as_type<char4>(_1186[3])) * int4(as_type<char4>(4211485193u))) + (reduce_add(int4(as_type<char4>(_1186[2])) * int4(as_type<char4>(132822252u))) + (reduce_add(int4(as_type<char4>(_1186[1])) * int4(as_type<char4>(4143587803u))) + (reduce_add(int4(as_type<char4>(_1186[0])) * int4(as_type<char4>(786444036u))) + 274)))), int4(0));
        int4 _2168 = ((_2163 + int4(127)) + ((_2163 >> int4(8)) & int4(1))) >> int4(8);
        uint _2190 = (((uint(clamp(_2168.x, -128, 127)) & 255u) | ((uint(clamp(_2168.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2168.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2168.w, -128, 127)) & 255u) << 24u);
        uint4 _2448 = uint4(_1227) + uint4(1u, 1u, 0u, 0u);
        uint _2460 = (((((16u * _2448.x) + (61472u * _2448.y)) + _2448.z) + (132902464u * _2448.w)) + 265804928u) >> 2u;
        uint _2463 = _2460 + 1u;
        uint _2466 = _2460 + 2u;
        uint _2469 = _2460 + 3u;
        float4 _2487 = float4(int4(reduce_add(int4(as_type<char4>(_2190)) * int4(as_type<char4>(3758827599u))) + (reduce_add(int4(as_type<char4>(_2161)) * int4(as_type<char4>(120269832u))) + (reduce_add(int4(as_type<char4>(_2132)) * int4(as_type<char4>(558888207u))) + (reduce_add(int4(as_type<char4>(_2103)) * int4(as_type<char4>(3541105898u))) + (reduce_add(int4(as_type<char4>(_2074)) * int4(as_type<char4>(3789608703u))) + (reduce_add(int4(as_type<char4>(_2045)) * int4(as_type<char4>(3758294791u))) + (reduce_add(int4(as_type<char4>(_2016)) * int4(as_type<char4>(1022176204u))) + (reduce_add(int4(as_type<char4>(_1987)) * int4(as_type<char4>(4163296996u))) + 532))))))), reduce_add(int4(as_type<char4>(_2190)) * int4(as_type<char4>(417662952u))) + (reduce_add(int4(as_type<char4>(_2161)) * int4(as_type<char4>(4210551581u))) + (reduce_add(int4(as_type<char4>(_2132)) * int4(as_type<char4>(3958961685u))) + (reduce_add(int4(as_type<char4>(_2103)) * int4(as_type<char4>(4247759540u))) + (reduce_add(int4(as_type<char4>(_2074)) * int4(as_type<char4>(355276007u))) + (reduce_add(int4(as_type<char4>(_2045)) * int4(as_type<char4>(453560071u))) + (reduce_add(int4(as_type<char4>(_2016)) * int4(as_type<char4>(4108578040u))) + (reduce_add(int4(as_type<char4>(_1987)) * int4(as_type<char4>(35209998u))) + 165))))))), reduce_add(int4(as_type<char4>(_2190)) * int4(as_type<char4>(4013627146u))) + (reduce_add(int4(as_type<char4>(_2161)) * int4(as_type<char4>(4244368086u))) + (reduce_add(int4(as_type<char4>(_2132)) * int4(as_type<char4>(1023935538u))) + (reduce_add(int4(as_type<char4>(_2103)) * int4(as_type<char4>(4174116113u))) + (reduce_add(int4(as_type<char4>(_2074)) * int4(as_type<char4>(168564697u))) + (reduce_add(int4(as_type<char4>(_2045)) * int4(as_type<char4>(3857438414u))) + (reduce_add(int4(as_type<char4>(_2016)) * int4(as_type<char4>(4207618551u))) + (reduce_add(int4(as_type<char4>(_1987)) * int4(as_type<char4>(452988773u))) + 187))))))), reduce_add(int4(as_type<char4>(_2190)) * int4(as_type<char4>(1291135411u))) + (reduce_add(int4(as_type<char4>(_2161)) * int4(as_type<char4>(3339579122u))) + (reduce_add(int4(as_type<char4>(_2132)) * int4(as_type<char4>(3155026971u))) + (reduce_add(int4(as_type<char4>(_2103)) * int4(as_type<char4>(55585342u))) + (reduce_add(int4(as_type<char4>(_2074)) * int4(as_type<char4>(1404902664u))) + (reduce_add(int4(as_type<char4>(_2045)) * int4(as_type<char4>(472983796u))) + (reduce_add(int4(as_type<char4>(_2016)) * int4(as_type<char4>(3821966830u))) + (reduce_add(int4(as_type<char4>(_1987)) * int4(as_type<char4>(3405129138u))) + 298)))))))));
        int4 _2492 = int4(rint(((float4(int4(int(ScratchBuffer._m0[_2460] << 24u) >> 24, int(ScratchBuffer._m0[_2460] << 16u) >> 24, int(ScratchBuffer._m0[_2460] << 8u) >> 24, int(ScratchBuffer._m0[_2460]) >> 24)) * 0.0625) + (_2487 * 0.0009765625)) * 8.0));
        uint _2514 = (((uint(clamp(_2492.x, -128, 127)) & 255u) | ((uint(clamp(_2492.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2492.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2492.w, -128, 127)) & 255u) << 24u);
        float4 _2530 = float4(int4(reduce_add(int4(as_type<char4>(_2190)) * int4(as_type<char4>(3981511646u))) + (reduce_add(int4(as_type<char4>(_2161)) * int4(as_type<char4>(3204790298u))) + (reduce_add(int4(as_type<char4>(_2132)) * int4(as_type<char4>(1728038658u))) + (reduce_add(int4(as_type<char4>(_2103)) * int4(as_type<char4>(3667469322u))) + (reduce_add(int4(as_type<char4>(_2074)) * int4(as_type<char4>(1108222728u))) + (reduce_add(int4(as_type<char4>(_2045)) * int4(as_type<char4>(1408354012u))) + (reduce_add(int4(as_type<char4>(_2016)) * int4(as_type<char4>(4025213661u))) + (reduce_add(int4(as_type<char4>(_1987)) * int4(as_type<char4>(3807641185u))) + 294))))))), reduce_add(int4(as_type<char4>(_2190)) * int4(as_type<char4>(148098575u))) + (reduce_add(int4(as_type<char4>(_2161)) * int4(as_type<char4>(1353633509u))) + (reduce_add(int4(as_type<char4>(_2132)) * int4(as_type<char4>(3036060931u))) + (reduce_add(int4(as_type<char4>(_2103)) * int4(as_type<char4>(1744898291u))) + (reduce_add(int4(as_type<char4>(_2074)) * int4(as_type<char4>(3640140528u))) + (reduce_add(int4(as_type<char4>(_2045)) * int4(as_type<char4>(541913850u))) + (reduce_add(int4(as_type<char4>(_2016)) * int4(as_type<char4>(383708094u))) + (reduce_add(int4(as_type<char4>(_1987)) * int4(as_type<char4>(69267984u))) + (-349)))))))), reduce_add(int4(as_type<char4>(_2190)) * int4(as_type<char4>(790268u))) + (reduce_add(int4(as_type<char4>(_2161)) * int4(as_type<char4>(1107228629u))) + (reduce_add(int4(as_type<char4>(_2132)) * int4(as_type<char4>(3404528105u))) + (reduce_add(int4(as_type<char4>(_2103)) * int4(as_type<char4>(761322719u))) + (reduce_add(int4(as_type<char4>(_2074)) * int4(as_type<char4>(3492427034u))) + (reduce_add(int4(as_type<char4>(_2045)) * int4(as_type<char4>(466296076u))) + (reduce_add(int4(as_type<char4>(_2016)) * int4(as_type<char4>(231855119u))) + (reduce_add(int4(as_type<char4>(_1987)) * int4(as_type<char4>(467728311u))) + (-131)))))))), reduce_add(int4(as_type<char4>(_2190)) * int4(as_type<char4>(199957259u))) + (reduce_add(int4(as_type<char4>(_2161)) * int4(as_type<char4>(3671730369u))) + (reduce_add(int4(as_type<char4>(_2132)) * int4(as_type<char4>(752338606u))) + (reduce_add(int4(as_type<char4>(_2103)) * int4(as_type<char4>(4275509512u))) + (reduce_add(int4(as_type<char4>(_2074)) * int4(as_type<char4>(356468491u))) + (reduce_add(int4(as_type<char4>(_2045)) * int4(as_type<char4>(1037494224u))) + (reduce_add(int4(as_type<char4>(_2016)) * int4(as_type<char4>(4206806828u))) + (reduce_add(int4(as_type<char4>(_1987)) * int4(as_type<char4>(3909953588u))) + (-255))))))))));
        int4 _2535 = int4(rint(((float4(int4(int(ScratchBuffer._m0[_2463] << 24u) >> 24, int(ScratchBuffer._m0[_2463] << 16u) >> 24, int(ScratchBuffer._m0[_2463] << 8u) >> 24, int(ScratchBuffer._m0[_2463]) >> 24)) * 0.0625) + (_2530 * 0.0009765625)) * 8.0));
        uint _2557 = (((uint(clamp(_2535.x, -128, 127)) & 255u) | ((uint(clamp(_2535.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2535.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2535.w, -128, 127)) & 255u) << 24u);
        float4 _2573 = float4(int4(reduce_add(int4(as_type<char4>(_2190)) * int4(as_type<char4>(3641636636u))) + (reduce_add(int4(as_type<char4>(_2161)) * int4(as_type<char4>(199565855u))) + (reduce_add(int4(as_type<char4>(_2132)) * int4(as_type<char4>(790884903u))) + (reduce_add(int4(as_type<char4>(_2103)) * int4(as_type<char4>(3990808306u))) + (reduce_add(int4(as_type<char4>(_2074)) * int4(as_type<char4>(3942838273u))) + (reduce_add(int4(as_type<char4>(_2045)) * int4(as_type<char4>(753528580u))) + (reduce_add(int4(as_type<char4>(_2016)) * int4(as_type<char4>(202319081u))) + (reduce_add(int4(as_type<char4>(_1987)) * int4(as_type<char4>(3861044753u))) + (-199)))))))), reduce_add(int4(as_type<char4>(_2190)) * int4(as_type<char4>(46842882u))) + (reduce_add(int4(as_type<char4>(_2161)) * int4(as_type<char4>(237061016u))) + (reduce_add(int4(as_type<char4>(_2132)) * int4(as_type<char4>(4008726437u))) + (reduce_add(int4(as_type<char4>(_2103)) * int4(as_type<char4>(4122092546u))) + (reduce_add(int4(as_type<char4>(_2074)) * int4(as_type<char4>(3993583097u))) + (reduce_add(int4(as_type<char4>(_2045)) * int4(as_type<char4>(3628860694u))) + (reduce_add(int4(as_type<char4>(_2016)) * int4(as_type<char4>(4045263132u))) + (reduce_add(int4(as_type<char4>(_1987)) * int4(as_type<char4>(165939460u))) + 403))))))), reduce_add(int4(as_type<char4>(_2190)) * int4(as_type<char4>(165349878u))) + (reduce_add(int4(as_type<char4>(_2161)) * int4(as_type<char4>(3808290360u))) + (reduce_add(int4(as_type<char4>(_2132)) * int4(as_type<char4>(4293136345u))) + (reduce_add(int4(as_type<char4>(_2103)) * int4(as_type<char4>(3506974239u))) + (reduce_add(int4(as_type<char4>(_2074)) * int4(as_type<char4>(69454835u))) + (reduce_add(int4(as_type<char4>(_2045)) * int4(as_type<char4>(3957386998u))) + (reduce_add(int4(as_type<char4>(_2016)) * int4(as_type<char4>(557262384u))) + (reduce_add(int4(as_type<char4>(_1987)) * int4(as_type<char4>(468785439u))) + (-102)))))))), reduce_add(int4(as_type<char4>(_2190)) * int4(as_type<char4>(152099523u))) + (reduce_add(int4(as_type<char4>(_2161)) * int4(as_type<char4>(3369333684u))) + (reduce_add(int4(as_type<char4>(_2132)) * int4(as_type<char4>(34024725u))) + (reduce_add(int4(as_type<char4>(_2103)) * int4(as_type<char4>(207925463u))) + (reduce_add(int4(as_type<char4>(_2074)) * int4(as_type<char4>(739792836u))) + (reduce_add(int4(as_type<char4>(_2045)) * int4(as_type<char4>(3573078277u))) + (reduce_add(int4(as_type<char4>(_2016)) * int4(as_type<char4>(232179194u))) + (reduce_add(int4(as_type<char4>(_1987)) * int4(as_type<char4>(4041622483u))) + (-68))))))))));
        int4 _2578 = int4(rint(((float4(int4(int(ScratchBuffer._m0[_2466] << 24u) >> 24, int(ScratchBuffer._m0[_2466] << 16u) >> 24, int(ScratchBuffer._m0[_2466] << 8u) >> 24, int(ScratchBuffer._m0[_2466]) >> 24)) * 0.0625) + (_2573 * 0.0009765625)) * 8.0));
        uint _2600 = (((uint(clamp(_2578.x, -128, 127)) & 255u) | ((uint(clamp(_2578.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2578.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2578.w, -128, 127)) & 255u) << 24u);
        float4 _2616 = float4(int4(reduce_add(int4(as_type<char4>(_2190)) * int4(as_type<char4>(3860601053u))) + (reduce_add(int4(as_type<char4>(_2161)) * int4(as_type<char4>(3670618886u))) + (reduce_add(int4(as_type<char4>(_2132)) * int4(as_type<char4>(4075765206u))) + (reduce_add(int4(as_type<char4>(_2103)) * int4(as_type<char4>(3671013160u))) + (reduce_add(int4(as_type<char4>(_2074)) * int4(as_type<char4>(702610461u))) + (reduce_add(int4(as_type<char4>(_2045)) * int4(as_type<char4>(2738879984u))) + (reduce_add(int4(as_type<char4>(_2016)) * int4(as_type<char4>(118434786u))) + (reduce_add(int4(as_type<char4>(_1987)) * int4(as_type<char4>(30344723u))) + 104))))))), reduce_add(int4(as_type<char4>(_2190)) * int4(as_type<char4>(4266548711u))) + (reduce_add(int4(as_type<char4>(_2161)) * int4(as_type<char4>(485108950u))) + (reduce_add(int4(as_type<char4>(_2132)) * int4(as_type<char4>(3940667677u))) + (reduce_add(int4(as_type<char4>(_2103)) * int4(as_type<char4>(1083527375u))) + (reduce_add(int4(as_type<char4>(_2074)) * int4(as_type<char4>(4155457030u))) + (reduce_add(int4(as_type<char4>(_2045)) * int4(as_type<char4>(1395869026u))) + (reduce_add(int4(as_type<char4>(_2016)) * int4(as_type<char4>(936491535u))) + (reduce_add(int4(as_type<char4>(_1987)) * int4(as_type<char4>(3841388097u))) + (-145)))))))), reduce_add(int4(as_type<char4>(_2190)) * int4(as_type<char4>(586222339u))) + (reduce_add(int4(as_type<char4>(_2161)) * int4(as_type<char4>(4144232103u))) + (reduce_add(int4(as_type<char4>(_2132)) * int4(as_type<char4>(471017485u))) + (reduce_add(int4(as_type<char4>(_2103)) * int4(as_type<char4>(113059580u))) + (reduce_add(int4(as_type<char4>(_2074)) * int4(as_type<char4>(217265665u))) + (reduce_add(int4(as_type<char4>(_2045)) * int4(as_type<char4>(3724934423u))) + (reduce_add(int4(as_type<char4>(_2016)) * int4(as_type<char4>(4241290253u))) + (reduce_add(int4(as_type<char4>(_1987)) * int4(as_type<char4>(233964855u))) + (-374)))))))), reduce_add(int4(as_type<char4>(_2190)) * int4(as_type<char4>(3694005076u))) + (reduce_add(int4(as_type<char4>(_2161)) * int4(as_type<char4>(1274897193u))) + (reduce_add(int4(as_type<char4>(_2132)) * int4(as_type<char4>(48617124u))) + (reduce_add(int4(as_type<char4>(_2103)) * int4(as_type<char4>(390108u))) + (reduce_add(int4(as_type<char4>(_2074)) * int4(as_type<char4>(3291801580u))) + (reduce_add(int4(as_type<char4>(_2045)) * int4(as_type<char4>(819076348u))) + (reduce_add(int4(as_type<char4>(_2016)) * int4(as_type<char4>(233846529u))) + (reduce_add(int4(as_type<char4>(_1987)) * int4(as_type<char4>(1103473639u))) + 218)))))))));
        int4 _2621 = int4(rint(((float4(int4(int(ScratchBuffer._m0[_2469] << 24u) >> 24, int(ScratchBuffer._m0[_2469] << 16u) >> 24, int(ScratchBuffer._m0[_2469] << 8u) >> 24, int(ScratchBuffer._m0[_2469]) >> 24)) * 0.0625) + (_2616 * 0.0009765625)) * 8.0));
        uint _2643 = (((uint(clamp(_2621.x, -128, 127)) & 255u) | ((uint(clamp(_2621.y, -128, 127)) & 255u) << 8u)) | ((uint(clamp(_2621.z, -128, 127)) & 255u) << 16u)) | ((uint(clamp(_2621.w, -128, 127)) & 255u) << 24u);
        spvUnsafeArray<float4, 4> _1188;
        spvUnsafeArray<float3, 4> _1189;
        spvUnsafeArray<float3, 4> _1190;
        for (int _2645 = 0; _2645 < 4; _2645++)
        {
            uint2 _2655 = (_1218 * uint2(2u)) + uint2(_1095[_2645]);
            uint _2662 = (128u * uint(_1095[_2645].x)) + (256u * uint(_1095[_2645].y));
            int4 _2665;
            uint _2668;
            _2665 = int4(-352, -71, -214, -281);
            _2668 = _2662 + 64u;
            for (uint _2670 = 0u; _2670 != 16u; )
            {
                uint _2674 = _2668 >> 2u;
                int4 _2666 = _2665;
                _2666.x = reduce_add(int4(as_type<char4>(_2643)) * int4(as_type<char4>(_1087[_2674 + 3u]))) + (reduce_add(int4(as_type<char4>(_2600)) * int4(as_type<char4>(_1087[_2674 + 2u]))) + (reduce_add(int4(as_type<char4>(_2557)) * int4(as_type<char4>(_1087[_2674 + 1u]))) + (reduce_add(int4(as_type<char4>(_2514)) * int4(as_type<char4>(_1087[_2674]))) + _2665.x)));
                _2665 = _2666;
                _2668 += 16u;
                _2670 += 16u;
                continue;
            }
            int4 _2696;
            uint _2699;
            _2696 = _2665;
            _2699 = _2668;
            for (uint _2701 = 0u; _2701 != 16u; )
            {
                uint _2705 = _2699 >> 2u;
                int4 _2697 = _2696;
                _2697.y = reduce_add(int4(as_type<char4>(_2643)) * int4(as_type<char4>(_1087[_2705 + 3u]))) + (reduce_add(int4(as_type<char4>(_2600)) * int4(as_type<char4>(_1087[_2705 + 2u]))) + (reduce_add(int4(as_type<char4>(_2557)) * int4(as_type<char4>(_1087[_2705 + 1u]))) + (reduce_add(int4(as_type<char4>(_2514)) * int4(as_type<char4>(_1087[_2705]))) + _2696.y)));
                _2696 = _2697;
                _2699 += 16u;
                _2701 += 16u;
                continue;
            }
            int4 _2727;
            uint _2730;
            _2727 = _2696;
            _2730 = _2699;
            for (uint _2732 = 0u; _2732 != 16u; )
            {
                uint _2736 = _2730 >> 2u;
                int4 _2728 = _2727;
                _2728.z = reduce_add(int4(as_type<char4>(_2643)) * int4(as_type<char4>(_1087[_2736 + 3u]))) + (reduce_add(int4(as_type<char4>(_2600)) * int4(as_type<char4>(_1087[_2736 + 2u]))) + (reduce_add(int4(as_type<char4>(_2557)) * int4(as_type<char4>(_1087[_2736 + 1u]))) + (reduce_add(int4(as_type<char4>(_2514)) * int4(as_type<char4>(_1087[_2736]))) + _2727.z)));
                _2727 = _2728;
                _2730 += 16u;
                _2732 += 16u;
                continue;
            }
            int4 _2758;
            _2758 = _2727;
            for (uint _2761 = _2730, _2763 = 0u; _2763 != 16u; )
            {
                uint _2767 = _2761 >> 2u;
                int4 _2759 = _2758;
                _2759.w = reduce_add(int4(as_type<char4>(_2643)) * int4(as_type<char4>(_1087[_2767 + 3u]))) + (reduce_add(int4(as_type<char4>(_2600)) * int4(as_type<char4>(_1087[_2767 + 2u]))) + (reduce_add(int4(as_type<char4>(_2557)) * int4(as_type<char4>(_1087[_2767 + 1u]))) + (reduce_add(int4(as_type<char4>(_2514)) * int4(as_type<char4>(_1087[_2767]))) + _2758.w)));
                _2758 = _2759;
                _2761 += 16u;
                _2763 += 16u;
                continue;
            }
            _1188[_2645] = float4(1.0) / (float4(1.0) + exp(-(float4(_2758) * 0.0009765625)));
            int4 _2796;
            uint _2799;
            _2796 = int4(60, -454, -103, 238);
            _2799 = _2662;
            for (uint _2801 = 0u; _2801 != 16u; )
            {
                uint _2805 = _2799 >> 2u;
                int4 _2797 = _2796;
                _2797.x = reduce_add(int4(as_type<char4>(_2643)) * int4(as_type<char4>(_1087[_2805 + 3u]))) + (reduce_add(int4(as_type<char4>(_2600)) * int4(as_type<char4>(_1087[_2805 + 2u]))) + (reduce_add(int4(as_type<char4>(_2557)) * int4(as_type<char4>(_1087[_2805 + 1u]))) + (reduce_add(int4(as_type<char4>(_2514)) * int4(as_type<char4>(_1087[_2805]))) + _2796.x)));
                _2796 = _2797;
                _2799 += 16u;
                _2801 += 16u;
                continue;
            }
            int4 _2827;
            uint _2830;
            _2827 = _2796;
            _2830 = _2799;
            for (uint _2832 = 0u; _2832 != 16u; )
            {
                uint _2836 = _2830 >> 2u;
                int4 _2828 = _2827;
                _2828.y = reduce_add(int4(as_type<char4>(_2643)) * int4(as_type<char4>(_1087[_2836 + 3u]))) + (reduce_add(int4(as_type<char4>(_2600)) * int4(as_type<char4>(_1087[_2836 + 2u]))) + (reduce_add(int4(as_type<char4>(_2557)) * int4(as_type<char4>(_1087[_2836 + 1u]))) + (reduce_add(int4(as_type<char4>(_2514)) * int4(as_type<char4>(_1087[_2836]))) + _2827.y)));
                _2827 = _2828;
                _2830 += 16u;
                _2832 += 16u;
                continue;
            }
            int4 _2858;
            uint _2861;
            _2858 = _2827;
            _2861 = _2830;
            for (uint _2863 = 0u; _2863 != 16u; )
            {
                uint _2867 = _2861 >> 2u;
                int4 _2859 = _2858;
                _2859.z = reduce_add(int4(as_type<char4>(_2643)) * int4(as_type<char4>(_1087[_2867 + 3u]))) + (reduce_add(int4(as_type<char4>(_2600)) * int4(as_type<char4>(_1087[_2867 + 2u]))) + (reduce_add(int4(as_type<char4>(_2557)) * int4(as_type<char4>(_1087[_2867 + 1u]))) + (reduce_add(int4(as_type<char4>(_2514)) * int4(as_type<char4>(_1087[_2867]))) + _2858.z)));
                _2858 = _2859;
                _2861 += 16u;
                _2863 += 16u;
                continue;
            }
            int4 _2889;
            _2889 = _2858;
            for (uint _2892 = _2861, _2894 = 0u; _2894 != 16u; )
            {
                uint _2898 = _2892 >> 2u;
                int4 _2890 = _2889;
                _2890.w = reduce_add(int4(as_type<char4>(_2643)) * int4(as_type<char4>(_1087[_2898 + 3u]))) + (reduce_add(int4(as_type<char4>(_2600)) * int4(as_type<char4>(_1087[_2898 + 2u]))) + (reduce_add(int4(as_type<char4>(_2557)) * int4(as_type<char4>(_1087[_2898 + 1u]))) + (reduce_add(int4(as_type<char4>(_2514)) * int4(as_type<char4>(_1087[_2898]))) + _2889.w)));
                _2889 = _2890;
                _2892 += 16u;
                _2894 += 16u;
                continue;
            }
            float4 _2920 = float4(_2889) * 0.0009765625;
            float _2923 = _2920.x;
            float _2924 = exp(_2923);
            float _2926 = exp(-_2923);
            float _2934 = 2.0 / (1.0 + exp(-_2920.y));
            float _2939 = 2.0 / (1.0 + exp(-_2920.z));
            float _2940 = _2934 * _2934;
            float _2941 = _2939 * _2939;
            float _2942 = _2934 * _2939;
            float2 _2954 = ((float2(-0.5) + (MLSR_Optimized_Constants.inv_scale * float2(0.5))) + (float2(float(_2655.x), float(_2655.y)) * MLSR_Optimized_Constants.inv_scale)) + MLSR_Optimized_Constants.jitter;
            int2 _2956 = int2(rint(_2954));
            uint _2958 = uint(_2956.y);
            uint _2959 = _2958 - 1u;
            float _2961 = _2954.y;
            float _2965 = (float(_2959) - _2961) * MLSR_Optimized_Constants.scale.y;
            uint _2968 = uint(_2956.x);
            uint _2969 = _2968 - 1u;
            float _2971 = _2954.x;
            float _2975 = (float(_2969) - _2971) * MLSR_Optimized_Constants.scale.x;
            float _2977 = (_2975 * _2975) * _2940;
            float _2978 = 2.0 * ((_2924 - _2926) / (_2924 + _2926));
            float _2983 = (_2965 * _2965) * _2941;
            float _2986 = exp((-2.2634675502777099609375) * ((_2977 + ((_2978 * (_2975 * _2965)) * _2942)) + _2983));
            int2 _2997 = int2(int(MLSR_Optimized_Constants.width_lr - 1u), int(MLSR_Optimized_Constants.height_lr - 1u));
            float _3007 = (float(_2968) - _2971) * MLSR_Optimized_Constants.scale.x;
            float _3009 = (_3007 * _3007) * _2940;
            float _3016 = exp((-2.2634675502777099609375) * ((_3009 + ((_2978 * (_3007 * _2965)) * _2942)) + _2983));
            uint _3028 = _2968 + 1u;
            float _3031 = (float(_3028) - _2971) * MLSR_Optimized_Constants.scale.x;
            float _3033 = (_3031 * _3031) * _2940;
            float _3040 = exp((-2.2634675502777099609375) * ((_3033 + ((_2978 * (_3031 * _2965)) * _2942)) + _2983));
            float _3054 = (float(_2958) - _2961) * MLSR_Optimized_Constants.scale.y;
            float _3060 = (_3054 * _3054) * _2941;
            float _3063 = exp((-2.2634675502777099609375) * ((_2977 + ((_2978 * (_2975 * _3054)) * _2942)) + _3060));
            float _3081 = exp((-2.2634675502777099609375) * ((_3009 + ((_2978 * (_3007 * _3054)) * _2942)) + _3060));
            float _3099 = exp((-2.2634675502777099609375) * ((_3033 + ((_2978 * (_3031 * _3054)) * _2942)) + _3060));
            uint _3111 = _2958 + 1u;
            float _3114 = (float(_3111) - _2961) * MLSR_Optimized_Constants.scale.y;
            float _3120 = (_3114 * _3114) * _2941;
            float _3123 = exp((-2.2634675502777099609375) * ((_2977 + ((_2978 * (_2975 * _3114)) * _2942)) + _3120));
            float3 _3134 = (((((((r_input_color.read(uint2(uint2(clamp(int2(uint2(_2969, _2959)), int2(0), _2997))), 0u).xyz * 1.0) * _2986) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_2968, _2959)), int2(0), _2997))), 0u).xyz * 1.0) * _3016)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_3028, _2959)), int2(0), _2997))), 0u).xyz * 1.0) * _3040)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_2969, _2958)), int2(0), _2997))), 0u).xyz * 1.0) * _3063)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_2968, _2958)), int2(0), _2997))), 0u).xyz * 1.0) * _3081)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_3028, _2958)), int2(0), _2997))), 0u).xyz * 1.0) * _3099)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_2969, _3111)), int2(0), _2997))), 0u).xyz * 1.0) * _3123);
            float _3141 = exp((-2.2634675502777099609375) * ((_3009 + ((_2978 * (_3007 * _3114)) * _2942)) + _3120));
            float _3159 = exp((-2.2634675502777099609375) * ((_3033 + ((_2978 * (_3031 * _3114)) * _2942)) + _3120));
            float _3177 = 1.0 / (1.0 + exp(-_2920.w));
            float3 _3185 = ((((_3134 + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_2968, _3111)), int2(0), _2997))), 0u).xyz * 1.0) * _3141)) + ((r_input_color.read(uint2(uint2(clamp(int2(uint2(_3028, _3111)), int2(0), _2997))), 0u).xyz * 1.0) * _3159)) / float3((((((((_2986 + _3016) + _3040) + _3063) + _3081) + _3099) + _3123) + _3141) + _3159)) * (1.0 - _3177)) + (float3(r_reprojected_color.read(uint2(_2655), 0u).xyz) * _3177);
            _1189[_2645] = _3185;
            _1190[_2645] = fast::clamp(_3185, float3(0.0), float3(64000.0));
        }
        uint2 _3189 = _1218 * uint2(2u);
        rw_recurrent_0.write(half4(_1188[0]), uint2((_3189 + uint2(_1095[0]))));
        rw_recurrent_0.write(half4(_1188[1]), uint2((_3189 + uint2(_1095[1]))));
        rw_recurrent_0.write(half4(_1188[2]), uint2((_3189 + uint2(_1095[2]))));
        rw_recurrent_0.write(half4(_1188[3]), uint2((_3189 + uint2(_1095[3]))));
        rw_history_color.write(_1189[0].xyzz, uint2((_3189 + uint2(_1095[0]))));
        rw_history_color.write(_1189[1].xyzz, uint2((_3189 + uint2(_1095[1]))));
        rw_history_color.write(_1189[2].xyzz, uint2((_3189 + uint2(_1095[2]))));
        rw_history_color.write(_1189[3].xyzz, uint2((_3189 + uint2(_1095[3]))));
        rw_mlsr_output_color.write(_1190[0].xyzz, uint2((_3189 + uint2(_1095[0]))));
        rw_mlsr_output_color.write(_1190[1].xyzz, uint2((_3189 + uint2(_1095[1]))));
        rw_mlsr_output_color.write(_1190[2].xyzz, uint2((_3189 + uint2(_1095[2]))));
        rw_mlsr_output_color.write(_1190[3].xyzz, uint2((_3189 + uint2(_1095[3]))));
        break;
    } while(false);
}

