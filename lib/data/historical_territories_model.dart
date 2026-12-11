part of 'historical_territories.dart';

class HistoricalTerritory {
  const HistoricalTerritory(this.fromYear, this.toYear, this.polygons);
  final int fromYear, toYear;
  // Each polygon contains its outer ring, then any interior rings.
  final List<List<List<LatLng>>> polygons;
  Iterable<LatLng> get boundary => polygons.expand((p) => p.first);
  String get periodLabel => '$fromYear–$toYear';
}

HistoricalTerritory? territoryForYear(int? year) {
  if (year == null) return null;
  for (final frame in historicalTerritories) {
    if (year >= frame.fromYear && year <= frame.toYear) return frame;
  }
  return null;
}

int? nearestTerritoryYear(int year) {
  if (historicalTerritories.isEmpty) return null;
  final years = [
    for (final f in historicalTerritories) ...[f.fromYear, f.toYear],
  ];
  years.sort((a, b) => (a - year).abs().compareTo((b - year).abs()));
  return years.first;
}

String territoryYearContext(int year, bool kazakh) {
  if (year < 1468) {
    return kazakh
        ? 'Хандықтың қалыптасуы. Алғашқы аумақтық дерек — 1468 жыл.'
        : 'Становление ханства. Первый территориальный срез — 1468 год.';
  }
  if (year >= 1841) {
    return kazakh
        ? 'Кенесарының хандық билігі кезеңі. Шолу картасы жекелеген жасақтардың бақылау аймағын көрсетпейді.'
        : 'Период ханской власти Кенесары. Обзорный срез не показывает зону контроля каждого отряда.';
  }
  if (year >= 1837) {
    return kazakh
        ? 'Кенесары қозғалысының басталуы. Аумақтық дерек қозғалыстың нақты шекарасы емес.'
        : 'Начало движения Кенесары. Территориальный срез не является точной границей восстания.';
  }
  if (year >= 1824) {
    return kazakh
        ? '1822 және 1824 жылдардағы реформалардан кейінгі кезең. Хандық билік пен басқару өзгерді.'
        : 'Период после реформ 1822 и 1824 годов. Ханская власть и управление менялись.';
  }
  if (year >= 1822) {
    return kazakh
        ? 'Орта жүздегі хандық басқаруды өзгерткен 1822 жылғы реформа кезеңі.'
        : 'Период реформы 1822 года, изменившей ханское управление в Среднем жузе.';
  }
  if (year >= 1783) {
    return kazakh
        ? 'Жүздердегі хандық билік пен әркелкі саяси ықпал кезеңі. Шекаралар шамамен берілген.'
        : 'Ханская власть в жузах и неоднородное политическое влияние. Границы приблизительные.';
  }
  return kazakh
      ? 'Бір аумақтық дерек бірнеше жылды қамтуы мүмкін. Шекара әр жылға жеке қалпына келтірілмеген.'
      : 'Один срез может охватывать несколько лет. Граница не восстановлена отдельно для каждого года.';
}
