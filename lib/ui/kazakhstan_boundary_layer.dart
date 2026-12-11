import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../data/kazakhstan_boundary.dart';

class KazakhstanBoundaryLayer extends StatelessWidget {
  const KazakhstanBoundaryLayer({super.key});

  static List<Polygon> _rings({required Color fill, required Color edge}) => [
    for (final ring in kazakhstanBoundary)
      Polygon(
        points: ring,
        color: fill,
        borderColor: edge,
        borderStrokeWidth: 1.65,
      ),
  ];

  static final _paper = _rings(
    fill: const Color(0x10348c79),
    edge: const Color(0xff487f72),
  );
  static final _night = _rings(
    fill: const Color(0x2074a892),
    edge: const Color(0xff86baaa),
  );

  @override
  Widget build(BuildContext context) => PolygonLayer(
    polygons: Theme.of(context).brightness == Brightness.dark ? _night : _paper,
  );
}
