import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../data/event_groups.dart';
import '../data/affiliated_lands.dart';
import 'affiliated_land_layer.dart';
import '../data/historical_event.dart';
import '../data/historical_territories.dart';
import 'historical_territory_layer.dart';
import 'kazakhstan_boundary_layer.dart';
import 'map_style.dart';
import 'territory_sources.dart';

class PeriodEventMap extends StatefulWidget {
  const PeriodEventMap({
    super.key,
    required this.events,
    required this.kazakh,
    required this.loadTiles,
    this.onSelect,
    this.territory,
    this.relations = const [],
    this.affiliatedLands = const [],
    this.showEvents = true,
  });

  final HistoricalTerritory? territory;
  final List<TerritoryRelation> relations;
  final List<AffiliatedLand> affiliatedLands;
  final bool showEvents;
  final List<HistoricalEvent> events;
  final bool kazakh, loadTiles;
  final ValueChanged<HistoricalEvent>? onSelect;

  @override
  State<PeriodEventMap> createState() => _PeriodEventMapState();
}

class _PeriodEventMapState extends State<PeriodEventMap> {
  final _map = MapController();
  bool _error = false;
  int _session = 0, _zoom = 5;
  List<HistoricalEvent> get _located =>
      widget.events.where((e) => e.showOnMap).toList();
  String tr(String ru, String kk) => widget.kazakh ? kk : ru;

  Color _color(HistoricalEvent event) => switch (event.kind) {
    EventKind.state => const Color(0xff203354),
    EventKind.battle => const Color(0xffb4543b),
    EventKind.diplomacy => const Color(0xff356db2),
    EventKind.tragedy => const Color(0xff72587e),
    EventKind.society => const Color(0xffa47724),
  };

