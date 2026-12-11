import 'regions.dart';

part 'expanded_events.dart';
part 'reign_events.dart';
part 'society_events.dart';
part 'eighteenth_century_events.dart';
part 'event_details.dart';
part 'regional_events.dart';
part 'uprising_events.dart';

enum EventKind { state, battle, diplomacy, tragedy, society }

class HistoricalEvent {
  const HistoricalEvent({
    required this.id,
    required this.year,
    this.endYear,
    required this.date,
    this.dateKk,
    this.uncertainDate = false,
    this.showOnMap = true,
    this.regionalScope = false,
    this.alternativeStartYear,
    this.possibleYears = const [],
    this.regionIds = const [],
    required this.titleRu,
    required this.titleKk,
    required this.placeRu,
    required this.placeKk,
    required this.summaryRu,
    required this.summaryKk,
    required this.noteRu,
    required this.noteKk,
    required this.latitude,
    required this.longitude,
    this.kind = EventKind.state,
    this.outsideKazakhstan = false,
    required this.sources,
  });
  final String id,
      date,
      titleRu,
      titleKk,
      placeRu,
      placeKk,
      summaryRu,
      summaryKk,
      noteRu,
      noteKk;
  final bool uncertainDate, showOnMap, regionalScope;
  final int? alternativeStartYear;
  final List<int> possibleYears;
  final List<String> regionIds;
  final int year;
  final String? dateKk;
  String displayDate(bool kk) {
    final label = kk ? dateKk ?? date : date;
    return uncertainDate ? '≈ $label' : label;
  }

  String locationLabel(bool kk) => showOnMap
      ? place(kk)
      : regionalScope
      ? '${place(kk)} · ${kk ? "өңірлік оқиға" : "региональное событие"}'
      : (kk
            ? 'Нақты орын анықталмаған · картада белгі жоқ'
            : 'Место не установлено · без отметки на карте');
  final int? endYear;
  bool overlaps(int? from, int? to) => possibleYears.isNotEmpty
      ? possibleYears.any(
          (year) =>
              (from == null || year >= from) && (to == null || year <= to),
        )
      : (from == null || (endYear ?? year) >= from) &&
            (to == null || (alternativeStartYear ?? year) <= to);
  bool matchesPeriod(int? from, int? to, {bool includeUncertain = true}) =>
      (includeUncertain || !uncertainDate) && overlaps(from, to);
  final double latitude, longitude;
  final EventKind kind;
  final bool outsideKazakhstan;
  bool get battle => kind == EventKind.battle;
  final List<HistoricalSource> sources;
  EventDetails? get details => eventDetails[id];
  List<HistoricalSource> get allSources => {
    for (final source in [...sources, ...?details?.sources]) source.url: source,
  }.values.toList(growable: false);
  String title(bool kk) => kk ? titleKk : titleRu;
  String place(bool kk) => kk ? placeKk : placeRu;
  String summary(bool kk) => kk ? summaryKk : summaryRu;
  String note(bool kk) => kk ? noteKk : noteRu;
  bool matches(String query) {
    String normalize(String text) => text.toLowerCase().replaceAll('ё', 'е');
    final terms = normalize(query)
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty);
    final reading = details;
    final text = normalize(
      [
        titleRu,
        titleKk,
        placeRu,
        placeKk,
        date,
        dateKk ?? '',
        summaryRu,
        summaryKk,
        for (final region in kazakhstanRegions.where(
          (r) => regionIds.contains(r.id),
        )) ...[region.nameRu, region.nameKk],
        if (reading != null) ...[
          reading.contextRu,
          reading.contextKk,
          reading.courseRu,
          reading.courseKk,
          reading.impactRu,
          reading.impactKk,
        ],
      ].join(' '),
    );
    return terms.every(text.contains);
  }
}

class HistoricalSource {
  const HistoricalSource(this.title, this.url);
  final String title, url;
}

