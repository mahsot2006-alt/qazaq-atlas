import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'kazakhstan_boundary_layer.dart';
import 'map_style.dart';

class TerritoryReferenceMap extends StatelessWidget {
  const TerritoryReferenceMap({
    super.key,
    required this.kazakh,
    required this.loadTiles,
  });
  final bool kazakh, loadTiles;

  @override
  Widget build(BuildContext context) {
    final landmarks = [
      (const LatLng(45, 65), 'Сырдарья', 'Сырдария'),
      (const LatLng(45, 78), 'Жетысу', 'Жетісу'),
      (const LatLng(48.65, 66.95), 'Улытау', 'Ұлытау'),
      (const LatLng(46.5, 74.8), 'Балхаш', 'Балқаш'),
      (const LatLng(49.4, 75.5), 'Каркаралы', 'Қарқаралы'),
      (const LatLng(48, 51.8), 'Яик / Урал', 'Жайық'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          kazakh ? 'Географиялық бағдарлар' : 'Географические ориентиры',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          kazakh
              ? 'Көк жиек — қазіргі Қазақстан. Белгілер өңірлерді, өзен мен тауларды шамамен көрсетеді. Олар иеліктер шекарасын немесе жеке оқиға орнын белгілемейді.'
              : 'Синий контур — современный Казахстан. Метки приблизительно обозначают регионы, реку и горы. Они не задают границу владений или место отдельного события.',
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 280,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: FlutterMap(
              options: MapOptions(
                backgroundColor: atlasMapBackground(context),
                initialCenter: LatLng(47, 66),
                initialZoom: 3.8,
                minZoom: 3,
                maxZoom: 7,
                interactionOptions: InteractionOptions(
                  flags:
                      InteractiveFlag.pinchMove |
                      InteractiveFlag.pinchZoom |
                      InteractiveFlag.doubleTapZoom |
                      InteractiveFlag.scrollWheelZoom,
                ),
              ),
              children: [
                if (loadTiles)
                  TileLayer(
                    tileBuilder: (context, tileWidget, tile) => ColorFiltered(
                      colorFilter: atlasTileFilter(context),
                      child: tileWidget,
                    ),
                    urlTemplate: const String.fromEnvironment(
                      'MAP_TILE_URL',
                      defaultValue:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    ),
                    userAgentPackageName: 'com.example.khanate_atlas',
                  ),
                const KazakhstanBoundaryLayer(),
                MarkerLayer(
                  markers: [
                    for (final (point, ru, kk) in landmarks)
                      Marker(
                        point: point,
                        width: 110,
                        height: 48,
                        child: Column(
                          children: [
                            Icon(
                              Icons.circle_outlined,
                              color: Theme.of(context).colorScheme.primary,
                              size: 16,
                            ),
                            Container(
                              color: Theme.of(context).colorScheme.surface,
                              padding: const EdgeInsets.all(3),
                              child: Text(
                                kazakh ? kk : ru,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                Align(
                  alignment: Alignment.bottomLeft,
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
        const SizedBox(height: 12),
        Text(
          kazakh
              ? 'Мәтіндік негіз: Қазақстан тарихы. 2-том. Алматы: Атамұра, 2010, 365-бет (қарау құралында 367-бет).'
              : 'Текстовая основа: История Казахстана. Т. 2. Алматы: Атамура, 2010, с. 365 (страница 367 в просмотрщике).',
        ),
      ],
    );
  }
}
