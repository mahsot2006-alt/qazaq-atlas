import 'package:flutter/material.dart';

import 'design/atlas_contours.dart';

import '../data/historical_event.dart';
import '../data/historical_territories.dart';
import '../data/affiliated_lands.dart';
import '../data/khan_reigns.dart';
import 'territory_sources.dart';
import 'territory_reference_map.dart';
import 'period_event_map.dart';
import 'territory_sketch.dart';

class TerritoryScreen extends StatefulWidget {
  const TerritoryScreen({
    super.key,
    required this.kazakh,
    this.onExplorePeriod,
    this.initialYear,
    this.onSelectEvent,
    this.loadTiles = true,
  });
  final bool loadTiles;
  final int? initialYear;
  final ValueNotifier<bool> kazakh;
  final void Function(int from, int to)? onExplorePeriod;
  final ValueChanged<HistoricalEvent>? onSelectEvent;

  @override
  State<TerritoryScreen> createState() => _TerritoryScreenState();
}

class _TerritoryScreenState extends State<TerritoryScreen> {
  late int _selected = widget.initialYear == null
      ? 0
      : _ranges
            .indexWhere(
              (range) =>
                  widget.initialYear! >= range.$1 &&
                  widget.initialYear! <= range.$2,
            )
            .clamp(0, _ranges.length - 1);
  late int _mapYear = (widget.initialYear ?? 1468).clamp(
    _ranges[_selected].$1,
    _ranges[_selected].$2,
  );
  TerritoryLens _lens = TerritoryLens.context;
  bool _showEvents = true;

  void _jumpTo(int year, {TerritoryLens? lens}) {
    final index = _ranges.indexWhere(
      (range) => year >= range.$1 && year <= range.$2,
    );
    if (index < 0) return;
    setState(() {
      _selected = index;
      _mapYear = year;
      if (lens != null) _lens = lens;
    });
  }

