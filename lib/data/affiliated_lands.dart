import 'package:latlong2/latlong.dart';

import 'historical_event.dart';

/// An approximate area for a recorded political relationship or grant.
class AffiliatedLand {
  const AffiliatedLand(
    this.id,
    this.nameRu,
    this.nameKk,
    this.nameEn,
    this.points, {
    required this.start,
    required this.end,
    required this.relationRu,
    required this.relationKk,
    required this.relationEn,
    required this.source,
    this.grant = false,
    this.disputed = false,
  });

  final String id, nameRu, nameKk, nameEn;
  final List<LatLng> points;
  final bool grant, disputed;
  final int start, end;
  final String relationRu, relationKk, relationEn;
  final HistoricalSource source;

  String get years => start == end ? '$start' : '$start–$end';

  String relation(bool kazakh, {bool english = false}) => english
      ? relationEn
      : kazakh
      ? relationKk
      : relationRu;

  String name(bool kazakh, {bool english = false}) => english
      ? nameEn
      : kazakh
      ? nameKk
      : nameRu;
}

// The historical overview locates the affected Nogai uluses on the left bank
// of the Yaik and toward the Emba. These vertices are a schematic, not a trace
// of a surveyed or published boundary.
const _nogaiUluses = AffiliatedLand(
  'nogai-yaik-emba',
  'Часть ногайских улусов',
  'Ноғай ұлыстарының бір бөлігі',
  'Some Nogai uluses',
  [
    LatLng(47.3, 52.3),
    LatLng(48.3, 51.7),
    LatLng(49.3, 52.2),
    LatLng(50.2, 52.7),
    LatLng(50.5, 54.1),
    LatLng(49.4, 55.8),
    LatLng(48.0, 55.7),
    LatLng(47.3, 54.6),
  ],
  start: 1570,
  end: 1580,
  relationRu: 'Часть ногайских улусов признала власть Хақназара. В источнике названы земли у левого берега Яика и в направлении Эмбы. Точный срок зависимости каждого улуса неизвестен.',
  relationKk: 'Ноғай ұлыстарының бір бөлігі Хақназар билігін мойындады. Деректе Жайықтың сол жағалауы мен Жем бағыты аталады. Әр ұлыстың тәуелділік мерзімі нақты белгісіз.',
  relationEn: 'Some Nogai uluses came under Haqnazar’s authority. The account names the left bank of the Yaik and lands toward the Emba. Individual periods of dependence are uncertain.',
  source: HistoricalSource(
    'Исторический обзор Казахского ханства, с. 115',
    'https://e-history.kz/storage/upload/library_ru_files/iblock/129/129316330b69485c7c5fbdf5f2193e2e.pdf#page=115',
  ),
);

const _khujandGrant = AffiliatedLand(
  'khujand-grant',
  'Худжандский удел Шигая',
  'Шығайдың Ходжент иелігі',
  'Shigai’s Khujand grant',
  [
    LatLng(40.12, 69.2),
    LatLng(40.38, 69.17),
    LatLng(40.51, 69.5),
    LatLng(40.41, 69.88),
    LatLng(40.12, 69.97),
    LatLng(40.03, 69.54),
  ],
  start: 1581,
  end: 1581,
  relationRu: 'Абдаллах II пожаловал Шигаю земли Худжанда как икта. Карточка показывает пожалование Шигаю со стороны шейбанидского правителя.',
  relationKk: 'ІІ Абдаллах Шығайға Ходжент жерін иқта ретінде берді. Иелікті Шайбани билеушісі Шығайға сыйлаған.',
  relationEn: 'The Shaybanid ruler Abdallah II granted the lands of Khujand to Shigai as an iqta.',
  source: HistoricalSource(
    'Хафиз-и Таныш. Абдулла-наме',
    'https://www.vostlit.info/Texts/rus9/Buchari3/text1.phtml',
  ),
  grant: true,
);

const _kyrgyzRelation = AffiliatedLand(
  'north-kyrgyz',
  'Часть северных кыргызских племён',
  'Солтүстік қырғыз тайпаларының бір бөлігі',
  'Some northern Kyrgyz groups',
  [
    LatLng(42.02, 74.75),
    LatLng(42.55, 74.77),
    LatLng(42.88, 76.15),
    LatLng(42.68, 78.55),
    LatLng(42.17, 78.7),
    LatLng(41.96, 76.64),
  ],
  start: 1582,
  end: 1598,
  disputed: true,
  relationRu: 'Поддерживали Тауекеля. Н. Атыгаев описывает признание власти казахского хана; в историографии есть и трактовка военного союза. Известны эпизоды 1582 и 1598 годов.',
  relationKk: 'Тәуекелді қолдаған. Н. Атығаев қазақ ханының билігін мойындағанын жазады. Әскери одақ деген түсіндірме де бар. 1582 және 1598 жылдардағы оқиғалар белгілі.',
  relationEn: 'These groups supported Tauekel. Atygayev describes recognition of his rule, while another interpretation treats the relationship as a military alliance. Support is reported in 1582 and 1598.',
  source: HistoricalSource(
    'Н. А. Атыгаев. Из истории казахско-кыргызских отношений в XVI в. (2024), с. 70–71',
    'https://bolshoy-altay.asu.ru/upload/iblock/548/xm3ibs4xmhjaqgqhwgvl69209agr5uhx/Atygaev-N.A.-Iz-istorii-kazakhsko_kyrgyzskikh-otnosheniy-v-XVI-v..pdf',
  ),
);

const _oiratRelation = AffiliatedLand(
  'nearby-oirats',
  'Часть соседних ойратских групп',
  'Көршілес ойрат топтарының бір бөлігі',
  'Some nearby Oirat groups',
  [
    LatLng(47.1, 82.4),
    LatLng(47.6, 82.0),
    LatLng(48.6, 83.0),
    LatLng(48.7, 85.1),
    LatLng(47.9, 85.8),
    LatLng(47.2, 85),
  ],
  start: 1594,
  end: 1594,
  disputed: true,
  relationRu: 'Посол Кул-Мухаммед сообщил, что Тауекель поставил своего брата Шах-Мухаммеда править соседними ойратами. Объём и срок этой власти в записи не указаны. Зайсан и Алтай здесь служат общим ориентиром.',
  relationKk: 'Елші Құл-Мұхаммед Тәуекелдің інісі Шах-Мұхаммедті көршілес ойраттарға билеуші етіп қойғанын хабарлаған. Биліктің ауқымы мен мерзімі көрсетілмеген. Зайсан мен Алтай — жалпы бағдар.',
  relationEn: 'The envoy Qul-Muhammad reported that Tauekel installed his brother Shah-Muhammad over nearby Oirats. The extent and duration of that authority are unspecified. Zaysan and the Altai are broad geographic references.',
  source: HistoricalSource(
    'Казахско-русские отношения. Запись беседы Кул-Мухаммеда с Ураз-Мухаммедом, 1594',
    'https://www.vostlit.info/Texts/Dokumenty/M.Asien/XVI/1580-1600/Kazach_rus_16_18/1-20/1.htm',
  ),
);

const _affiliatedLands = [
  _nogaiUluses,
  _khujandGrant,
  _kyrgyzRelation,
  _oiratRelation,
];

List<AffiliatedLand> affiliatedLandsForYear(int? year) => [
  if (year != null)
    for (final land in _affiliatedLands)
      if (year >= land.start && year <= land.end) land,
];
