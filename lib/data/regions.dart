class KazakhstanRegion {
  const KazakhstanRegion(
    this.id,
    this.nameRu,
    this.nameKk,
    this.latitude,
    this.longitude, {
    this.city = false,
  });
  final String id, nameRu, nameKk;
  final bool city;
  final double latitude, longitude;
  String name(bool kk) => kk ? nameKk : nameRu;
}

// Modern administrative names are a browsing aid, not historical borders.
// Bureau of National Statistics, 1 July 2026: 17 regions and 3 republican cities.
const kazakhstanRegions = <KazakhstanRegion>[
  KazakhstanRegion("abai", "Абайская область", "Абай облысы", 50.4, 80.25),
  KazakhstanRegion(
    "akmola",
    "Акмолинская область",
    "Ақмола облысы",
    53.28,
    69.4,
  ),
  KazakhstanRegion(
    "aktobe",
    "Актюбинская область",
    "Ақтөбе облысы",
    50.28,
    57.17,
  ),
  KazakhstanRegion(
    "almaty-region",
    "Алматинская область",
    "Алматы облысы",
    43.9,
    77.06,
  ),
  KazakhstanRegion(
    "atyrau",
    "Атырауская область",
    "Атырау облысы",
    47.11,
    51.92,
  ),
  KazakhstanRegion(
    "west",
    "Западно-Казахстанская область",
    "Батыс Қазақстан облысы",
    51.23,
    51.37,
  ),
  KazakhstanRegion(
    "east",
    "Восточно-Казахстанская область",
    "Шығыс Қазақстан облысы",
    49.95,
    82.61,
  ),
  KazakhstanRegion(
    "zhambyl",
    "Жамбылская область",
    "Жамбыл облысы",
    42.9,
    71.37,
  ),
  KazakhstanRegion(
    "zhetysu",
    "Жетысуская область",
    "Жетісу облысы",
    45.02,
    78.37,
  ),
  KazakhstanRegion(
    "karaganda",
    "Карагандинская область",
    "Қарағанды облысы",
    49.8,
    73.1,
  ),
  KazakhstanRegion(
    "kostanay",
    "Костанайская область",
    "Қостанай облысы",
    53.22,
    63.63,
  ),
  KazakhstanRegion(
    "kyzylorda",
    "Кызылординская область",
    "Қызылорда облысы",
    44.85,
    65.5,
  ),
  KazakhstanRegion(
    "mangystau",
    "Мангистауская область",
    "Маңғыстау облысы",
    43.65,
    51.17,
  ),
  KazakhstanRegion(
    "pavlodar",
    "Павлодарская область",
    "Павлодар облысы",
    52.29,
    76.95,
  ),
  KazakhstanRegion(
    "north",
    "Северо-Казахстанская область",
    "Солтүстік Қазақстан облысы",
    54.87,
    69.14,
  ),
  KazakhstanRegion(
    "turkistan",
    "Туркестанская область",
    "Түркістан облысы",
    43.3,
    68.27,
  ),
  KazakhstanRegion("ulytau", "Область Улытау", "Ұлытау облысы", 47.8, 67.7),
  KazakhstanRegion("astana", "Астана", "Астана", 51.17, 71.43, city: true),
  KazakhstanRegion("almaty-city", "Алматы", "Алматы", 43.24, 76.94, city: true),
  KazakhstanRegion("shymkent", "Шымкент", "Шымкент", 42.3, 69.6, city: true),
];
