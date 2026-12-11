import 'dart:ui';

import '../data/historical_event.dart';

enum Landform {
  valley,
  gorge,
  steppe,
  dunes,
  interfluve,
  foothills,
  oasis,
  town,
  forest,
  fort,
  camp,
  interior,
  memorial,
  mountains,
}

class SceneSite {
  const SceneSite(this.x, this.y, this.ru, this.kk, this.kind);
  final double x, y;
  final String ru, kk, kind;
}

class TerrainSpec {
  const TerrainSpec(
    this.form,
    this.ru,
    this.kk, {
    this.rivers = const [],
    this.sites = const [],
    this.seed = 1,
    this.source,
  });
  final Landform form;
  final String ru, kk;
  final List<List<(double, double)>> rivers;
  final List<SceneSite> sites;
  final int seed;
  final HistoricalSource? source;
}

const landscapeSources = {
  'orbulak': HistoricalSource(
    'Институт археологии. Исторический ландшафт Орбулака',
    'https://archaeology.kz/ru/heritages/62-orbulaq-shaiqasy-tarihi-landshaft',
  ),
  'bulanty': HistoricalSource(
    'Жумашев и др., 2025. Ландшафт казахско-ойратского конфликта в междуречье Буланты–Билеуты; предварительные результаты',
    'https://ejh.buketov.edu.kz/history-philosophy-vestnik/article/view/1539',
  ),
  'anyrakai': HistoricalSource(
    'Институт археологии. Исследования памятников Алматинской области, 2006. Историко-географические ориентиры Аныракая',
    'https://archaeology.kz/ru/expeditions/798-svod-pamyatnikov-istorii-i-kultury-almatinskoi-oblasti-issledovanie-pamyatnikov-istorii-v-',
  ),
  'tastobe': tastobeLandscapeSource,
  'turkestan': HistoricalSource(
    'UNESCO. Мавзолей Ходжи Ахмеда Ясави, XIV–XV вв.; архитектурный ориентир, не план церемонии',
    'https://whc.unesco.org/en/list/1103/',
  ),
  'isatay': HistoricalSource(
    'Институт истории и этнологии. Исатай Тайманулы: Нарын, Жайык и Акбулак',
    'https://iie.kz/?p=25111',
  ),
  'tobolsk': HistoricalSource(
    'Президентская библиотека. История строительства каменного кремля в Тобольске; для XVII века не воспроизводится его позднейший ансамбль',
    'https://www.prlib.ru/history/1296566',
  ),
};

