import 'dart:async';
import 'dart:math' as math;

import 'atlas_basemap.dart';
import '../data/affiliated_lands.dart';
import 'affiliated_land_layer.dart';
import 'atlas_event_sheet.dart';
import 'atlas_english.dart';
import 'atlas_chrome.dart';
import 'design/atlas_components.dart';

import '../data/reading_library.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../data/historical_event.dart';
import '../data/chronology.dart';
import '../data/event_groups.dart';
import '../data/khan_reigns.dart';
import 'chronology_screen.dart';
import 'event_assistant_screen.dart';
import 'study_screen.dart';
import 'period_dialog.dart';
import 'event_timeline.dart';
import 'territory_screen.dart';
import 'atlas_theme.dart';
import 'year_picker_sheet.dart';
import 'kazakhstan_boundary_layer.dart';
import 'year_navigation_bar.dart';
import '../data/historical_territories.dart';
import 'historical_territory_layer.dart';
import 'event_reading.dart';
import 'map_style.dart';
import '../data/regions.dart';
import 'regions_screen.dart';
import 'feedback_screen.dart';
import 'historical_events_screen.dart';

class AtlasScreen extends StatefulWidget {
  const AtlasScreen({super.key, required this.loadTiles});
  final bool loadTiles;
  @override
  State<AtlasScreen> createState() => _AtlasScreenState();
}

