import '../data/historical_event.dart';
import '../data/regions.dart';

/// English catalogue captions for Atlas. Source articles retain their published
/// Russian and Kazakh texts and citations.
const _captions = <String, (String, String)>{
  'foundation': (
    'Founding of the Kazakh Khanate',
    'Western Zhetysu · Shu valley',
  ),
  'orbulak': ('Battle of Orbulak', 'Zhetysu · Orbulak area'),
  'embassy-1594': (
    'Kul-Muhammed’s embassy to Moscow',
    'Moscow · present-day Russia',
  ),
  'aqtaban': ('Years of the Great Disaster', 'Southern Kazakhstan and Zhetysu'),
  'shaibani-1510': ('Repelling Muhammad Shaybani’s campaign', 'Sygnak area'),
  'kasym-period': (
    'Consolidation under Kasym Khan',
    'Kazakh steppe · Ulytau reference point',
  ),
  'haknazar-period': (
    'Recovery of influence under Haknazar',
    'Western Kazakhstan',
  ),
  'tauekel-1598': (
    'Tauekel’s campaign towards Bukhara',
    'Bukhara · present-day Uzbekistan',
  ),
  'esim-1628': ('Death of Esim Khan', 'Southern Kazakhstan'),
  'tauke-1680': ('Tauke’s accession: a disputed date', 'Southern Kazakhstan'),
  'abylai-1743': ('Abylai’s release from captivity', 'Dzungaria'),
  'abylai-1771': ('Election of Abylai as khan', 'Turkistan'),
  'kasym-law': ('The customary code of Kasym Khan', 'Kazakh steppe'),
  'esim-law': ('The customary code of Esim Khan', 'Southern Kazakhstan'),
  'zheti-zhargy': ('Zheti Zhargy under Tauke Khan', 'Southern Kazakhstan'),
  'dzungar-1635': ('Founding of the Dzungar Khanate', 'Dzungaria'),
  'envoy-1595': ('The return embassy to Tauekel', 'Kazakh steppe'),
  'tauke-letter-1687': ('Tauke’s embassy and trade links', 'Kazakh steppe'),
  'tobolsk-1697': (
    'Tashim’s embassy to Tobolsk',
    'Tobolsk · present-day Russia',
  ),
  'abylai-1778': (
    'Russian recognition of Abylai’s title',
    'Northern Kazakhstan',
  ),
  'bulanty': (
    'Battle of Bulanty',
    'Between the Bulanty and Bileuty rivers · location disputed',
  ),
  'anyrakai': ('Battle of Anyrakai', 'Anyrakai area · south of Lake Balkhash'),
  'abulkhair-oath-1731': (
    'Oath of Abulkhair and a group of elders',
    'Manitobe · Shet-Yrgyz area',
  ),
  'semey-1718': (
    'Founding of Semipalatinsk Fortress',
    'Irtysh valley · Semey area',
  ),
  'kokshetau-1824': (
    'Opening of the Kokshetau district office',
    'Kokshetau hills · Burabay area',
  ),
  'sarayshyq-1580': ('Sack of Saraishyk', 'Saraishyk · lower Zhaiyk river'),
  'bukey-1801': (
    'Bukey’s migration and the founding of the Inner Horde',
    'Between the Edil and Zhaiyk rivers',
  ),
  'oskemen-1720': (
    'Founding of Ust-Kamenogorsk Fortress',
    'Oskemen · Irtysh–Ulba confluence',
  ),
  'karkaraly-1824': (
    'Formation of Karkaraly district',
    'Karkaraly · historical settlement',
  ),
  'bekovich-1715': (
    'Bekovich-Cherkassky’s Caspian expeditions',
    'Mangyshlak · Tyub-Karagan coast',
  ),
  'koryakov-1720': (
    'Founding of Koryakov outpost',
    'Irtysh · present-day Pavlodar',
  ),
  'petropavl-1752': (
    'Founding of Petropavlovsk Fortress',
    'Ishim · Petropavl area',
  ),
  'torgai-1838': (
    'Kenesary’s movement in the Yrgyz–Torgai region',
    'Yrgyz and Torgai river region',
  ),
  'akmola-1838': (
    'Capture of Akmola fort by Kenesary’s forces',
    'Akmola fort · present-day Astana',
  ),
  'sairam-1684': (
    'The struggle for Sairam and the sack of the town',
    'Sairam · present-day Shymkent',
  ),
  'isatay-1836': (
    'Uprising of Isatay and Makhambet',
    'Bukey Horde and western Junior Zhuz',
  ),
  'tastobe-1837': ('Battle of Tastobe', 'Tastobe · Bukey Horde'),
  'akbulak-1838': (
    'Battle of Akbulak and the death of Isatay',
    'Akbulak and Kiyl rivers',
  ),
  'syrym-1783': (
    'Syrym Datuly’s movement',
    'Western Junior Zhuz · Zhaiyk area',
  ),
  'kenesary-1837': (
    'Kenesary Kasymuly’s movement',
    'Kazakh steppe · final campaign in Kyrgyz lands',
  ),
  'kenesary-khan-1841': ('Election of Kenesary as khan', 'Kazakh steppe'),
};

String atlasEnglishTitle(HistoricalEvent event) =>
    _captions[event.id]?.$1 ?? event.titleRu;

String atlasEnglishLocation(HistoricalEvent event) {
  if (!event.showOnMap && !event.regionalScope) {
    return 'Location unknown · no map pin';
  }
  final place = _captions[event.id]?.$2 ?? event.placeRu;
  return event.regionalScope && !event.showOnMap
      ? '$place · regional event'
      : place;
}

String atlasEnglishDate(HistoricalEvent event) {
  final date = switch (event.date) {
    'XVI век' => '16th century',
    'XVII век' => '17th century',
    'Конец XVII века' => 'Late 17th century',
    'ок. 1655 / 1680' => 'c. 1655 / 1680',
    _ => event.date,
  };
  return event.uncertainDate ? '≈ $date' : date;
}

String atlasEnglishRegion(KazakhstanRegion r) {
  final name = switch (r.id) {
    'almaty-region' || 'almaty-city' => 'Almaty',
    'north' => 'North Kazakhstan',
    'east' => 'East Kazakhstan',
    'west' => 'West Kazakhstan',
    _ => r.id[0].toUpperCase() + r.id.substring(1),
  };
  return r.city ? name : '$name Region';
}

bool atlasEnglishMatches(HistoricalEvent e, String query) {
  final words = [
    atlasEnglishTitle(e),
    atlasEnglishLocation(e),
    atlasEnglishDate(e),
    for (final r in kazakhstanRegions.where((r) => e.regionIds.contains(r.id)))
      atlasEnglishRegion(r),
  ].join(' ').toLowerCase();
  return query.trim().toLowerCase().split(RegExp(r'\s+')).every(words.contains);
}

String atlasEnglishYearContext(int year) => switch (year) {
  < 1468 => 'The earliest territorial reconstruction dates to 1468.',
  >= 1841 =>
    'Kenesary’s reign. The map cannot identify areas held by individual units.',
  >= 1837 => 'The start of Kenesary’s movement. This outline does not delimit the uprising.',
  >= 1824 => 'The reforms of 1822 and 1824 changed the khans’ authority and administration.',
  >= 1822 =>
    'The reform of 1822 changed khanate administration in the Middle Zhuz.',
  >= 1783 =>
    'Political influence varied across the zhuzes. Boundaries are approximate.',
  _ => 'A reconstruction can span several years. Separate annual borders are unavailable.',
};