const historicalEvents = [
  HistoricalEvent(
    id: 'foundation',
    regionIds: ['zhambyl'],
    year: 1465,
    endYear: 1466,
    date: '1465–1466',
    titleRu: 'Образование Казахского ханства',
    titleKk: 'Қазақ хандығының құрылуы',
    placeRu: 'Западное Жетысу · район Шу',
    placeKk: 'Батыс Жетісу · Шу өңірі',
    summaryRu: 'Керей и Жанибек стали основателями Казахского ханства. Его становление связано с переселением их сторонников в западную часть Могулистана. Датировку 1465–1466 годами связывают со сведениями Мухаммеда Хайдара Дулати.',
    summaryKk: 'Керей мен Жәнібек Қазақ хандығының негізін қалады. Оның қалыптасуы олардың жақтастарының Моғолстанның батысына қоныс аударуымен байланысты. 1465–1466 жылдар деген мерзім Мұхаммед Хайдар Дулатидің мәліметіне сүйенеді.',
    noteRu: 'Создание государства было процессом, а не событием одного дня. В исследованиях обсуждаются разные датировки. Отметка условно обозначает район Шу, а не точное место основания или положение Козыбасы.',
    noteKk: 'Мемлекеттің құрылуы бір күндік оқиға емес, үдеріс болды. Зерттеулерде әртүрлі мерзімдер талқыланады. Белгі Шу өңірін шартты түрде көрсетеді; бұл хандық құрылған жердің немесе Қозыбасының дәл орны емес.',
    latitude: 43.2,
    longitude: 74.1,
    sources: [
      HistoricalSource(
        'Н.А. Атыгаев. О времени образования Казахского ханства. Институт истории и этнологии им. Ч.Ч. Валиханова',
        'https://iie.kz/?p=4051',
      ),
      HistoricalSource(
        'E-history.kz. Образование Казахского национального государства',
        'https://e-history.kz/media/scorm/89/text/text.htm',
      ),
    ],
  ),
  HistoricalEvent(
    id: 'orbulak',
    regionIds: ['zhetysu'],
    year: 1643,
    date: '1643',
    titleRu: 'Орбулакская битва',
    titleKk: 'Орбұлақ шайқасы',
    placeRu: 'Жетысу · район Орбулака',
    placeKk: 'Жетісу · Орбұлақ өңірі',
    summaryRu: 'В 1643 году войско Жангира противостояло джунгарскому наступлению. Сражение связывают с использованием горной местности и помощью войска Жалантос-батыра. Оно занимает важное место в истории казахско-джунгарских войн.',
    summaryKk: '1643 жылы Жәңгір бастаған қол жоңғар шапқыншылығына қарсы тұрды. Шайқас таулы жердің мүмкіндіктерін пайдаланумен және Жалаңтөс батыр қолының көмегімен байланыстырылады. Ол қазақ-жоңғар соғыстары тарихында маңызды орын алады.',
    noteRu: 'Метка указывает на район события приблизительно. Численность войск, потери и подробные схемы боя требуют отдельной проверки; в этой карточке они намеренно не приводятся.',
    noteKk: 'Белгі оқиға болған өңірді шамамен көрсетеді. Әскер саны, шығындар және ұрыстың егжей-тегжейлі сызбасы бөлек тексеруді қажет етеді; бұл карточкада олар келтірілмейді.',
    latitude: 44.3,
    longitude: 79.9,
    kind: EventKind.battle,
    sources: [
      HistoricalSource(
        'Archaeology.kz. Орбулакская битва, исторический ландшафт',
        'https://archaeology.kz/ru/heritages/62-orbulaq-shaiqasy-tarihi-landshaft',
      ),
      HistoricalSource(
        'E-history.kz. Битва в ущелье Орбулак: подвиг Жангир-хана или исторический миф?',
        'https://e-history.kz/ru/news/show/50001747',
      ),
    ],
  ),
  HistoricalEvent(
    id: 'embassy-1594',
    year: 1594,
    date: '1594',
    titleRu: 'Посольство Кул-Мухаммеда в Москву',
    titleKk: 'Құл-Мұхаммедтің Мәскеуге елшілігі',
    placeRu: 'Москва · современная Россия',
    placeKk: 'Мәскеу · қазіргі Ресей',
    summaryRu: 'Хан Тауекел направил посольство во главе с Кул-Мухаммедом к русскому царю. Среди задач переговоров был поиск военной поддержки. Посольство относится к ранним дипломатическим контактам Казахского ханства с Московским государством.',
    summaryKk: 'Тәуекел хан Құл-Мұхаммед бастаған елшілікті орыс патшасына жіберді. Келіссөз міндеттерінің бірі әскери қолдау іздеу болды. Елшілік Қазақ хандығы мен Мәскеу мемлекетінің ерте дипломатиялық байланыстарына жатады.',
    noteRu: 'Связанное с ханством событие вне современных границ Казахстана. Метка обозначает город, а не место конкретной встречи. Проверено предисловие к публикации документов; его советские политические оценки в описание не перенесены.',
    noteKk: 'Хандыққа қатысты, қазіргі Қазақстан шекарасынан тыс оқиға. Белгі нақты кездесу орнын емес, қаланы көрсетеді. Құжаттар басылымының алғысөзі тексерілді; ондағы кеңестік саяси бағалар сипаттамаға көшірілген жоқ.',
    latitude: 55.75,
    longitude: 37.62,
    kind: EventKind.diplomacy,
    outsideKazakhstan: true,
    sources: [
      HistoricalSource(
        'Казахско-русские отношения в XVI–XVIII веках. Электронная публикация предисловия к сборнику документов, «Восточная литература»',
        'https://www.vostlit.info/Texts/Dokumenty/M.Asien/XVI/1580-1600/Kazach_rus_16_18/pred.htm',
      ),
    ],
  ),
  HistoricalEvent(
    id: 'aqtaban',
    regionIds: ['almaty-region', 'zhetysu', 'zhambyl'],
    year: 1723,
    endYear: 1727,
    date: '1723–1727',
    titleRu: 'Годы великого бедствия',
    titleKk: 'Ақтабан шұбырынды, Алқакөл сұлама',
    placeRu: 'Юг Казахстана и Жетысу',
    placeKk: 'Қазақстанның оңтүстігі мен Жетісу',
    summaryRu: 'Джунгарское нашествие вызвало массовые вынужденные переселения, голод и разорение. Этот период сохранился в исторической памяти под названием «Ақтабан шұбырынды, Алқакөл сұлама».',
    summaryKk: 'Жоңғар шапқыншылығы жаппай босқыншылыққа, аштық пен күйзеліске әкелді. Бұл кезең тарихи жадта «Ақтабан шұбырынды, Алқакөл сұлама» деген атаумен сақталды.',
    noteRu: 'Это длительный кризис, а не одно сражение. Метка условно обозначает один из затронутых регионов, а не центр всех событий. Число жертв и точные маршруты здесь не приводятся.',
    noteKk: 'Бұл — бір шайқас емес, ұзақ дағдарыс. Белгі барлық оқиғалардың орталығын емес, зардап шеккен өңірлердің бірін шартты түрде көрсетеді. Құрбандар саны мен нақты көшу бағыттары берілмейді.',
    latitude: 43.4,
    longitude: 70.4,
    kind: EventKind.tragedy,
    sources: [
      HistoricalSource(
        'E-history.kz. Джунгарское нашествие. Учебный материал, раздел «Годы Великого бедствия»',
        'https://e-history.kz/media/scorm/101/text/text.htm',
      ),
    ],
  ),
  ...expandedEvents,
  ..._reignEvents,
  ...societyEvents,
  ...eighteenthCenturyEvents,
  ...regionalEvents,
  ...uprisingEvents,
];

int get catalogueMinYear => historicalEvents
    .map((e) => e.alternativeStartYear ?? e.year)
    .reduce((a, b) => a < b ? a : b);
int get catalogueMaxYear => historicalEvents
    .map((e) => e.endYear ?? e.year)
    .reduce((a, b) => a > b ? a : b);