class _AtlasScreenState extends State<AtlasScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  Color get _ink => Theme.of(context).colorScheme.onSurface;
  Color get _gold => Theme.of(context).brightness == Brightness.dark
      ? const Color(0xffe6b96b)
      : const Color(0xffb47530);
  static const _center = LatLng(47, 67);
  final _library = ReadingLibrary();
  final _map = MapController();
  final _kazakh = ValueNotifier(false);
  String? _regionId;
  final _search = TextEditingController();
  bool _tileError = false;
  bool _detailedMap = false;
  bool _english = false;
  final _sheetExtent = ValueNotifier<double?>(null);
  EdgeInsets _mapInsets = const EdgeInsets.fromLTRB(32, 120, 32, 240);
  int _tileSession = 0;
  int _category = 0;
  int? _fromYear, _toYear;
  bool _includeOutside = false;
  bool _includeUncertain = true;
  bool _timelineMode = false;
  bool _filtersOpen = false;
  Timer? _yearPlayback;
  late final AnimationController _zoomAnimation;
  double _zoomStart = 4, _zoomEnd = 4;
  LatLng _startCenter = _center, _endCenter = _center;
  int _mapZoom = 4;
  String? _selected;

  @override
  void initState() {
    super.initState();
    _library.restore();
    WidgetsBinding.instance.addObserver(this);
    _zoomAnimation =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 240),
        )..addListener(() {
          final t = Curves.easeOutCubic.transform(_zoomAnimation.value);
          _map.move(
            LatLng(
              _startCenter.latitude +
                  (_endCenter.latitude - _startCenter.latitude) * t,
              _startCenter.longitude +
                  (_endCenter.longitude - _startCenter.longitude) * t,
            ),
            _zoomStart + (_zoomEnd - _zoomStart) * t,
          );
        });
  }

  void _stopYears() {
    _yearPlayback?.cancel();
    _yearPlayback = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _stopYears();
      if (mounted) setState(() {});
    }
  }

  void _toggleYears() {
    if (_yearPlayback != null) {
      setState(_stopYears);
      return;
    }
    final milestones =
        {
              catalogueMinYear,
              catalogueMaxYear,
              for (final f in historicalTerritories) f.fromYear,
              for (final e in historicalEvents) e.year,
            }
            .where((y) => y >= catalogueMinYear && y <= catalogueMaxYear)
            .toList()
          ..sort();
    if (_mapYear == null || _mapYear! >= catalogueMaxYear) {
      setState(() {
        _fromYear = catalogueMinYear;
        _toYear = catalogueMinYear;
      });
    }
    _zoomAnimation.stop();
    _map.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds(const LatLng(39, 45), const LatLng(56, 88)),
        padding: const EdgeInsets.all(20),
        maxZoom: 4,
      ),
    );
    setState(
      () => _yearPlayback = Timer.periodic(const Duration(milliseconds: 900), (
        _,
      ) {
        final current = _mapYear ?? catalogueMinYear;
        final following = milestones.where((y) => y > current);
        if (!mounted || following.isEmpty) {
          _stopYears();
          if (mounted) setState(() {});
          return;
        }
        setState(() {
          _fromYear = following.first;
          _toYear = following.first;
          if (following.first == catalogueMaxYear) _stopYears();
        });
      }),
    );
  }

  String tr(String ru, String kk) => _kazakh.value ? kk : ru;
  String label(String ru, String kk, String en) => _english ? en : tr(ru, kk);
  String _title(HistoricalEvent e) =>
      _english ? atlasEnglishTitle(e) : e.title(_kazakh.value);
  String _date(HistoricalEvent e) =>
      _english ? atlasEnglishDate(e) : e.displayDate(_kazakh.value);
  String _location(HistoricalEvent e) =>
      _english ? atlasEnglishLocation(e) : e.locationLabel(_kazakh.value);
  String _regionName(KazakhstanRegion r) =>
      _english ? atlasEnglishRegion(r) : r.name(_kazakh.value);
  String _yearContext(int year) => _english
      ? atlasEnglishYearContext(year)
      : territoryYearContext(year, _kazakh.value);

  void _nextLanguage() {
    HapticFeedback.selectionClick();
    final wasKazakh = _kazakh.value;
    setState(() {
      _kazakh.value = !_english && !wasKazakh;
      _english = wasKazakh;
    });
  }

  List<HistoricalEvent> get _events =>
      historicalEvents
          .where(
            (e) =>
                (_regionId == null || e.regionIds.contains(_regionId)) &&
                (_search.text.trim().isEmpty ||
                    e.matches(_search.text) ||
                    (_english && atlasEnglishMatches(e, _search.text))) &&
                e.matchesPeriod(
                  _fromYear,
                  _toYear,
                  includeUncertain: _includeUncertain,
                ) &&
                (_includeOutside || !e.outsideKazakhstan) &&
                (_category == 0 || e.kind.index + 1 == _category),
          )
          .toList()
        ..sort((a, b) => a.year.compareTo(b.year));

  IconData _eventIcon(HistoricalEvent event) => switch (event.kind) {
    EventKind.state => Icons.flag_outlined,
    EventKind.battle => Icons.shield_outlined,
    EventKind.diplomacy => Icons.handshake_outlined,
    EventKind.tragedy => Icons.history_edu_outlined,
    EventKind.society => Icons.balance_outlined,
  };

  Color _eventColor(HistoricalEvent event) => switch (event.kind) {
    EventKind.state => AtlasPalette.jade,
    EventKind.battle => const Color(0xff99482f),
    EventKind.diplomacy => const Color(0xff245d79),
    EventKind.tragedy => const Color(0xff745674),
    EventKind.society => const Color(0xff805b21),
  };

  void _applyFilter(VoidCallback update) {
    setState(() {
      _stopYears();
      update();
    });
    if (!_timelineMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_timelineMode) _overview();
      });
    }
  }

  int? get _mapYear => _fromYear == _toYear ? _fromYear : null;
  HistoricalTerritory? get _territory => territoryForYear(_mapYear);

  void _overview({bool animate = true}) {
    _zoomAnimation.stop();
    final events = _events;
    final points = events
        .where((e) => e.showOnMap)
        .map((e) => LatLng(e.latitude, e.longitude))
        .toList();
    for (final region in _guideRegions(events)) {
      points.add(LatLng(region.latitude, region.longitude));
    }
    final territory = _territory;
    if (territory != null) points.addAll(territory.boundary);
    for (final land in affiliatedLandsForYear(_mapYear)) {
      points.addAll(land.points);
    }
    if (points.length < 2) {
      _moveCamera(points.isEmpty ? _center : points.first, 5, animate: animate);
      return;
    }
    final fit = CameraFit.bounds(
      bounds: LatLngBounds.fromPoints(points),
      padding: _mapInsets,
      minZoom: 3,
      maxZoom: 8,
    ).fit(_map.camera);
    _moveCamera(fit.center, fit.zoom, animate: animate);
  }

  List<KazakhstanRegion> _guideRegions(List<HistoricalEvent> events) =>
      kazakhstanRegions
          .where(
            (region) =>
                (_regionId == null || region.id == _regionId) &&
                events.any(
                  (event) =>
                      !event.showOnMap && event.regionIds.contains(region.id),
                ),
          )
          .toList();

  List<Marker> _regionMarkers(List<HistoricalEvent> events, bool kk) => [
    for (final region in _guideRegions(events))
      Marker(
        point: LatLng(region.latitude, region.longitude),
        width: _mapZoom >= 6 || _regionId != null ? 112 : 48,
        height: _mapZoom >= 6 || _regionId != null ? 72 : 48,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 44,
              child: IconButton(
                key: Key('region-guide-${region.id}'),
                tooltip:
                    label(
                      'Обзор региона: ',
                      'Өңірге шолу: ',
                      'Region guide: ',
                    ) +
                    _regionName(region),
                onPressed: () => _openGroup(
                  events.where((e) => e.regionIds.contains(region.id)).toList(),
                  regionName: _regionName(region),
                ),
                padding: EdgeInsets.zero,
                icon: Badge(
                  label: Text(
                    '${events.where((e) => e.regionIds.contains(region.id)).length}',
                  ),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  textColor: Theme.of(context).colorScheme.onPrimary,
                  child: Icon(
                    Icons.collections_bookmark_outlined,
                    size: 24,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),
            if (_mapZoom >= 6 || _regionId != null)
              Flexible(
                child: Container(
                  color: Theme.of(context).colorScheme.surface
                      .withValues(alpha: .96),
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Text(
                    _regionName(region)
                        .replaceAll(' область', '')
                        .replaceAll(' облысы', ''),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, color: _ink),
                  ),
                ),
              ),
          ],
        ),
      ),
  ];

  Future<void> _regions() async {
    final region = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => RegionsScreen(kazakh: _kazakh.value)),
    );
    if (!mounted || region == null) return;
    if (_timelineMode) _sheetExtent.value = null;
    _applyFilter(() {
      _regionId = region;
      _search.clear();
      _fromYear = null;
      _toYear = null;
      _category = 0;
      _includeUncertain = true;
      _includeOutside = false;
      _timelineMode = false;
    });
  }

  void _feedback({HistoricalEvent? event, bool correction = false}) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => FeedbackScreen(
            kazakh: _kazakh.value,
            event: event,
            correction: correction,
            initialRegion: _regionId,
          ),
        ),
      );

  void _legend() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label('Цвета событий', 'Оқиғалардың түстері', 'Map legend'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            for (final (color, label) in [
              (
                const Color(0xff487f72),
                label(
                  'Современный Казахстан',
                  'Қазіргі Қазақстан',
                  'Present-day Kazakhstan',
                ),
              ),
              (
                const Color(0xffcf963a),
                label(
                  'Примерная территория ханства',
                  'Хандықтың шамамен белгіленген аумағы',
                  'Approximate territory of the khanate',
                ),
              ),
            ])
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.layers_outlined, color: color),
                title: Text(label),
              ),
            const Divider(),
            for (final kind in EventKind.values)
              Builder(
                builder: (context) {
                  final event = historicalEvents.firstWhere(
                    (e) => e.kind == kind,
                  );
                  final labels = [
                    label('Государство', 'Мемлекет', 'State'),
                    label('Сражения', 'Шайқастар', 'Battles'),
                    label('Дипломатия', 'Дипломатия', 'Diplomacy'),
                    label(
                      'Трагические события',
                      'Қасіретті оқиғалар',
                      'Tragedies',
                    ),
                    label(
                      'Право и общество',
                      'Құқық және қоғам',
                      'Law and society',
                    ),
                  ];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: _eventColor(event)
                          .withValues(alpha: .12),
                      child: Icon(_eventIcon(event), color: _eventColor(event)),
                    ),
                    title: Text(labels[kind.index]),
                  );
                },
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.explore_outlined),
              title: Text(
                label('Обзор области', 'Облысқа шолу', 'Region guide'),
              ),
              subtitle: Text(
                label(
                  'Значок карточек открывает материалы региона. Он расположен у современного административного ориентира и не указывает место события.',
                  'Карточкалар белгісі өңір туралы материалдарды ашады. Ол қазіргі әкімшілік орталықтың маңында орналасқан, тарихи оқиғаның орнын білдірмейді.',
                  'The cards icon opens regional material. It marks a modern administrative reference point and does not locate a historical event.',
                ),
              ),
            ),
            Text(
              label(
                'Зелёный контур — современный Казахстан. Золотая заливка — приблизительная территория Казахского ханства для выбранного года по Cliopatria. Один контур может относиться к целому диапазону лет; это не точная граница контроля. Отдельные учебные схемы доступны в разделе «Периоды».',
                'Жасыл кескін — қазіргі Қазақстан. Алтын түсті бояу — таңдалған жылдағы Қазақ хандығының Cliopatria бойынша шамаланған аумағы. Бір кескін тұтас жылдар аралығына қатысты болуы мүмкін; бұл нақты бақылау шекарасы емес. Оқу сызбалары «Кезеңдер» бөлімінде бар.',
                'The green outline shows present-day Kazakhstan. The gold fill is a historical reconstruction from Cliopatria. A single outline may span several years. See Periods for the historical diagrams.',
              ),
            ),
            Text(
              label(
                'Бирюзовый пунктир — зависимые улусы; фиолетовый — пожалованный удел, охра — спорная связь. Нажмите на цветную зону, чтобы открыть источник.',
                'Көгілдір үзік жиек — тәуелді ұлыстар, күлгін жиек — берілген иелік, қоңыр жиек — даулы байланыс. Дереккөзді ашу үшін аумақты басыңыз.',
                'Teal dots: dependent uluses. Purple dots: granted estate. Ochre dots: disputed relationship. Tap a zone for its source.',
              ),
            ),
            const SizedBox(height: 12),
            Text(
              label(
                'Значок обозначает примерное место события. Его размер не означает площадь сражения или границы территории. Число на отметке — несколько событий рядом. События без установленного места доступны в списке.',
                'Белгі оқиғаның шартты орнын көрсетеді. Оның өлшемі шайқас ауданын немесе аумақ шекарасын білдірмейді. Белгідегі сан — жақын орналасқан бірнеше оқиға. Орны анықталмаған оқиғалар тізімде бар.',
                'Pins indicate approximate event locations. A number groups nearby events. Events with no known location are available in the list.',
              ),
            ),
          ],
        ),
      ),
    ),
  );

  void _openGroup(List<HistoricalEvent> group, {String? regionName}) {
    HapticFeedback.selectionClick();
    if (group.isEmpty) return;
    if (group.length == 1 && regionName == null) {
      _details(group.first);
      return;
    }
    final ordered = [...group]..sort((a, b) => a.year.compareTo(b.year));
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : const AnimationStyle(duration: Duration(milliseconds: 330)),
      builder: (sheet) {
        final theme = Theme.of(sheet);
        final scheme = theme.colorScheme;
        final animate = !MediaQuery.disableAnimationsOf(sheet);
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheet).height * .72,
            ),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
              shrinkWrap: true,
              itemCount: ordered.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          regionName ??
                              label(
                                'События рядом',
                                'Жақын оқиғалар',
                                'Nearby events',
                              ),
                          style: theme.textTheme.headlineSmall,
                        ),
                        Text(
                          "${label('События', 'Оқиғалар', 'Events')} · ${ordered.length}",
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                final event = ordered[index - 1];
                return TweenAnimationBuilder<double>(
                  key: ValueKey(event.id),
                  duration: animate
                      ? Duration(milliseconds: 420 + math.min(index, 6) * 30)
                      : Duration.zero,
                  tween: Tween(begin: 0, end: 1),
                  curve: Curves.easeOutCubic,
                  builder: (_, value, child) => Transform.translate(
                    offset: Offset(0, 34 * (1 - value)),
                    child: Opacity(opacity: value, child: child),
                  ),
                  child: Card(
                    child: ListTile(
                      key: Key('group-${event.id}'),
                      leading: CircleAvatar(
                        backgroundColor: scheme.primaryContainer,
                        child: Icon(
                          _eventIcon(event),
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      title: Text(_title(event)),
                      subtitle: Text(
                        regionName == null
                            ? _date(event)
                            : '${_date(event)} · ${_location(event)}',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.pop(sheet);
                        _details(event);
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  List<Marker> _markers(List<List<HistoricalEvent>> groups) => [
    for (final group in groups)
      Marker(
        point: LatLng(group.first.latitude, group.first.longitude),
        width: 44,
        height: 44,
        child: AtlasMapPin(
          key: Key('marker-${group.first.id}'),
          tooltip: group.length == 1
              ? _title(group.first)
              : '${label('Событий рядом', 'Жақын оқиғалар', 'Nearby events')}: ${group.length}\n${group.map(_title).join('\n')}',
          onTap: () => _openGroup(group),
          icon: _eventIcon(group.first),
          color: _eventColor(group.first),
          count: group.length,
          selected: group.any((e) => e.id == _selected),
        ),
      ),
  ];

  @override
  void dispose() {
    _stopYears();
    WidgetsBinding.instance.removeObserver(this);
    _zoomAnimation.dispose();
    _map.dispose();
    _kazakh.dispose();
    _library.dispose();
    _sheetExtent.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _period() async {
    final result = await showDialog<(int?, int?)>(
      context: context,
      builder: (_) => PeriodDialog(
        kazakh: _kazakh.value,
        english: _english,
        from: _fromYear,
        to: _toYear,
      ),
    );
    if (!mounted || result == null) return;
    _applyFilter(() {
      _fromYear = result.$1;
      _toYear = result.$2;
    });
  }

  Future<void> _yearPicker() async {
    setState(_stopYears);
    final min = historicalEvents
        .map((e) => e.alternativeStartYear ?? e.year)
        .reduce((a, b) => a < b ? a : b);
    final max = historicalEvents
        .map((e) => e.endYear ?? e.year)
        .reduce((a, b) => a > b ? a : b);
    final result = await showModalBottomSheet<(int?, int?)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => YearPickerSheet(
        english: _english,
        kazakh: _kazakh.value,
        minYear: min,
        maxYear: max,
        initialYear: _fromYear ?? min,
      ),
    );
    if (!mounted || result == null) return;
    _applyFilter(() {
      _fromYear = result.$1;
      _toYear = result.$2;
    });
  }

  void _onTileError() {
    if (_tileError) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _detailedMap && !_tileError) {
        setState(() => _tileError = true);
      }
    });
  }

  void _savedEvents() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ListenableBuilder(
          listenable: _library,
          builder: (_, _) {
            final saved = historicalEvents
                .where((e) => _library.contains(e.id))
                .toList();
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              children: [
                Text(
                  label('Избранное', 'Таңдаулылар', 'Bookmarks'),
                  style: Theme.of(sheet).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                if (saved.isEmpty)
                  Text(
                    label(
                      'Нажмите закладку в карточке события, чтобы сохранить его здесь.',
                      'Оқиғаны осында сақтау үшін оның карточкасындағы бетбелгіні басыңыз.',
                      'Tap the bookmark in an event article to save it here.',
                    ),
                  ),
                for (final event in saved)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(_title(event)),
                    subtitle: Text(_date(event)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.pop(sheet);
                      _details(event);
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _details(HistoricalEvent event) {
    setState(_stopYears);
    FocusManager.instance.primaryFocus?.unfocus();
    final sourceAnchor = GlobalKey();
    final startAnchor = GlobalKey();
    void jumpTo(GlobalKey key) {
      final target = key.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
        );
      }
    }

    setState(() => _selected = event.id);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (context) => ValueListenableBuilder(
        valueListenable: _kazakh,
        builder: (context, kk, child) => SafeArea(
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: .82,
            minChildSize: .58,
            maxChildSize: .94,
            builder: (context, scroll) => Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          label(
                            'Карточка события',
                            'Оқиға туралы',
                            'Event article',
                          ),
                          style: TextStyle(
                            color: _ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ListenableBuilder(
                        listenable: _library,
                        builder: (_, _) {
                          final saved = _library.contains(event.id);
                          return IconButton(
                            key: const Key('bookmark-event'),
                            tooltip: saved
                                ? label(
                                    'Убрать из избранного',
                                    'Таңдаулылардан өшіру',
                                    'Remove bookmark',
                                  )
                                : label(
                                    'В избранное',
                                    'Таңдаулыларға қосу',
                                    'Bookmark',
                                  ),
                            onPressed: () => _library.toggle(event.id),
                            icon: Icon(
                              saved ? Icons.bookmark : Icons.bookmark_border,
                            ),
                          );
                        },
                      ),
                      IconButton(
                        tooltip: label('Закрыть', 'Жабу', 'Close'),
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      TextButton(
                        key: const Key('reading-to-start'),
                        onPressed: () => jumpTo(startAnchor),
                        child: Text(label('К началу', 'Басына', 'Back to top')),
                      ),
                      TextButton(
                        key: const Key('reading-to-sources'),
                        onPressed: () => jumpTo(sourceAnchor),
                        child: Text(
                          label(
                            'К источникам',
                            'Дереккөздерге',
                            'Go to sources',
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          setState(() => _english = false);
                          _kazakh.value = !_kazakh.value;
                        },
                        icon: const Icon(Icons.translate, size: 18),
                        label: Text(kk ? 'Русский' : 'Қазақша'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: SingleChildScrollView(
                    key: const Key('event-reading-scroll'),
                    controller: scroll,
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(key: startAnchor),
                        Text(
                          _date(event),
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            color: _gold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _title(event),
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: _ink,
                              ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.place_outlined, size: 18),
                            const SizedBox(width: 6),
                            Expanded(child: Text(_location(event))),
                          ],
                        ),
                        const SizedBox(height: 24),
                        if (eventChronologies.containsKey(event.id)) ...[
                          FilledButton.icon(
                            key: const Key('open-chronology'),
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.of(this.context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ChronologyScreen(
                                    event: event,
                                    kazakh: _kazakh,
                                    startPosition: _library.position(event.id),
                                    onSave: (p) =>
                                        _library.remember(event.id, p),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.play_circle_outline),
                            label: Text(
                              _library.position(event.id) > 0
                                  ? label(
                                      'Продолжить просмотр',
                                      'Көруді жалғастыру',
                                      'Continue viewing',
                                    )
                                  : label(
                                      'Посмотреть хронологию',
                                      'Хронологияны көру',
                                      'View chronology',
                                    ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                        OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => EventAssistantScreen(
                                event: event,
                                kazakh: kk,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.auto_awesome_outlined),
                          label: Text(
                            label(
                              'Спросить ИИ',
                              'ЖИ-ден сұрау',
                              'Ask the assistant',
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.edit_note),
                          label: Text(
                            label(
                              'Учебная заметка и источники',
                              'Оқу жазбасы мен дереккөздер',
                              'Study note and sources',
                            ),
                          ),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  StudyScreen(event: event, kazakh: kk),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (_english)
                          Text(
                            'Article language: Russian · Қазақша ↑',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        Text(
                          event.summary(kk),
                          style: TextStyle(fontSize: 16, height: 1.6),
                        ),
                        const SizedBox(height: 24),
                        if (event.details case final details?)
                          EventReading(details: details, kazakh: kk),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                label(
                                  'Что важно учитывать',
                                  'Нені ескеру керек',
                                  'Reading notes',
                                ),
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                event.note(kk),
                                style: TextStyle(height: 1.5),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        OutlinedButton.icon(
                          key: const Key('report-event-error'),
                          onPressed: () {
                            Navigator.pop(context);
                            _feedback(event: event, correction: true);
                          },
                          icon: const Icon(Icons.flag_outlined),
                          label: Text(
                            label(
                              'Сообщить о неточности',
                              'Дәлсіздік туралы хабарлау',
                              'Report an inaccuracy',
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          key: sourceAnchor,
                          label('Источники', 'Дереккөздер', 'Sources'),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        ...event.allSources.map(
                          (s) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.title,
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 4),
                                SelectableText(
                                  s.url,
                                  style: TextStyle(color: _ink, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Text(
                          label(
                            'Казахский текст: редакторская проверка предстоит.',
                            'Қазақша мәтін редакторлық тексеруді қажет етеді.',
                            'The Kazakh text awaits editorial review.',
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          key: const Key('copy-event-sources'),
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(
                                text: event.allSources
                                    .map((s) => '${s.title}\n${s.url}')
                                    .join('\n\n'),
                              ),
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  label(
                                    'Источники скопированы',
                                    'Дереккөздер көшірілді',
                                    'Sources copied',
                                  ),
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy_outlined),
                          label: Text(
                            label(
                              'Скопировать источники',
                              'Дереккөздерді көшіру',
                              'Copy sources',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _sources() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        label(
          'Об атласе и источниках',
          'Атлас және дереккөздер',
          'About and sources',
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label(
                'Учебный атлас Казахского ханства и народных движений XVIII–XIX веков. Отметки показывают районы событий приблизительно. Подложка отображает современную географию, а не исторические границы.',
                'Қазақ хандығы мен XVIII–XIX ғасырлардағы халық қозғалыстарының оқу атласы. Белгілер оқиғалардың өңірлерін шамамен көрсетеді. Негізгі карта тарихи шекараларды емес, қазіргі географияны көрсетеді.',
                'An educational atlas of the Kazakh Khanate and popular movements of the 18th and 19th centuries. Pins show approximate event locations. The basemap shows present-day geography.',
              ),
            ),
            const SizedBox(height: 16),
            ...{
              for (final source in historicalEvents.expand((e) => e.allSources))
                source.url: source,
            }.values.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SelectableText('${s.title}\n${s.url}'),
              ),
            ),
            Text(
              label(
                'Историческая территория: Cliopatria v0.2.1, Seshat Global History Databank (Bennett, Mutch, Chalstrey и соавт.). Это обзорная научная реконструкция с неопределёнными границами. Показан диапазон исходного среза; промежуточные границы не выдумываются. Координаты округлены до пяти знаков.',
                'Тарихи аумақ: Cliopatria v0.2.1, Seshat Global History Databank (Bennett, Mutch, Chalstrey және басқалар). Бұл шекаралары анық емес ғылыми шолу реконструкциясы. Бастапқы кескіннің жылдар аралығы көрсетілген; аралық шекаралар ойдан қосылмайды. Координаттар бес таңбаға дейін дөңгелектелген.',
                'Historical reconstructions: Cliopatria v0.2.1, Seshat Global History Databank (Bennett, Mutch, Chalstrey et al.). Outlines are approximate and retain their documented date ranges.',
              ),
            ),
            const SelectableText(
              'https://github.com/Seshat-Global-History-Databank/cliopatria\nhttps://doi.org/10.1038/s41597-025-04516-9\nCC BY 4.0: https://creativecommons.org/licenses/by/4.0/',
            ),
            const SizedBox(height: 16),
            const SelectableText(
              '© OpenStreetMap contributors · ODbL\nhttps://www.openstreetmap.org/copyright',
            ),
            const SizedBox(height: 12),
            Text(
              label(
                'Физическая география и контур современного Казахстана: Natural Earth, 1:50m. Обзорная геометрия; при сильном увеличении линия упрощена.',
                'Физикалық география және Қазақстанның қазіргі шекарасы: Natural Earth, 1:50m. Бұл — шолу картасы; қатты үлкейткенде шекара сызығының жеңілдетілгені көрінеді.',
                'Physical geography and the outline of present-day Kazakhstan: Natural Earth. Geometry is generalised for overview scales.',
              ),
            ),
            const SelectableText(
              'https://www.naturalearthdata.com/ · Public domain',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(label('Закрыть', 'Жабу', 'Close')),
        ),
      ],
    ),
  );

  void _moveCamera(LatLng center, double zoom, {bool animate = true}) {
    _zoomAnimation.stop();
    if (!animate || MediaQuery.disableAnimationsOf(context)) {
      _map.move(center, zoom);
      return;
    }
    final camera = _map.camera;
    _startCenter = camera.center;
    _endCenter = center;
    _zoomStart = camera.zoom;
    _zoomEnd = zoom;
    _zoomAnimation.forward(from: 0);
  }

  void _zoom(double delta) {
    final camera = _map.camera;
    final target =
        ((_zoomAnimation.isAnimating ? _zoomEnd : camera.zoom) + delta).clamp(
          3.0,
          15.0,
        );
    _zoomAnimation.stop();
    if (MediaQuery.disableAnimationsOf(context)) {
      _map.move(camera.center, target);
      return;
    }
    _zoomStart = camera.zoom;
    _zoomEnd = target;
    _startCenter = _endCenter = camera.center;
    _zoomAnimation.forward(from: 0);
  }

  void _resetFilters() => _applyFilter(() {
    _fromYear = _toYear = null;
    _regionId = null;
    _category = 0;
    _includeOutside = false;
    _includeUncertain = true;
    _search.clear();
  });

  void _openMenu(String value) {
    setState(_stopYears);
    switch (value) {
      case 'saved':
        _savedEvents();
      case 'historical-events':
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const HistoricalEventsScreen(),
          ),
        );
      case 'theme':
        showAtlasThemePicker(context, _kazakh.value, english: _english);
      case 'sources':
        _sources();
      case 'suggest':
        _feedback();
      case 'error':
        _feedback(correction: true);
      case 'map-style':
        setState(() {
          _detailedMap = !_detailedMap;
          _tileError = false;
          _tileSession++;
        });
    }
  }

  Widget _menu() => PopupMenuButton<String>(
    key: const Key('atlas-menu'),
    tooltip: label('Меню', 'Мәзір', 'Menu'),
    icon: const Icon(Icons.more_horiz, color: AtlasPalette.paper),
    onSelected: _openMenu,
    itemBuilder: (_) => [
      for (final (value, icon, name) in [
        (
          'historical-events',
          Icons.history_edu_outlined,
          label('Исторические события', 'Тарихи оқиғалар', 'Historical events'),
        ),
        (
          'saved',
          Icons.bookmark_border,
          label('Избранное', 'Таңдаулылар', 'Bookmarks'),
        ),
        if (widget.loadTiles)
          (
            'map-style',
            Icons.layers_outlined,
            _detailedMap
                ? label(
                    'Вернуть карту атласа',
                    'Атлас картасына оралу',
                    'Use atlas map',
                  )
                : label(
                    'Подробная карта OpenStreetMap',
                    'OpenStreetMap толық картасы',
                    'Detailed OpenStreetMap',
                  ),
          ),
        (
          'theme',
          Icons.contrast,
          label('Тема оформления', 'Көрініс тақырыбы', 'Appearance'),
        ),
        (
          'suggest',
          Icons.add_comment_outlined,
          label('Предложить событие', 'Оқиға ұсыну', 'Suggest an event'),
        ),
        (
          'error',
          Icons.flag_outlined,
          label(
            'Сообщить об ошибке',
            'Қате туралы хабарлау',
            'Report a problem',
          ),
        ),
        (
          'sources',
          Icons.menu_book_outlined,
          label(
            'Об атласе и источниках',
            'Атлас және дереккөздер',
            'About and sources',
          ),
        ),
      ])
        PopupMenuItem(
          key: Key('menu-$value'),
          value: value,
          child: Row(
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 12),
              Flexible(child: Text(name)),
            ],
          ),
        ),
    ],
  );

  void _navigate(int index) {
    HapticFeedback.selectionClick();
    setState(_stopYears);
    if (index == 2) {
      _regions();
      return;
    }
    if (index == 3) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TerritoryScreen(
            initialYear: _mapYear,
            kazakh: _kazakh,
            loadTiles: widget.loadTiles,
            onSelectEvent: _details,
            onExplorePeriod: (from, to) => setState(() {
              _fromYear = from;
              _toYear = to;
              _search.clear();
              _regionId = null;
              _category = 0;
              _includeUncertain = true;
              _includeOutside = false;
              _timelineMode = true;
            }),
          ),
        ),
      );
      return;
    }
    final wasTimeline = _timelineMode;
    if (wasTimeline != (index == 1)) _sheetExtent.value = null;
    setState(() => _timelineMode = index == 1);
    if (wasTimeline && !_timelineMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _overview();
      });
    }
  }

  Widget _navigation() => NavigationBar(
    height: 60,
    selectedIndex: _timelineMode ? 1 : 0,
    onDestinationSelected: _navigate,
    destinations: [
      for (final (id, icon, active, name) in [
        (
          'map-mode',
          Icons.explore_outlined,
          Icons.explore,
          label('Карта', 'Карта', 'Atlas'),
        ),
        (
          'view-mode',
          Icons.view_timeline_outlined,
          Icons.view_timeline,
          label('Лента', 'Оқиғалар', 'Timeline'),
        ),
        (
          'regions-mode',
          Icons.location_city_outlined,
          Icons.location_city,
          label('Области', 'Облыстар', 'Regions'),
        ),
        (
          'territory-mode',
          Icons.layers_outlined,
          Icons.layers,
          label('Периоды', 'Кезеңдер', 'Periods'),
        ),
      ])
        NavigationDestination(
          key: Key(id),
          icon: Icon(icon),
          selectedIcon: Icon(active),
          label: name,
        ),
    ],
  );

  Widget _filters() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      spacing: 6,
      children: [
        ActionChip(
          key: const Key('period-filter'),
          avatar: const Icon(Icons.date_range_outlined, size: 16),
          label: Text(
            _fromYear == null && _toYear == null
                ? label('Период', 'Кезең', 'Period')
                : '${_fromYear ?? '…'}–${_toYear ?? '…'}',
          ),
          onPressed: _period,
        ),
        for (final (i, name) in [
          label('Все события', 'Барлық оқиғалар', 'All events'),
          label('Государство', 'Мемлекет', 'State'),
          label('Сражения', 'Шайқастар', 'Battles'),
          label('Дипломатия', 'Дипломатия', 'Diplomacy'),
          label('Трагические события', 'Қасіретті оқиғалар', 'Tragedies'),
          label('Право и общество', 'Құқық және қоғам', 'Law and society'),
        ].indexed)
          ChoiceChip(
            key: Key('category-$i'),
            label: Text(name),
            selected: _category == i,
            onSelected: (_) => _applyFilter(() => _category = i),
          ),
        FilterChip(
          key: const Key('outside-filter'),
          label: Text(
            label(
              'Связанные вне Казахстана',
              'Қазақстаннан тыс байланысты оқиғалар',
              'Outside Kazakhstan',
            ),
          ),
          selected: _includeOutside,
          onSelected: (v) => _applyFilter(() => _includeOutside = v),
        ),
        FilterChip(
          key: const Key('uncertain-filter'),
          label: Text(
            label(
              '≈ Приблизительные даты',
              '≈ Шамамен берілген мерзімдер',
              '≈ Approximate dates',
            ),
          ),
          selected: _includeUncertain,
          onSelected: (v) => _applyFilter(() => _includeUncertain = v),
        ),
      ],
    ),
  );

  Widget _searchTools() => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: AtlasSearchBar(
            controller: _search,
            label: label,
            filtersOpen: _filtersOpen,
            onChanged: (value) {
              if (value.trim().isEmpty) {
                _applyFilter(() {});
              } else {
                setState(() {});
              }
            },
            onSearch: () {
              FocusScope.of(context).unfocus();
              if (!_timelineMode) _overview();
            },
            onClear: () => _applyFilter(_search.clear),
            onFilters: () => setState(() => _filtersOpen = !_filtersOpen),
          ),
        ),
        if (_filtersOpen) _filters(),
        if (_regionId != null)
          InputChip(
            key: const Key('active-region'),
            label: Text(
              _regionName(
                kazakhstanRegions.singleWhere((r) => r.id == _regionId),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onDeleted: () => _applyFilter(() => _regionId = null),
          ),
      ],
    ),
  );

  Widget _yearBar() => YearNavigationBar(
    kazakh: _kazakh.value,
    english: _english,
    year: _mapYear,
    periodLabel: _mapYear == null && (_fromYear != null || _toYear != null)
        ? '${_fromYear ?? '…'}–${_toYear ?? '…'}'
        : null,
    playing: _yearPlayback != null,
    onPlay: _toggleYears,
    onChoose: _yearPicker,
    onPeriod: _period,
    onChangeEnd: () {
      if (!_timelineMode) _overview();
    },
    onReset: () => _applyFilter(() {
      _fromYear = _toYear = null;
    }),
    onChanged: (year) => setState(() {
      _stopYears();
      _fromYear = _toYear = year;
    }),
  );

  Widget _periodInfo(List<HistoricalEvent> events) {
    final frame = _territory;
    final year = _mapYear;
    final nearest = year == null || frame != null
        ? null
        : nearestTerritoryYear(year);
    final rulers = year == null
        ? ''
        : reignsForYear(year)
              .map(
                (r) => _english
                    ? r.en
                    : _kazakh.value
                    ? r.kk
                    : r.ru,
              )
              .join(' / ');
    final affiliations = affiliatedLandsForYear(year);
    final text = frame != null
        ? label(
            '≈ Ханство · срез ${frame.periodLabel}',
            '≈ Хандық аумағы · ${frame.periodLabel}',
            '≈ Khanate · ${frame.periodLabel}',
          )
        : year != null
        ? label(
            '$year · нет реконструкции в источнике',
            '$year · шекара дерегі жоқ',
            '$year · no documented boundary',
          )
        : label(
            'Для территории выберите один год',
            'Аумақты көру үшін бір жылды таңдаңыз',
            'Choose one year for the boundary',
          );
    final uncertain = events.where((e) => e.uncertainDate).length;
    return Align(
      alignment: Alignment.centerLeft,
      child: AtlasGlassPanel(
        blur: false,
        radius: 14,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: TextButton(
                  key: const Key('territory-period-label'),
                  onPressed: _territorySlices,
                  child: Text(
                    [
                      if (rulers.isNotEmpty) rulers,
                      text,
                      ...affiliations.map(
                        (land) => land.name(_kazakh.value, english: _english),
                      ),
                    ].join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (nearest != null)
                TextButton(
                  key: const Key('nearest-territory-year'),
                  onPressed: () => _applyFilter(() {
                    _fromYear = _toYear = nearest;
                  }),
                  child: Text('$nearest →'),
                ),
              if (uncertain > 0)
                Tooltip(
                  message: label(
                    'Приблизительные даты',
                    'Шамамен берілген мерзімдер',
                    'Approximate dates',
                  ),
                  child: Text('≈ $uncertain'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cartography(List<HistoricalEvent> events) {
    final groups = groupNearbyEvents(
      events.where((e) => e.showOnMap).toList(),
      _mapZoom,
    );
    return FlutterMap(
      mapController: _map,
      options: MapOptions(
        initialCenter: _center,
        initialZoom: 4,
        minZoom: 3,
        maxZoom: 15,
        backgroundColor: atlasMapBackground(context),
        onMapReady: () => _overview(animate: false),
        onPositionChanged: (camera, hasGesture) {
          if (hasGesture) _zoomAnimation.stop();
          final zoom = camera.zoom.floor();
          if (_mapZoom != zoom) setState(() => _mapZoom = zoom);
        },
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        AtlasBasemap(
          languageCode: _english
              ? 'en'
              : _kazakh.value
              ? 'kk'
              : 'ru',
        ),
        if (_detailedMap && widget.loadTiles)
          TileLayer(
            key: ValueKey(_tileSession),
            tileBuilder: (context, tile, _) => ColorFiltered(
              colorFilter: atlasTileFilter(context),
              child: tile,
            ),
            urlTemplate: const String.fromEnvironment(
              'MAP_TILE_URL',
              defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            ),
            userAgentPackageName: 'com.example.khanate_atlas',
            errorTileCallback: (_, _, _) => _onTileError(),
          ),
        const KazakhstanBoundaryLayer(),
        if (_territory case final territory?)
          HistoricalTerritoryLayer(territory: territory),
        if (affiliatedLandsForYear(_mapYear) case final lands
            when lands.isNotEmpty)
          AffiliatedLandLayer(
            lands: lands,
            kazakh: _kazakh.value,
            english: _english,
          ),
        if (_regionId != null)
          CircleLayer(
            circles: [
              for (final r in kazakhstanRegions.where((r) => r.id == _regionId))
                CircleMarker(
                  point: LatLng(r.latitude, r.longitude),
                  radius: 24,
                  color: AtlasPalette.gold.withValues(alpha: .22),
                  borderColor: AtlasPalette.gold,
                  borderStrokeWidth: 2,
                ),
            ],
          ),
        MarkerLayer(
          markers: [
            ..._regionMarkers(events, _kazakh.value),
            ..._markers(groups),
          ],
        ),
      ],
    );
  }

  Widget _mapTools() => AtlasGlassPanel(
    radius: 20,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _control(
          Icons.remove,
          label('Отдалить', 'Кішірейту', 'Zoom out'),
          () => _zoom(-1),
        ),
        _control(
          Icons.add,
          label('Приблизить', 'Үлкейту', 'Zoom in'),
          () => _zoom(1),
        ),
        _control(
          Icons.center_focus_strong_outlined,
          label('Обзор карты', 'Картаға шолу', 'Fit map'),
          _overview,
        ),
        _control(
          Icons.info_outline_rounded,
          label('Цвета событий', 'Оқиғалардың түстері', 'Map legend'),
          _legend,
        ),
      ],
    ),
  );

  Widget _attribution() => Align(
    alignment: Alignment.centerLeft,
    child: InkWell(
      onTap: _sources,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: .94),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          [
            if (_detailedMap) '© OpenStreetMap contributors',
            'Natural Earth',
            if (_territory != null) 'Cliopatria CC BY 4.0',
          ].join(' · '),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10),
        ),
      ),
    ),
  );

  Widget _eventSheet(List<HistoricalEvent> events) => AtlasEventSheet(
    events: events,
    showDiscovery: _regionId == null,
    kazakh: _kazakh.value,
    english: _english,
    colorFor: _eventColor,
    iconFor: _eventIcon,
    eventTitle: _title,
    eventDate: _date,
    eventLocation: _location,
    onReset: _resetFilters,
    onExtentChanged: (size) {
      if (_sheetExtent.value != size) _sheetExtent.value = size;
    },
    onSelect: (event) {
      if (event.showOnMap) {
        _moveCamera(LatLng(event.latitude, event.longitude), 7);
      }
      _details(event);
    },
  );

  Widget _mapOverlays(
    List<HistoricalEvent> events,
    double mapHeight,
  ) => LayoutBuilder(
    builder: (context, box) {
      final h = box.maxHeight;
      final bigText = MediaQuery.textScalerOf(context).scale(21);
      final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0 && h < 330;
      final sideBySide = box.maxWidth >= 660 && mapHeight < 350;
      if (sideBySide && !keyboard && h >= 80) {
        _mapInsets = EdgeInsets.fromLTRB(
          42,
          math.min(mapHeight * .47, mapHeight - h + 18),
          42,
          math.min(50, mapHeight * .16),
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: math.min(380, box.maxWidth * .47),
              child: _eventSheet(events),
            ),
            Positioned(
              right: 12,
              bottom: 8,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _mapTools(),
                  const SizedBox(height: 3),
                  _attribution(),
                ],
              ),
            ),
          ],
        );
      }
      final showSheet = !keyboard && h > 155;
      final initialSheet = (150 + (bigText - 21) * 2)
          .clamp(0, math.max(0, (h - 8) * .63))
          .toDouble();
      final visibleYear =
          h >= 245 && !keyboard && !(box.maxWidth >= 660 && mapHeight < 350);
      return Stack(
        fit: StackFit.expand,
        children: [
          ValueListenableBuilder<double?>(
            valueListenable: _sheetExtent,
            builder: (context, extent, child) {
              final sheet = showSheet
                  ? 8 + (extent == null ? initialSheet : (h - 8) * extent)
                  : 0.0;
              final initialBottom =
                  initialSheet +
                  (visibleYear ? (box.maxWidth < 515 ? 104 : 78) : 12);
              _mapInsets = EdgeInsets.fromLTRB(
                math.min(38, box.maxWidth * .10),
                math.min(mapHeight * .32, mapHeight - h + 48),
                math.min(38, box.maxWidth * .10),
                math.min(mapHeight * .52, initialBottom + 25),
              );
              final room = h - sheet;
              return Positioned(
                left: 12,
                right: 12,
                bottom: sheet + 3,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 604),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (room > 130 || !visibleYear)
                          Align(
                            alignment: Alignment.centerRight,
                            child: _mapTools(),
                          ),
                        if (room > 65)
                          Row(
                            children: [
                              if (!_detailedMap)
                                Expanded(
                                  flex: 3,
                                  child: IgnorePointer(
                                    child: Text(
                                      label(
                                        'Места ≈ · обзор областей',
                                        'Орындар шамамен берілген · өңірлерге шолу',
                                        'Approximate locations · region guides',
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(fontSize: 10),
                                    ),
                                  ),
                                ),
                              if (!_detailedMap) const SizedBox(width: 8),
                              Flexible(flex: 2, child: _attribution()),
                            ],
                          ),
                        if (visibleYear && room >= 91) _yearBar(),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          if (showSheet) Positioned.fill(child: _eventSheet(events)),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _kazakh,
    builder: (context, kk, _) {
      final events = _events;
      return Scaffold(
        bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
            ? null
            : _navigation(),
        body: Column(
          children: [
            AtlasMasthead(
              label: label,
              nextLanguage: _english
                  ? 'РУС'
                  : kk
                  ? 'EN'
                  : 'ҚАЗ',
              onLanguage: _nextLanguage,
              onYear: _yearPicker,
              menu: _menu(),
            ),
            Expanded(
              child: SafeArea(
                top: false,
                bottom: false,
                child: LayoutBuilder(
                  builder: (context, box) {
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        Offstage(
                          offstage: _timelineMode,
                          child: _cartography(events),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: box.maxHeight * .52,
                              ),
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (!_timelineMode &&
                                        box.maxWidth >= 660 &&
                                        box.maxHeight < 350)
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(child: _searchTools()),
                                          Expanded(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                    0,
                                                    8,
                                                    12,
                                                    0,
                                                  ),
                                              child: _yearBar(),
                                            ),
                                          ),
                                        ],
                                      )
                                    else
                                      _searchTools(),
                                    if (!_timelineMode &&
                                        (_fromYear != null || _toYear != null))
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          12,
                                          4,
                                          12,
                                          0,
                                        ),
                                        child: _periodInfo(events),
                                      ),
                                    if (_detailedMap &&
                                        _tileError &&
                                        !_timelineMode)
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: TextButton.icon(
                                          onPressed: () => setState(() {
                                            _tileError = false;
                                            _tileSession++;
                                          }),
                                          icon: const Icon(Icons.refresh),
                                          label: Text(
                                            label(
                                              'Повторить загрузку карты',
                                              'Картаны қайта жүктеу',
                                              'Retry detailed map',
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              child: _timelineMode
                                  ? Column(
                                      children: [
                                        if (box.maxHeight > 230 &&
                                            (box.maxWidth >= 400 ||
                                                MediaQuery.textScalerOf(context)
                                                        .scale(1) <
                                                    1.25))
                                          Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                              12,
                                              6,
                                              12,
                                              0,
                                            ),
                                            child: _yearBar(),
                                          ),
                                        Expanded(
                                          child: EventTimeline(
                                            events: events,
                                            kazakh: kk,
                                            english: _english,
                                            onSelect: _details,
                                          ),
                                        ),
                                      ],
                                    )
                                  : _mapOverlays(events, box.maxHeight),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  void _territorySlices() {
    setState(_stopYears);
    final frame = _territory;
    if (frame == null) {
      _navigate(3);
      return;
    }
    final index = historicalTerritories.indexOf(frame);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          children: [
            FilledButton.tonalIcon(
              onPressed: () {
                Navigator.pop(sheet);
                _navigate(3);
              },
              icon: const Icon(Icons.account_balance_outlined),
              label: Text(
                label(
                  'Ханы и источники',
                  'Хандар мен дереккөздер',
                  'Rulers and sources',
                ),
              ),
            ),
            Text(
              frame.periodLabel,
              style: Theme.of(sheet).textTheme.headlineMedium,
            ),
            Text(
              label(
                'Период реконструкции по Cliopatria',
                'Cliopatria дерегіндегі кезең',
                'Reconstruction period according to Cliopatria',
              ),
            ),
            const SizedBox(height: 12),
            Text(_yearContext(_mapYear!)),
            const Divider(),
            for (final delta in [-1, 1])
              if (index + delta >= 0 &&
                  index + delta < historicalTerritories.length)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    delta < 0 ? Icons.arrow_back : Icons.arrow_forward,
                  ),
                  title: Text(
                    delta < 0
                        ? label(
                            'Предыдущий срез',
                            'Алдыңғы кезең',
                            'Previous reconstruction',
                          )
                        : label(
                            'Следующий срез',
                            'Келесі кезең',
                            'Next reconstruction',
                          ),
                  ),
                  subtitle: Text(
                    historicalTerritories[index + delta].periodLabel,
                  ),
                  onTap: () {
                    Navigator.pop(sheet);
                    _applyFilter(() {
                      _fromYear = historicalTerritories[index + delta].fromYear;
                      _toYear = _fromYear;
                    });
                  },
                ),
          ],
        ),
      ),
    );
  }

  Widget _control(IconData icon, String tooltip, VoidCallback onPressed) =>
      IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        color: _ink,
        constraints: const BoxConstraints.tightFor(width: 44, height: 44),
        icon: Icon(icon, size: 21),
      );
}