// Normalized layouts explain regional geography. They are not surveyed plans
// or a DEM, and do not assert exact historic river channels or troop positions.
final storyTerrains = <String, TerrainSpec>{
  'desht': const TerrainSpec(
    Landform.steppe,
    'Восточный Дешт-и Кыпчак',
    'Шығыс Дешті Қыпшақ',
    seed: 3,
    sites: [SceneSite(.24, .32, 'Кочевья ≈', 'Көштер ≈', 'camp')],
  ),
  'chu': const TerrainSpec(
    Landform.valley,
    'Западное Жетысу · долины Шу и Таласа ≈',
    'Батыс Жетісу · Шу мен Талас аңғарлары ≈',
    seed: 8,
    rivers: [
      [(.03, .75), (.25, .64), (.44, .47), (.66, .50), (.96, .28)],
    ],
    sites: [
      SceneSite(.65, .52, 'Район Шу ≈', 'Шу өңірі ≈', 'camp'),
      SceneSite(.79, .18, 'Предгорья', 'Тау етегі', 'ridge'),
    ],
  ),
  'founders': const TerrainSpec(
    Landform.camp,
    'Раннее ханство · западное Жетысу ≈',
    'Алғашқы хандық · батыс Жетісу ≈',
    seed: 12,
    rivers: [
      [(.02, .82), (.35, .76), (.65, .86), (.98, .72)],
    ],
    sites: [
      SceneSite(
        .61,
        .41,
        'Новый центр власти ≈',
        'Жаңа билік орталығы ≈',
        'camp',
      ),
    ],
  ),
  'syganak': const TerrainSpec(
    Landform.oasis,
    'Сыгнак · присырдарьинский оазис ≈',
    'Сығанақ · Сыр бойы оазисі ≈',
    seed: 19,
    rivers: [
      [(0, .83), (.24, .72), (.48, .77), (.69, .91), (1, .78)],
    ],
    sites: [
      SceneSite(.73, .36, 'Сыгнак ≈', 'Сығанақ ≈', 'town'),
      SceneSite(
        .3,
        .82,
        'Сырдарья · русло условно',
        'Сырдария · арнасы шартты',
        'water',
      ),
    ],
  ),
  'syrland': const TerrainSpec(
    Landform.interfluve,
    'Города и степь Сырдарьи ≈',
    'Сырдария қалалары мен даласы ≈',
    seed: 23,
    rivers: [
      [(.1, 1), (.23, .74), (.38, .55), (.57, .34), (.87, 0)],
    ],
    sites: [
      SceneSite(.24, .66, 'Сырдарья', 'Сырдария', 'water'),
      SceneSite(.61, .35, 'Городские центры ≈', 'Қала орталықтары ≈', 'town'),
    ],
  ),
  'west': const TerrainSpec(
    Landform.steppe,
    'Западные степные районы ≈',
    'Батыс дала өңірлері ≈',
    seed: 31,
    rivers: [
      [(.81, 0), (.75, .31), (.83, .57), (.65, .79), (.61, 1)],
    ],
    sites: [SceneSite(.73, .28, 'Яик / Жайык ≈', 'Жайық ≈', 'water')],
  ),
  'tashkent': const TerrainSpec(
    Landform.oasis,
    'Ташкент и дороги Мавераннахра ≈',
    'Ташкент және Мауереннахр жолдары ≈',
    seed: 37,
    sites: [
      SceneSite(.27, .68, 'Ташкент ≈', 'Ташкент ≈', 'town'),
      SceneSite(.79, .27, 'К Самарканду ≈', 'Самарқанға ≈', 'road'),
    ],
  ),
  'samarkand': const TerrainSpec(
    Landform.town,
    'Самаркандский оазис ≈',
    'Самарқан оазисі ≈',
    seed: 41,
    rivers: [
      [(0, .18), (.3, .24), (.63, .12), (1, .22)],
    ],
    sites: [SceneSite(.54, .58, 'Самарканд ≈', 'Самарқан ≈', 'town')],
  ),
  'bukhara': const TerrainSpec(
    Landform.town,
    'Бухара · городская стена и оазис ≈',
    'Бұхара · қала қабырғасы мен оазис ≈',
    seed: 43,
    sites: [SceneSite(.73, .48, 'Бухара ≈', 'Бұхара ≈', 'town')],
  ),
  'turkestan': TerrainSpec(
    Landform.memorial,
    'Туркестан · архитектурный ориентир',
    'Түркістан · сәулеттік бағдар',
    seed: 47,
    source: landscapeSources['turkestan'],
    sites: const [
      SceneSite(.7, .34, 'Мавзолей Ясави', 'Ясауи кесенесі', 'mausoleum'),
      SceneSite(.4, .73, 'Городская среда ≈', 'Қала ортасы ≈', 'town'),
    ],
  ),
  'taukeCamp': const TerrainSpec(
    Landform.camp,
    'Хан и совет · место собрания неизвестно',
    'Хан мен кеңес · жиын орны белгісіз',
    seed: 51,
    sites: [SceneSite(.43, .4, 'Совет ≈', 'Кеңес ≈', 'camp')],
  ),
  'kasymLaw': const TerrainSpec(
    Landform.camp,
    'Обычное право · собрание, место неизвестно',
    'Әдет-ғұрып құқығы · жиын, орны белгісіз',
    seed: 57,
    sites: [
      SceneSite(
        .5,
        .42,
        'Общинный совет · иллюстрация',
        'Қауым кеңесі · көрнекілік',
        'felt',
      ),
    ],
  ),
  'esimLaw': const TerrainSpec(
    Landform.interior,
    'Нормы при Есиме · место не установлено',
    'Есім тұсындағы нормалар · орны анықталмаған',
    seed: 61,
  ),
  'taukeLaw': const TerrainSpec(
    Landform.interior,
    '«Жеті жарғы» · не подлинная рукопись',
    '«Жеті жарғы» · түпнұсқа қолжазба емес',
    seed: 67,
  ),
  'junggar': const TerrainSpec(
    Landform.mountains,
    'Джунгария · горы и межгорные долины ≈',
    'Жоңғария · таулар мен тауаралық аңғарлар ≈',
    seed: 71,
    rivers: [
      [(.12, 0), (.35, .33), (.51, .54), (.73, .65), (.95, 1)],
    ],
    sites: [SceneSite(.5, .5, 'Джунгария ≈', 'Жоңғария ≈', 'camp')],
  ),
  'captive': const TerrainSpec(
    Landform.camp,
    'Плен Абылая · обстановка иллюстративная',
    'Абылайдың тұтқында болуы · шартты көрініс',
    seed: 73,
    sites: [
      SceneSite(
        .7,
        .48,
        'Место содержания неизвестно',
        'Ұсталған орны белгісіз',
        'enclosure',
      ),
    ],
  ),
  'bulanty': TerrainSpec(
    Landform.interfluve,
    'Буланты–Белеуитты · район исследований ≈',
    'Бұланты–Білеуті · зерттеу өңірі ≈',
    seed: 79,
    source: landscapeSources['bulanty'],
    rivers: const [
      [(0, .18), (.27, .25), (.46, .16), (.73, .28), (1, .23)],
      [(0, .81), (.27, .7), (.53, .8), (.8, .71), (1, .88)],
    ],
    sites: const [
      SceneSite(.19, .18, 'Буланты ≈', 'Бұланты ≈', 'water'),
      SceneSite(.72, .75, 'Белеуитты ≈', 'Білеуті ≈', 'water'),
      SceneSite(.74, .35, 'Низкие сопки ≈', 'Аласа шоқылар ≈', 'ridge'),
    ],
  ),
  'anyrakai': TerrainSpec(
    Landform.foothills,
    'Аныракай · предгорья и сухая равнина ≈',
    'Аңырақай · тау етегі мен құрғақ жазық ≈',
    seed: 83,
    source: landscapeSources['anyrakai'],
    sites: const [
      SceneSite(.72, .23, 'Чу-Илийские горы ≈', 'Шу-Іле таулары ≈', 'ridge'),
      SceneSite(.25, .73, 'Равнинные участки ≈', 'Жазық бөліктер ≈', 'plain'),
    ],
  ),
  'southExodus': const TerrainSpec(
    Landform.valley,
    'Юг и Жетысу · разные потоки переселения ≈',
    'Оңтүстік пен Жетісу · әртүрлі көшу ағындары ≈',
    seed: 89,
    rivers: [
      [(.9, 0), (.71, .3), (.74, .6), (.52, 1)],
    ],
    sites: [
      SceneSite(.8, .32, 'Жетысу ≈', 'Жетісу ≈', 'camp'),
      SceneSite(
        .22,
        .76,
        'К среднеазиатским городам ≈',
        'Орта Азия қалаларына ≈',
        'road',
      ),
    ],
  ),
  'devastation': const TerrainSpec(
    Landform.dunes,
    'Потеря кочевий и хозяйства · условная сцена',
    'Көш пен шаруашылықтан айырылу · шартты көрініс',
    seed: 97,
    sites: [
      SceneSite(
        .67,
        .57,
        'Покинутые стоянки ≈',
        'Тасталған қоныстар ≈',
        'abandoned',
      ),
    ],
  ),
  'naryn': TerrainSpec(
    Landform.dunes,
    'Нарынские пески · Букеевская Орда ≈',
    'Нарын құмы · Бөкей Ордасы ≈',
    seed: 101,
    source: landscapeSources['isatay'],
    sites: const [
      SceneSite(.27, .62, 'Кочевья Нарына ≈', 'Нарын көштері ≈', 'camp'),
    ],
  ),
  'stavka': const TerrainSpec(
    Landform.camp,
    'Ставка Жангира · расположение условное',
    'Жәңгір ордасы · орналасуы шартты',
    seed: 103,
    sites: [SceneSite(.72, .38, 'Ханская ставка ≈', 'Хан ордасы ≈', 'house')],
  ),
  'tastobe': TerrainSpec(
    Landform.steppe,
    'Тастобе · открытая осенняя степь ≈',
    'Тастөбе · ашық күзгі дала ≈',
    seed: 107,
    source: landscapeSources['tastobe'],
    sites: const [
      SceneSite(.75, .22, 'Район Тастобе ≈', 'Тастөбе өңірі ≈', 'ridge'),
    ],
  ),
  'uralWinter': TerrainSpec(
    Landform.forest,
    'Жайык · переход в декабре 1837 ≈',
    'Жайық · 1837 жылғы желтоқсанда өту ≈',
    seed: 109,
    source: landscapeSources['isatay'],
    rivers: const [
      [(.52, 0), (.44, .27), (.51, .55), (.39, .78), (.47, 1)],
    ],
    sites: const [
      SceneSite(
        .46,
        .2,
        'Жайык · зимний вид условный',
        'Жайық · қысқы көрініс шартты',
        'water',
      ),
    ],
  ),
  'akbulak': TerrainSpec(
    Landform.valley,
    'Акбулак · речная долина ≈',
    'Ақбұлақ · өзен аңғары ≈',
    seed: 113,
    source: landscapeSources['isatay'],
    rivers: const [
      [(.08, 0), (.25, .26), (.47, .4), (.54, .69), (.81, 1)],
    ],
    sites: const [SceneSite(.44, .3, 'Акбулак ≈', 'Ақбұлақ ≈', 'water')],
  ),
  'ural': const TerrainSpec(
    Landform.forest,
    'Яик / Жайык · пограничье ≈',
    'Жайық · шекара маңы ≈',
    seed: 127,
    rivers: [
      [(0, .45), (.2, .55), (.45, .36), (.72, .58), (1, .48)],
    ],
    sites: [
      SceneSite(
        .73,
        .3,
        'Пограничные посты ≈',
        'Шекара бекеттері ≈',
        'woodfort',
      ),
    ],
  ),
  'esil': const TerrainSpec(
    Landform.steppe,
    'Северная степь · бассейн Есиля ≈',
    'Солтүстік дала · Есіл алабы ≈',
    seed: 131,
    rivers: [
      [(.12, 1), (.3, .7), (.29, .42), (.56, .18), (.88, 0)],
    ],
    sites: [SceneSite(.42, .27, 'Есиль ≈', 'Есіл ≈', 'water')],
  ),
  'akmola': const TerrainSpec(
    Landform.fort,
    'Акмолинское укрепление · схема ≈',
    'Ақмола бекінісі · сызба ≈',
    seed: 137,
    rivers: [
      [(.02, .8), (.26, .67), (.58, .8), (.97, .62)],
    ],
    sites: [
      SceneSite(
        .71,
        .39,
        'Акмолинское укрепление ≈',
        'Ақмола бекінісі ≈',
        'woodfort',
      ),
    ],
  ),
  'khanCamp': const TerrainSpec(
    Landform.camp,
    'Съезд 1841 года · точное место неизвестно',
    '1841 жылғы жиын · нақты орны белгісіз',
    seed: 139,
    sites: [
      SceneSite(
        .52,
        .47,
        'Избрание Кенесары · условная сцена',
        'Кенесарыны сайлау · шартты көрініс',
        'felt',
      ),
    ],
  ),
  'karatau': const TerrainSpec(
    Landform.foothills,
    'Южные районы · предгорные пути ≈',
    'Оңтүстік өңірлер · тау бөктеріндегі жолдар ≈',
    seed: 149,
    sites: [SceneSite(.79, .21, 'Предгорья ≈', 'Тау бөктері ≈', 'ridge')],
  ),
  'kyrgyz': const TerrainSpec(
    Landform.mountains,
    'Кыргызские земли · горные районы ≈',
    'Қырғыз жері · таулы өңірлер ≈',
    seed: 151,
    rivers: [
      [(.52, 0), (.36, .25), (.53, .51), (.42, .75), (.66, 1)],
    ],
    sites: [SceneSite(.74, .19, 'Горный район ≈', 'Таулы өңір ≈', 'ridge')],
  ),
  'sairam': const TerrainSpec(
    Landform.oasis,
    'Сайрам · оазис и укреплённый город ≈',
    'Сайрам · оазис және бекіністі қала ≈',
    seed: 157,
    rivers: [
      [(.17, 0), (.25, .4), (.15, .71), (.34, 1)],
    ],
    sites: [SceneSite(.62, .49, 'Сайрам ≈', 'Сайрам ≈', 'town')],
  ),
  'moscow': const TerrainSpec(
    Landform.fort,
    'Москва конца XVI века · условный городской план',
    'XVI ғасыр соңындағы Мәскеу · шартты қала жоспары',
    seed: 163,
    rivers: [
      [(0, .66), (.3, .72), (.53, .58), (.76, .77), (1, .73)],
    ],
    sites: [
      SceneSite(
        .67,
        .35,
        'Московский двор · ориентир',
        'Мәскеу сарайы · бағдар',
        'stonefort',
      ),
    ],
  ),
  'tobolsk': TerrainSpec(
    Landform.forest,
    'Тобольск XVII века · без позднейшего ансамбля',
    'XVII ғасырдағы Тобыл · кейінгі ансамбльсіз',
    seed: 167,
    source: landscapeSources['tobolsk'],
    rivers: const [
      [(.2, 0), (.3, .37), (.44, .57), (.37, .83), (.57, 1)],
      [(1, .5), (.74, .65), (.44, .57)],
    ],
    sites: const [
      SceneSite(
        .64,
        .3,
        'Тобольская администрация ≈',
        'Тобыл әкімшілігі ≈',
        'woodfort',
      ),
    ],
  ),
  'letterRoad': const TerrainSpec(
    Landform.steppe,
    'Дипломатические связи · региональная схема',
    'Дипломатиялық байланыстар · өңірлік сызба',
    seed: 173,
    sites: [
      SceneSite(.19, .7, 'Казахская степь', 'Қазақ даласы', 'camp'),
      SceneSite(.83, .26, 'Принимающая сторона', 'Қабылдаушы жақ', 'woodfort'),
    ],
  ),
  'manitobe': const TerrainSpec(
    Landform.camp,
    'Манитобе · район Шет-Ыргыза ≈',
    'Мәнітөбе · Шет-Ырғыз өңірі ≈',
    seed: 179,
    rivers: [
      [(.12, .9), (.41, .76), (.71, .84), (.94, .68)],
    ],
    sites: [
      SceneSite(.57, .4, 'Ставка Абулхаира ≈', 'Әбілқайыр ордасы ≈', 'camp'),
    ],
  ),
  'orbulak': TerrainSpec(
    Landform.gorge,
    'Орбулак · горный проход, рельеф приблизительный',
    'Орбұлақ · тау өткелі, жер бедері шамаланған',
    seed: 181,
    source: landscapeSources['orbulak'],
    sites: const [
      SceneSite(.16, .19, 'Горные склоны ≈', 'Тау беткейлері ≈', 'ridge'),
      SceneSite(.76, .78, 'Боковые склоны ≈', 'Бүйір беткейлер ≈', 'ridge'),
    ],
  ),
};