  static const _periods = [
    '1458–1500',
    '1500–1521',
    '1522–1530',
    '1530–1581',
    '1582–1654',
    '1655–1722',
    '1723–1782',
    '1783–1847',
  ];
  static const _pages = [47, 52, 53, 54];
  static const _ranges = [
    (1458, 1500),
    (1500, 1521),
    (1522, 1530),
    (1530, 1581),
    (1582, 1654),
    (1655, 1722),
    (1723, 1782),
    (1783, 1847),
  ];
  static const _ru = [
    'Становление ханства',
    'Усиление при Касыме',
    'Ослабление ханства',
    'Восстановление влияния',
    'Города, дипломатия и Орбулак',
    'Власть, право и новые угрозы',
    'Сопротивление и политика XVIII века',
    'Преобразования и народные движения',
  ];
  static const _kk = [
    'Хандықтың қалыптасуы',
    'Қасым тұсындағы күшею',
    'Хандықтың әлсіреуі',
    'Ықпалдың қалпына келуі',
    'Қалалар, дипломатия және Орбұлақ',
    'Билік, құқық және жаңа қауіптер',
    'XVIII ғасырдағы қарсылық пен саясат',
    'Өзгерістер мен халық қозғалыстары',
  ];

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: widget.kazakh,
    builder: (context, kk, _) {
      String tr(String ru, String kz) => kk ? kz : ru;
      final page = _pages[_selected.clamp(0, 3)];
      final (from, to) = _ranges[_selected];
      final territory = territoryForYear(_mapYear);
      final events = historicalEvents
          .where(
            (e) =>
                (!e.outsideKazakhstan || e.id == 'shigai-khujand-1581') &&
                e.overlaps(from, to),
          )
          .toList();
      return Scaffold(
        appBar: AppBar(
          foregroundColor: Colors.white,
          titleTextStyle: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: Colors.white),
          flexibleSpace: const AtlasContours(),
          title: Text(tr('Территории по периодам', 'Хандық аумағының өзгеруі')),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              tr('Как менялась территория', 'Аумақ қалай өзгерді'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(
              tr(
                'Выберите период и год для просмотра приблизительной территории ханства. Золотая заливка взята из Cliopatria; отдельные учебные схемы ниже позволяют сравнить первые два периода.',
                'Хандықтың шамамен берілген аумағын көру үшін кезең мен жылды таңдаңыз. Алтын түсті аумақ Cliopatria деректерінен алынды; төмендегі оқу сызбалары алғашқы екі кезеңді салыстыруға мүмкіндік береді.',
              ),
            ),
            const SizedBox(height: 20),
            DropdownMenu<KhanReign>(
              expandedInsets: EdgeInsets.zero,
              label: Text(tr('Перейти к правлению', 'Хан билігіне өту')),
              dropdownMenuEntries: [
                for (final reign in khanReigns)
                  DropdownMenuEntry(
                    value: reign,
                    label: '${kk ? reign.kk : reign.ru} · ${reign.years}',
                  ),
              ],
              onSelected: (reign) {
                if (reign != null) _jumpTo(reign.start);
              },
            ),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: Text(
                    tr('1575 · Ногайские улусы', '1575 · Ноғай ұлыстары'),
                  ),
                  onPressed: () => _jumpTo(1575, lens: TerritoryLens.context),
                ),
                ActionChip(
                  label: Text(tr('1581 · Худжанд', '1581 · Ходжент')),
                  onPressed: () => _jumpTo(1581, lens: TerritoryLens.context),
                ),
                ActionChip(
                  label: Text(
                    tr(
                      '1594 · Кыргызы и ойраты',
                      '1594 · Қырғыздар мен ойраттар',
                    ),
                  ),
                  onPressed: () => _jumpTo(1594, lens: TerritoryLens.context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _periods.length; i++)
                  ChoiceChip(
                    key: Key('territory-period-$i'),
                    label: Text(_periods[i]),
                    selected: i == _selected,
                    onSelected: (_) => setState(() {
                      _selected = i;
                      _mapYear = i == 0 ? 1468 : _ranges[i].$1;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            tr('Год: $_mapYear', 'Жыл: $_mapYear'),
                            key: const Key('period-territory-year'),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        IconButton(
                          key: const Key('period-year-previous'),
                          tooltip: tr('Предыдущий год', 'Алдыңғы жыл'),
                          onPressed: _mapYear > from
                              ? () => setState(() => _mapYear--)
                              : null,
                          icon: const Icon(Icons.chevron_left),
                        ),
                        IconButton(
                          key: const Key('period-year-next'),
                          tooltip: tr('Следующий год', 'Келесі жыл'),
                          onPressed: _mapYear < to
                              ? () => setState(() => _mapYear++)
                              : null,
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                    Slider(
                      key: const Key('period-territory-slider'),
                      min: from.toDouble(),
                      max: to.toDouble(),
                      divisions: to - from,
                      value: _mapYear.toDouble(),
                      label: '$_mapYear',
                      onChanged: (value) =>
                          setState(() => _mapYear = value.round()),
                    ),
                    Text(
                      territory == null
                          ? tr(
                              'Для этого года реконструкция отсутствует.',
                              'Бұл жылға арналған аумақтық дерек жоқ.',
                            )
                          : tr(
                              'Срез источника: ${territory.periodLabel}',
                              'Дереккөздегі уақыт аралығы: ${territory.periodLabel}',
                            ),
                      key: const Key('period-territory-source'),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      tr(
                        'Обзорная реконструкция; граница не измерена отдельно для каждого года.',
                        'Бұл — шолу мақсатындағы реконструкция. Әр жылдың шекарасы жеке анықталмаған.',
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                territoryYearContext(_mapYear, kk),
                key: const Key('period-year-context'),
              ),
            ),
            TerritorySources(
              year: _mapYear,
              kazakh: kk,
              lens: _lens,
              onChanged: (value) => setState(() => _lens = value),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(tr('События на карте', 'Картадағы оқиғалар')),
              value: _showEvents,
              onChanged: (value) => setState(() => _showEvents = value),
            ),
            PeriodEventMap(
              key: ValueKey(_selected),
              events: _showEvents ? events : const [],
              affiliatedLands: _lens == TerritoryLens.context
                  ? affiliatedLandsForYear(_mapYear)
                  : const [],
              relations: relationsForYear(_mapYear, _lens),
              showEvents: _showEvents,
              territory: territory,
              kazakh: kk,
              loadTiles: widget.loadTiles,
              onSelect: widget.onSelectEvent,
            ),
            const SizedBox(height: 20),
            Text(
              'Cliopatria v0.2.1 · Seshat Global History Databank · CC BY 4.0',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            if (_selected < 2) ...[
              TerritorySketch(period: _selected, kazakh: kk),
              const SizedBox(height: 20),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _periods[_selected],
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      (kk ? _kk : _ru)[_selected],
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    if (_selected < 4)
                      Text(
                        tr(
                          'Рисунок ${[1, 6, 7, 8][_selected]} · страница $page',
                          'Сурет ${[1, 6, 7, 8][_selected]} · $page-бет',
                        ),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      tr(
                        'Диапазон относится ко всей реконструкции и не задаёт неизменную границу на каждый год.',
                        'Уақыт аралығы бүкіл реконструкцияны қамтиды. Осы кезеңде шекара өзгермеді дегенді білдірмейді.',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      tr(
                        'Карточек в каталоге за период: ${events.length}',
                        'Каталогтағы осы кезең карточкалары: ${events.length}',
                      ),
                    ),
                    if (events.any((e) => e.uncertainDate)) ...[
                      const SizedBox(height: 8),
                      Text(
                        tr(
                          'Включая возможные совпадения с приблизительной датой.',
                          'Мерзімі шамамен көрсетілген оқиғалар да қамтылған.',
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      tr(
                        'Каталог пока неполный. Отсутствие карточек не означает отсутствия исторических событий.',
                        'Каталог әлі толық емес. Карточкалардың болмауы тарихи оқиғалардың болмағанын білдірмейді.',
                      ),
                    ),
                    if (widget.onExplorePeriod != null) ...[
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        key: const Key('explore-territory-period'),
                        onPressed: () {
                          Navigator.pop(context);
                          widget.onExplorePeriod!(from, to);
                        },
                        icon: const Icon(Icons.view_timeline_outlined),
                        label: Text(
                          tr('События этого периода', 'Осы кезеңнің оқиғалары'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              tr(
                'Как читать историческую карту',
                'Тарихи картаны қалай оқу керек',
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (_selected == 1) ...[
              const SizedBox(height: 20),
              TerritoryReferenceMap(kazakh: kk, loadTiles: widget.loadTiles),
            ],
            const SizedBox(height: 8),
            Text(
              tr(
                'Владение, политическое влияние, расселение и направление похода имеют разный смысл. Золотая заливка показывает обзорный территориальный срез, а не расселение или маршрут похода.',
                'Иелік, саяси ықпал, қоныстану және жорық бағыты әртүрлі ұғымдар. Алтын түспен қоныстану не жорық жолы емес, белгілі бір кезеңдегі болжамды аумақ көрсетілген.',
              ),
            ),
            const SizedBox(height: 24),
            if (_selected < 4) ...[
              Text(
                tr('Источник', 'Дереккөз'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                'А.Ш. Бимендиев. Казахское ханство (Кассакия) XVI века в старинных картах (историко-картографическое исследование). Отан тарихы, 2016, № 1 (73), с. 46–71.',
              ),
              const SizedBox(height: 12),
              SelectableText(
                'https://otan.history.iie.kz/main/issue/download/9/9#page=$page',
              ),
              const SizedBox(height: 20),
              Text(
                tr('Дополнительный источник', 'Қосымша дереккөз'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                tr(
                  'История Казахстана с древнейших времен до наших дней. Том 2. Электронная библиотека Института археологии им. А.Х. Маргулана. В просмотренном оглавлении: Касым — с. 363, Хакназар — с. 383, Тауке — с. 424. Это страницы книги; нумерация просмотрщика отличается.',
                  'Қазақстан тарихы, ежелгі дәуірден бүгінге дейін. 2-том. Ә.Х. Марғұлан атындағы Археология институтының электрондық кітапханасы. Қаралған мазмұнда: Қасым — 363-бет, Хақназар — 383-бет, Тәуке — 424-бет. Бұл — кітап беттері; қарау құралының нөмірлері өзгеше.',
                ),
              ),
              const SizedBox(height: 12),
              const SelectableText(
                'https://archeo.kz/ru/library/monografii/istoriya-kazahstana-s-drevnejshihremen-do-nashih/read/',
              ),
              const SizedBox(height: 12),
              Text(
                tr(
                  'Ссылку можно скопировать и открыть в браузере.',
                  'Сілтемені көшіріп, браузерде ашуға болады.',
                ),
              ),
            ],
            if (_selected >= 4) ...[
              const SizedBox(height: 16),
              const SelectableText(
                'Cliopatria v0.2.1 · Seshat Global History Databank · CC BY 4.0\nhttps://github.com/Seshat-Global-History-Databank/cliopatria',
              ),
              const SizedBox(height: 12),
              SelectableText(
                '${tr("Исторический контекст", "Тарихи жағдай")}\n${_selected < 6
                    ? "https://e-history.kz/ru/news/show/28526"
                    : _selected == 6
                    ? "https://e-history.kz/media/scorm/100/text/text.htm"
                    : "https://e-history.kz/ru/history-of-kazakhstan/show/9190"}',
              ),
            ],
          ],
        ),
      );
    },
  );
}
