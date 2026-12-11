import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../data/historical_territories.dart';

class HistoricalTerritoryLayer extends StatelessWidget {
  const HistoricalTerritoryLayer({super.key, required this.territory});

  final HistoricalTerritory territory;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final layer = PolygonLayer(
      polygons: [
        for (final polygon in territory.polygons)
          Polygon(
            points: polygon.first,
            holePointsList: polygon.length > 1 ? polygon.sublist(1) : null,
            color: dark ? const Color(0x43e8b761) : const Color(0x40d9a344),
            borderColor: dark
                ? const Color(0xffecc881)
                : const Color(0xff936222),
            borderStrokeWidth: 2.0,
          ),
      ],
    );
    if (MediaQuery.disableAnimationsOf(context)) return layer;

    // Reveal only the documented reconstruction. Interpolating outlines would
    // invent intermediate boundaries, especially when islands and holes change.
    return TweenAnimationBuilder<double>(
      key: ValueKey(territory.fromYear),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
      builder: (_, opacity, child) => Opacity(opacity: opacity, child: child),
      child: layer,
    );
  }
}