  void _overview() {
    final points = [
      ..._located.map((e) => LatLng(e.latitude, e.longitude)),
      ...?widget.territory?.boundary,
      for (final land in widget.affiliatedLands) ...land.points,
    ];
    if (points.length < 2) {
      _map.move(
        points.isEmpty ? const LatLng(47, 67) : points.first,
        points.isEmpty ? 4 : 6,
      );
    } else {
      _map.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(points),
          padding: const EdgeInsets.all(54),
          maxZoom: 7,
        ),
      );
    }
  }

  void _open(List<HistoricalEvent> group) {
    if (group.length == 1) {
      widget.onSelect?.call(group.first);
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final event in group)
              ListTile(
                title: Text(event.title(widget.kazakh)),
                subtitle: Text(event.displayDate(widget.kazakh)),
                onTap: () {
                  Navigator.pop(context);
                  widget.onSelect?.call(event);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _tileError() {
    if (_error) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_error) setState(() => _error = true);
    });
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = groupNearbyEvents(_located, _zoom);
    final regionalEvents = widget.events
        .where((event) => !event.showOnMap)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('Карта периода', 'Кезең картасы'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          tr(
            'Отмечено мест: ${_located.length} · карточек: ${widget.events.length}',
            'Белгіленген орындар: ${_located.length} · карточкалар: ${widget.events.length}',
          ),
        ),
        const SizedBox(height: 8),
        Text(
          tr(
            'Карта: перемещение двумя пальцами; масштаб — жестом или кнопками.',
            'Карта: екі саусақпен жылжытыңыз; масштабты қимылмен немесе батырмалармен өзгертіңіз.',
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: 300,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    initialCenter: const LatLng(47, 67),
                    initialZoom: 4,
                    minZoom: 3,
                    maxZoom: 12,
                    backgroundColor: atlasMapBackground(context),
                    onMapReady: _overview,
                    onPositionChanged: (camera, _) {
                      if (camera.zoom.floor() != _zoom) {
                        setState(() => _zoom = camera.zoom.floor());
                      }
                    },
                    interactionOptions: const InteractionOptions(
                      flags:
                          InteractiveFlag.pinchMove |
                          InteractiveFlag.pinchZoom |
                          InteractiveFlag.doubleTapZoom |
                          InteractiveFlag.scrollWheelZoom,
                    ),
                  ),
                  children: [
                    if (widget.loadTiles)
                      TileLayer(
                        tileBuilder: (context, tileWidget, tile) =>
                            ColorFiltered(
                              colorFilter: atlasTileFilter(context),
                              child: tileWidget,
                            ),
                        key: ValueKey(_session),
                        urlTemplate: const String.fromEnvironment(
                          'MAP_TILE_URL',
                          defaultValue:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        ),
                        userAgentPackageName: 'com.example.khanate_atlas',
                        errorTileCallback: (_, _, _) => _tileError(),
                      ),
                    const KazakhstanBoundaryLayer(),
                    if (widget.territory case final territory?)
                      HistoricalTerritoryLayer(territory: territory),
                    if (widget.affiliatedLands.isNotEmpty)
                      AffiliatedLandLayer(
                        lands: widget.affiliatedLands,
                        kazakh: widget.kazakh,
                      ),
                    MarkerLayer(
                      markers: [
                        for (final relation in widget.relations)
                          Marker(
                            point: LatLng(relation.lat, relation.lng),
                            width: 34,
                            height: 34,
                            child: Tooltip(
                              triggerMode: TooltipTriggerMode.tap,
                              message: widget.kazakh
                                  ? relation.kk
                                  : relation.ru,
                              child: const Icon(
                                Icons.diamond_rounded,
                                color: relationColor,
                              ),
                            ),
                          ),
                        for (final group in groups)
                          Marker(
                            point: LatLng(
                              group.first.latitude,
                              group.first.longitude,
                            ),
                            width: 48,
                            height: 48,
                            child: IconButton.filled(
                              key: Key('period-marker-${group.first.id}'),
                              tooltip: group.length == 1
                                  ? group.first.title(widget.kazakh)
                                  : tr('События рядом', 'Жақын оқиғалар'),
                              style: IconButton.styleFrom(
                                backgroundColor: _color(group.first),
                                foregroundColor: Colors.white,
                                side: const BorderSide(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              onPressed: widget.onSelect == null
                                  ? null
                                  : () => _open(group),
                              icon: group.length == 1
                                  ? const Icon(Icons.place_outlined)
                                  : Text(
                                      '${group.length}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                if ((widget.showEvents &&
                        _located.isEmpty &&
                        widget.territory == null) ||
                    _error)
                  Positioned(
                    top: 10,
                    left: 10,
                    right: 10,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              !_error
                                  ? tr(
                                      'Для событий этого периода место пока не установлено. Они доступны в ленте.',
                                      'Бұл кезең оқиғаларының орны әлі анықталмаған. Оларды оқиғалар тізімінен көруге болады.',
                                    )
                                  : tr(
                                      'Карта не загрузилась. Карточки событий доступны.',
                                      'Карта жүктелмеді. Оқиға карточкалары қолжетімді.',
                                    ),
                            ),
                            if (_error)
                              TextButton(
                                onPressed: () => setState(() {
                                  _error = false;
                                  _session++;
                                }),
                                child: Text(tr('Повторить', 'Қайталау')),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: 10,
                  bottom: 30,
                  child: Row(
                    children: [
                      for (final delta in [1.0, -1.0])
                        IconButton.filledTonal(
                          tooltip: delta > 0
                              ? tr('Приблизить', 'Үлкейту')
                              : tr('Отдалить', 'Кішірейту'),
                          onPressed: () => _map.move(
                            _map.camera.center,
                            (_map.camera.zoom + delta).clamp(3.0, 12.0),
                          ),
                          icon: Icon(delta > 0 ? Icons.add : Icons.remove),
                        ),
                      IconButton.filledTonal(
                        tooltip: tr('Обзор периода', 'Кезеңге шолу'),
                        onPressed: _overview,
                        icon: const Icon(Icons.fit_screen),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ColoredBox(
                    color: Theme.of(context).colorScheme.surface,
                    child: Padding(
                      padding: EdgeInsets.all(4),
                      child: Text(
                        '© OpenStreetMap contributors',
                        style: TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (widget.affiliatedLands.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                for (final land in widget.affiliatedLands)
                  ActionChip(
                    avatar: Icon(
                      Icons.square_rounded,
                      color: affiliatedLandColor(land),
                    ),
                    label: Text(land.name(widget.kazakh)),
                    onPressed: () => showAffiliatedLand(
                      context,
                      land,
                      kazakh: widget.kazakh,
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Text(
          tr(
            'Синий контур — современный Казахстан. Золотая заливка — приблизительная территория выбранного года. Метки событий охватывают выбранный период.',
            'Көк жиек — қазіргі Қазақстан. Алтын түсті аумақ — таңдалған жылдың шамамен берілген аумағы. Оқиға белгілері таңдалған кезеңді қамтиды.',
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (widget.showEvents && regionalEvents.isNotEmpty)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            leading: const Icon(Icons.map_outlined),
            title: Text(
              tr('События без отдельной метки', 'Жеке белгісі жоқ оқиғалар'),
            ),
            children: [
              for (final event in regionalEvents)
                ListTile(
                  title: Text(event.title(widget.kazakh)),
                  subtitle: Text(
                    '${event.displayDate(widget.kazakh)} · ${event.place(widget.kazakh)}',
                  ),
                  onTap: widget.onSelect == null
                      ? null
                      : () => widget.onSelect!(event),
                ),
            ],
          ),
      ],
    );
  }
}