class StoryShot {
  const StoryShot(
    this.setting,
    this.first,
    this.second, {
    this.centre = (.5, .48),
    this.symbol = 'riders',
    this.supporting = false,
  });
  final String setting, symbol;
  final bool supporting;
  final List<(double, double)> first, second;
  final (double, double) centre;
  Offset at(List<(double, double)> track, double phase) {
    if (track.length == 1) return Offset(track.first.$1, track.first.$2);
    final position = phase.clamp(0.0, 1.0) * (track.length - 1);
    final i = position.floor().clamp(0, track.length - 2), t = position - i;
    Offset p(int n) => Offset(
      track[n.clamp(0, track.length - 1)].$1,
      track[n.clamp(0, track.length - 1)].$2,
    );
    if (track.length == 2) return Offset.lerp(p(0), p(1), t)!;
    final a = p(i - 1), b = p(i), c = p(i + 1), d = p(i + 2);
    final at =
        (b * 2 +
            (c - a) * t +
            (a * 2 - b * 5 + c * 4 - d) * (t * t) +
            (-a + b * 3 - c * 3 + d) * (t * t * t)) *
        .5;
    return Offset(at.dx.clamp(.02, .98), at.dy.clamp(.02, .98));
  }
}

// Each chapter is staged independently. Paths are explanatory, not verified
// military manoeuvres; uncertainty remains visible on every scene.
const storyShots = <String, List<StoryShot>>{
  'foundation': [
    StoryShot(
      'desht',
      [(.21, .56), (.3, .53)],
      [(.52, .28)],
      symbol: 'council',
    ),
    StoryShot(
      'chu',
      [(.12, .67), (.33, .6), (.5, .43), (.65, .52)],
      [(.8, .54)],
      symbol: 'caravan',
    ),
    StoryShot(
      'founders',
      [(.16, .62), (.35, .5)],
      [(.83, .59), (.67, .5)],
      centre: (.51, .44),
      symbol: 'felt',
    ),
  ],
  'shaibani-1510': [
    StoryShot('syrland', [(.3, .7)], [(.73, .25)]),
    StoryShot('syganak', [(.14, .4), (.3, .48)], [(.88, .73)]),
    StoryShot('syganak', [(.39, .41), (.53, .49)], [(.88, .68), (.69, .59)]),
    StoryShot('syrland', [(.4, .49)], [(.66, .57), (.84, .76), (.94, .85)]),
    StoryShot('syganak', [(.54, .4)], [(.88, .8)], symbol: 'banner'),
  ],
  'kasym-period': [
    StoryShot(
      'syrland',
      [(.11, .8), (.28, .61)],
      [(.78, .17), (.6, .36)],
      centre: (.43, .48),
    ),
    StoryShot(
      'founders',
      [(.25, .66), (.42, .55)],
      [(.76, .62), (.64, .53)],
      centre: (.55, .42),
      symbol: 'council',
    ),
    StoryShot(
      'syganak',
      [(.21, .69), (.49, .55)],
      [(.76, .4)],
      symbol: 'caravan',
    ),
  ],
  'haknazar-period': [
    StoryShot('west', [(.16, .29)], [(.57, .74)]),
    StoryShot(
      'west',
      [(.16, .66), (.35, .49), (.58, .36)],
      [(.81, .29), (.62, .38)],
      symbol: 'caravan',
    ),
    StoryShot(
      'syrland',
      [(.29, .7), (.48, .55)],
      [(.65, .34)],
      symbol: 'banner',
    ),
  ],
  'tauekel-1598': [
    StoryShot('tashkent', [(.2, .72)], [(.78, .3)]),
    StoryShot(
      'samarkand',
      [(.11, .78), (.35, .7), (.54, .58)],
      [(.8, .42)],
      symbol: 'caravan',
    ),
    StoryShot('bukhara', [(.12, .47), (.32, .45), (.51, .5)], [(.73, .48)]),
    StoryShot('tashkent', [(.78, .26), (.52, .48), (.27, .68)], [(.89, .19)]),
    StoryShot('tashkent', [(.27, .66)], [(.73, .26)], symbol: 'letter'),
  ],
  'esim-1628': [
    StoryShot('sairam', [(.21, .65)], [(.72, .47)], symbol: 'banner'),
    StoryShot('turkestan', [(.43, .64)], [(.77, .61)], symbol: 'memorial'),
    StoryShot('esimLaw', [(.28, .65)], [(.72, .65)], symbol: 'scroll'),
  ],
  'tauke-1680': [
    StoryShot('turkestan', [(.24, .69)], [(.71, .51)], symbol: 'banner'),
    StoryShot(
      'taukeCamp',
      [(.15, .7), (.31, .51)],
      [(.8, .67), (.6, .5)],
      centre: (.44, .4),
      symbol: 'council',
    ),
    StoryShot('syrland', [(.25, .69)], [(.71, .26)], symbol: 'banner'),
  ],
  'abylai-1743': [
    StoryShot('junggar', [(.23, .64)], [(.79, .32)]),
    StoryShot('captive', [(.69, .48)], [(.82, .4)], symbol: 'prisoner'),
    StoryShot(
      'letterRoad',
      [(.14, .67), (.39, .49), (.7, .3)],
      [(.84, .26)],
      symbol: 'letter',
    ),
    StoryShot(
      'junggar',
      [(.71, .54), (.55, .46), (.35, .61), (.16, .72)],
      [(.83, .36)],
      symbol: 'caravan',
    ),
    StoryShot('esil', [(.3, .64)], [(.75, .39)], symbol: 'banner'),
  ],
  'abylai-1771': [
    StoryShot(
      'turkestan',
      [(.16, .71), (.36, .63)],
      [(.87, .7), (.73, .59)],
      symbol: 'council',
    ),
    StoryShot(
      'turkestan',
      [(.39, .68), (.48, .6)],
      [(.78, .68), (.66, .58)],
      centre: (.57, .56),
      symbol: 'felt',
    ),
    StoryShot('esil', [(.31, .66)], [(.72, .32)], symbol: 'banner'),
  ],
  'kasym-law': [
    StoryShot('syganak', [(.21, .65)], [(.68, .52)], symbol: 'council'),
    StoryShot(
      'kasymLaw',
      [(.26, .62)],
      [(.74, .62)],
      centre: (.5, .45),
      symbol: 'scroll',
    ),
    StoryShot(
      'syrland',
      [(.17, .75), (.36, .6)],
      [(.74, .27)],
      symbol: 'caravan',
    ),
  ],
  'esim-law': [
    StoryShot('sairam', [(.16, .6)], [(.69, .62)], symbol: 'council'),
    StoryShot(
      'esimLaw',
      [(.2, .65)],
      [(.79, .65)],
      centre: (.48, .43),
      symbol: 'scroll',
    ),
    StoryShot('turkestan', [(.29, .68)], [(.73, .64)], symbol: 'banner'),
  ],
  'zheti-zhargy': [
    StoryShot(
      'taukeCamp',
      [(.18, .71), (.3, .53)],
      [(.8, .66), (.62, .52)],
      centre: (.46, .41),
      symbol: 'council',
    ),
    StoryShot(
      'taukeLaw',
      [(.22, .68)],
      [(.76, .68)],
      centre: (.5, .42),
      symbol: 'scroll',
    ),
    StoryShot(
      'taukeCamp',
      [(.3, .59), (.2, .78)],
      [(.64, .58), (.86, .75)],
      symbol: 'council',
    ),
  ],
  'dzungar-1635': [
    StoryShot('junggar', [(.12, .74)], [(.76, .36)]),
    StoryShot(
      'junggar',
      [(.14, .7), (.3, .56)],
      [(.77, .33), (.58, .45)],
      centre: (.44, .49),
      symbol: 'council',
    ),
    StoryShot('anyrakai', [(.25, .67)], [(.77, .3)], symbol: 'banner'),
  ],
  'embassy-1594': [
    StoryShot(
      'letterRoad',
      [(.18, .72), (.45, .47), (.8, .28)],
      [(.83, .26)],
      symbol: 'caravan',
    ),
    StoryShot(
      'moscow',
      [(.16, .56), (.38, .49), (.59, .4)],
      [(.72, .35)],
      centre: (.62, .4),
      symbol: 'letter',
    ),
    StoryShot(
      'letterRoad',
      [(.82, .27), (.51, .45), (.2, .7)],
      [(.18, .73)],
      symbol: 'letter',
    ),
  ],
  'envoy-1595': [
    StoryShot(
      'moscow',
      [(.71, .35), (.53, .49)],
      [(.75, .34)],
      symbol: 'letter',
    ),
    StoryShot(
      'letterRoad',
      [(.82, .26), (.55, .44), (.19, .7)],
      [(.17, .72)],
      symbol: 'caravan',
    ),
    StoryShot(
      'taukeCamp',
      [(.16, .71), (.3, .55)],
      [(.61, .45)],
      centre: (.44, .43),
      symbol: 'letter',
    ),
  ],
  'tauke-letter-1687': [
    StoryShot('taukeCamp', [(.23, .64)], [(.69, .56)], symbol: 'letter'),
    StoryShot(
      'tobolsk',
      [(.14, .8), (.35, .61), (.56, .38)],
      [(.72, .29)],
      centre: (.61, .44),
      symbol: 'letter',
    ),
    StoryShot(
      'letterRoad',
      [(.24, .68), (.51, .48)],
      [(.83, .26)],
      symbol: 'caravan',
    ),
  ],
  'tobolsk-1697': [
    StoryShot('west', [(.14, .7), (.36, .47)], [(.8, .3)], symbol: 'caravan'),
    StoryShot(
      'tobolsk',
      [(.31, .76), (.49, .55), (.6, .38)],
      [(.74, .26)],
      centre: (.64, .46),
      symbol: 'letter',
    ),
    StoryShot(
      'tobolsk',
      [(.54, .46), (.38, .63), (.21, .78)],
      [(.74, .28)],
      symbol: 'caravan',
    ),
  ],
  'abylai-1778': [
    StoryShot('esil', [(.3, .6)], [(.77, .34)], symbol: 'letter'),
    StoryShot(
      'letterRoad',
      [(.75, .3), (.53, .45), (.27, .67)],
      [(.85, .25)],
      symbol: 'letter',
    ),
    StoryShot('esil', [(.29, .62)], [(.79, .36)], symbol: 'banner'),
  ],
  'aqtaban': [
    StoryShot('southExodus', [(.69, .34)], [(.88, .18)]),
    StoryShot(
      'devastation',
      [(.7, .45), (.5, .6)],
      [(.89, .26)],
      symbol: 'caravan',
    ),
    StoryShot(
      'southExodus',
      [(.79, .31), (.62, .48), (.46, .61), (.22, .76)],
      [(.9, .23)],
      symbol: 'caravan',
    ),
    StoryShot(
      'devastation',
      [(.45, .63), (.24, .76)],
      [(.74, .29)],
      symbol: 'caravan',
    ),
    StoryShot('southExodus', [(.25, .71)], [(.74, .31)], symbol: 'memorial'),
  ],
  'bulanty': [
    StoryShot('bulanty', [(.18, .6)], [(.8, .39)]),
    StoryShot(
      'bulanty',
      [(.11, .58), (.28, .48)],
      [(.22, .87), (.36, .64)],
      centre: (.33, .54),
      supporting: true,
    ),
    StoryShot('bulanty', [(.3, .53), (.46, .5)], [(.79, .43), (.6, .49)]),
    StoryShot(
      'bulanty',
      [(.42, .5)],
      [(.74, .48), (.89, .57)],
      symbol: 'banner',
    ),
    StoryShot('bulanty', [(.38, .54)], [(.84, .47)], symbol: 'memorial'),
  ],
  'anyrakai': [
    StoryShot('anyrakai', [(.19, .76)], [(.81, .39)]),
    StoryShot(
      'anyrakai',
      [(.14, .8), (.32, .65), (.4, .58)],
      [(.58, .87), (.5, .69)],
      centre: (.45, .61),
      supporting: true,
    ),
    StoryShot('anyrakai', [(.34, .62), (.45, .52)], [(.82, .49), (.62, .48)]),
    StoryShot(
      'anyrakai',
      [(.47, .55)],
      [(.72, .43), (.88, .32)],
      symbol: 'banner',
    ),
    StoryShot('anyrakai', [(.38, .63)], [(.8, .42)], symbol: 'memorial'),
  ],
  'abulkhair-oath-1731': [
    StoryShot(
      'letterRoad',
      [(.19, .7), (.51, .49), (.81, .27)],
      [(.83, .25)],
      symbol: 'letter',
    ),
    StoryShot(
      'manitobe',
      [(.85, .68), (.68, .55)],
      [(.49, .47)],
      centre: (.58, .46),
      symbol: 'letter',
    ),
    StoryShot(
      'manitobe',
      [(.33, .59), (.44, .54)],
      [(.79, .68), (.68, .55)],
      centre: (.57, .4),
      symbol: 'council',
    ),
  ],
  'syrym-1783': [
    StoryShot('ural', [(.17, .8), (.3, .65)], [(.79, .25)]),
    StoryShot(
      'west',
      [(.18, .68), (.34, .53)],
      [(.68, .54)],
      centre: (.51, .46),
      symbol: 'council',
    ),
    StoryShot(
      'ural',
      [(.24, .7), (.48, .52)],
      [(.76, .29)],
      centre: (.6, .42),
      symbol: 'letter',
    ),
    StoryShot('ural', [(.25, .71), (.48, .55)], [(.78, .27), (.62, .37)]),
    StoryShot(
      'west',
      [(.37, .62), (.17, .78)],
      [(.74, .38)],
      symbol: 'caravan',
    ),
  ],
  'kenesary-1837': [
    StoryShot('esil', [(.11, .76), (.29, .61)], [(.72, .31)]),
    StoryShot('akmola', [(.13, .42), (.32, .4), (.53, .42)], [(.72, .39)]),
    StoryShot(
      'khanCamp',
      [(.22, .69), (.4, .56)],
      [(.81, .68), (.64, .57)],
      centre: (.52, .47),
      symbol: 'felt',
    ),
    StoryShot(
      'letterRoad',
      [(.2, .71), (.5, .46)],
      [(.83, .27)],
      centre: (.61, .44),
      symbol: 'letter',
    ),
    StoryShot(
      'karatau',
      [(.14, .73), (.36, .62), (.53, .4), (.78, .51)],
      [(.87, .28)],
      symbol: 'caravan',
    ),
    StoryShot('kyrgyz', [(.33, .66)], [(.72, .32)], symbol: 'memorial'),
  ],
  'kenesary-khan-1841': [
    StoryShot('esil', [(.16, .72), (.34, .57)], [(.71, .3)], symbol: 'council'),
    StoryShot(
      'khanCamp',
      [(.22, .69), (.4, .56)],
      [(.81, .68), (.64, .57)],
      centre: (.52, .47),
      symbol: 'felt',
    ),
    StoryShot('karatau', [(.3, .67)], [(.75, .28)], symbol: 'banner'),
  ],
  'isatay-1836': [
    StoryShot(
      'naryn',
      [(.12, .71), (.29, .58)],
      [(.72, .28)],
      symbol: 'council',
    ),
    StoryShot(
      'stavka',
      [(.13, .7), (.34, .61), (.52, .49)],
      [(.74, .4)],
      centre: (.63, .51),
      symbol: 'letter',
    ),
    StoryShot('tastobe', [(.35, .6)], [(.8, .4)]),
    StoryShot(
      'uralWinter',
      [(.16, .65), (.35, .56), (.56, .48), (.8, .39)],
      [(.19, .82)],
      symbol: 'caravan',
    ),
    StoryShot('akbulak', [(.16, .72), (.3, .6)], [(.74, .3)]),
    StoryShot('akbulak', [(.37, .58)], [(.78, .32)]),
  ],
  'sairam-1684': [
    StoryShot('sairam', [(.58, .5)], [(.88, .77)]),
    StoryShot('sairam', [(.59, .49)], [(.9, .74), (.77, .6), (.72, .52)]),
    StoryShot(
      'sairam',
      [(.35, .64), (.15, .82)],
      [(.67, .51)],
      symbol: 'memorial',
    ),
  ],
  'akmola-1838': [
    StoryShot('esil', [(.19, .7), (.34, .54)], [(.74, .32)]),
    StoryShot('akmola', [(.12, .46), (.31, .44), (.53, .43)], [(.72, .39)]),
    StoryShot(
      'akmola',
      [(.49, .51), (.26, .67)],
      [(.71, .39)],
      symbol: 'banner',
    ),
  ],
};

StoryShot shotFor(String eventId, int stage) => storyShots[eventId]![stage];
