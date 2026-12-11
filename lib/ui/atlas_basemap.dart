import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../data/atlas_geography.dart';

/// Offline physical map, drawn in the same Web Mercator projection as the pins.
class AtlasBasemap extends StatefulWidget {
  const AtlasBasemap({super.key, required this.languageCode});

  final String languageCode;

  @override
  State<AtlasBasemap> createState() => _AtlasBasemapState();
}

class _AtlasBasemapState extends State<AtlasBasemap> {
  (String, bool, double)? _labelStyle;
  List<_PrintedName> _names = const [];

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final style = (widget.languageCode, dark, scale);
    if (style != _labelStyle) {
      _disposeNames();
      _labelStyle = style;
      _names = [for (final name in _placeNames) _PrintedName(name, style)];
    }
    return IgnorePointer(
      child: MobileLayerTransformer(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _SheetPainter(MapCamera.of(context), dark, _names),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }

  void _disposeNames() {
    for (final label in _names) {
      label.text.dispose();
    }
  }

  @override
  void dispose() {
    _disposeNames();
    super.dispose();
  }
}

// Cache geography in zoom-5 world pixels. Panning just translates these paths.
const _referenceZoom = 5.0;
const _worldWidth = 8192.0;
const _projection = Epsg3857();
Offset _world(LatLng p) => _projection.latLngToOffset(p, _referenceZoom);

class _Shape {
  _Shape(List<List<double>> geometry, {bool line = false}) {
    for (final ring in geometry) {
      for (var n = 0; n < ring.length; n += 2) {
        final point = _world(LatLng(ring[n + 1], ring[n]));
        if (n == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      if (!line) path.close();
    }
    bounds = path.getBounds();
  }

  final path = Path()..fillType = PathFillType.evenOdd;
  late final Rect bounds;
}

enum _Landform { mountains, desert, plateau }

class _LandTexture {
  _LandTexture(this.kind, List<List<double>> rings)
    : footprint = _Shape(rings) {
    final box = footprint.bounds;
    final spacing = kind == _Landform.mountains ? 24.0 : 33.0;
    for (var y = box.top; y < box.bottom; y += spacing * .76) {
      for (var x = box.left; x < box.right; x += spacing) {
        // Offset the engraving rows so a mountain range reads as a silhouette.
        final seed = math.sin(x * .21 + y * .47);
        final point = Offset(x + seed * 8, y + math.cos(x + y) * 5);
        if (footprint.path.contains(point)) sites.add((point, seed));
      }
    }
  }

  final _Landform kind;
  final _Shape footprint;
  final sites = <(Offset, double)>[];
}

class _Cartography {
  static final ocean = atlasOcean.map(_Shape.new).toList();
  static final lakes = atlasLakes.map(_Shape.new).toList();
  static final rivers = [for (final g in atlasRivers) _Shape(g, line: true)];
  static final textures = [
    for (final g in atlasPlateaux) _LandTexture(_Landform.plateau, g),
    for (final g in atlasDeserts) _LandTexture(_Landform.desert, g),
    for (final g in atlasMountains) _LandTexture(_Landform.mountains, g),
  ];

  // The global ocean polygon contains continent-size holes. Skip it inland.
  // The Caspian Sea is an independent polygon in the source dataset.
  static final inland = Rect.fromPoints(
    _world(const LatLng(59, 45)),
    _world(const LatLng(36, 100)),
  );
}

class _SheetPainter extends CustomPainter {
  _SheetPainter(this.camera, this.dark, this.names);

  final MapCamera camera;
  final bool dark;
  final List<_PrintedName> names;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final extent = Offset.zero & size;
    final factor = camera.crs.scale(camera.zoom) / _worldWidth;
    final origin = camera.pixelOrigin / factor;
    final visible = origin & (size / factor);
    canvas.save();
    canvas.clipRect(extent);
    canvas.drawRect(
      extent,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xff2f4442), Color(0xff293e3c), Color(0xff263a3c)]
              : const [Color(0xffeae8d4), Color(0xffece6d2), Color(0xffe2e3ca)],
        ).createShader(extent),
    );

    // A user can pan across the date line without revealing the paper's edge.
    for (
      var copy = (visible.left / _worldWidth).floor();
      copy <= (visible.right / _worldWidth).floor();
      copy++
    ) {
      final shift = Offset(copy * _worldWidth, 0);
      final viewport = visible.shift(-shift);
      canvas.save();
      canvas.scale(factor);
      canvas.translate(shift.dx - origin.dx, -origin.dy);
      _waterAndRelief(canvas, viewport, factor);
      _graticule(canvas, viewport, factor);
      canvas.restore();
      _lettering(canvas, viewport, factor);
    }
    canvas.restore();
  }

  void _waterAndRelief(Canvas canvas, Rect viewport, double factor) {
    final water = Paint()
      ..color = dark ? const Color(0xff19353b) : const Color(0xffa5c7bf);
    final bank = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9 / factor
      ..color = dark ? const Color(0xff578080) : const Color(0xff74a39a);
    final river = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15 / factor
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = dark ? const Color(0xff71968f) : const Color(0xff87afa3);

    for (final relief in _Cartography.textures) {
      if (viewport.overlaps(relief.footprint.bounds)) {
        _engrave(canvas, relief, viewport, factor);
      }
    }
    for (final shape in _Cartography.rivers) {
      if (viewport.overlaps(shape.bounds)) canvas.drawPath(shape.path, river);
    }
    for (final shape in _Cartography.ocean) {
      final global = shape.bounds.width > _worldWidth * .9;
      if (global &&
          _Cartography.inland.contains(viewport.topLeft) &&
          _Cartography.inland.contains(viewport.bottomRight)) {
        continue;
      }
      if (!viewport.overlaps(shape.bounds)) continue;
      canvas.drawPath(shape.path, water);
      canvas.drawPath(shape.path, bank);
    }
    for (final lake in _Cartography.lakes) {
      if (!viewport.overlaps(lake.bounds)) continue;
      canvas.drawPath(lake.path, water);
      canvas.drawPath(lake.path, bank);
    }
  }

  void _engrave(
    Canvas canvas,
    _LandTexture area,
    Rect viewport,
    double factor,
  ) {
    final size = (12 * math.sqrt(factor)).clamp(6.5, 19.0) / factor;
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .85 / factor
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = dark ? const Color(0xff6c8272) : const Color(0xff9a9d80);
    final shade = Paint()
      ..color = dark ? const Color(0xff475c51) : const Color(0xffc7c9ad);
    final visible = viewport.inflate(size);
    final strokes = Path();
    final shaded = Path();
    for (final (point, variation) in area.sites) {
      if (!visible.contains(point)) continue;
      final x = point.dx, y = point.dy;
      final h = size * (.55 + variation * .15);
      switch (area.kind) {
        case _Landform.mountains:
          strokes.moveTo(x - size * .65, y + h * .25);
          strokes.lineTo(x, y - h);
          strokes.lineTo(x + size * .57, y + h * .2);
          strokes.moveTo(x + size * .20, y - h * .55);
          strokes.lineTo(x + size * .49, y - h * .85);
          strokes.lineTo(x + size * .95, y + h * .05);
          shaded.moveTo(x, y - h);
          shaded.lineTo(x + size * .56, y + h * .20);
          shaded.lineTo(x + size * .16, y - h * .13);
          shaded.close();
        case _Landform.desert:
          strokes.moveTo(x - size * .25, y);
          strokes.quadraticBezierTo(x, y - h * .31, x + size * .32, y);
          shaded.addOval(
            Rect.fromCircle(
              center: point + Offset(0, h * .40),
              radius: .9 / factor,
            ),
          );
        case _Landform.plateau:
          strokes.moveTo(x - size * .4, y);
          strokes.lineTo(x - size * .14, y - h * .36);
          strokes.lineTo(x + size * .25, y - h * .36);
      }
    }
    canvas.drawPath(shaded, shade);
    canvas.drawPath(strokes, ink);
  }

  void _graticule(Canvas canvas, Rect viewport, double factor) {
    final step = [
      0.01,
      .05,
      .1,
      .25,
      .5,
      1.0,
      2.0,
      5.0,
      10.0,
      20.0,
    ].firstWhere((d) => d * _worldWidth / 360 * factor >= 72, orElse: () => 30);
    final grid = Paint()
      ..color = dark ? const Color(0x276e9790) : const Color(0x23928b72)
      ..strokeWidth = .65 / factor;
    final northWest = _projection.offsetToLatLng(
      viewport.topLeft,
      _referenceZoom,
    );
    final southEast = _projection.offsetToLatLng(
      viewport.bottomRight,
      _referenceZoom,
    );
    for (
      var x = (northWest.longitude / step).ceil() * step;
      x <= southEast.longitude && x <= 180;
      x += step
    ) {
      final px = _world(LatLng(0, x)).dx;
      canvas.drawLine(
        Offset(px, viewport.top),
        Offset(px, viewport.bottom),
        grid,
      );
    }
    final south = math.max(-85.0, southEast.latitude);
    for (
      var y = (south / step).ceil() * step;
      y <= northWest.latitude && y <= 85;
      y += step
    ) {
      final py = _world(LatLng(y, 0)).dy;
      canvas.drawLine(
        Offset(viewport.left, py),
        Offset(viewport.right, py),
        grid,
      );
    }
  }

  void _lettering(Canvas canvas, Rect viewport, double factor) {
    final occupied = <Rect>[];
    for (final label in names) {
      final place = label.place;
      if (camera.zoom < place.minZoom || camera.zoom > place.maxZoom) continue;
      if (!viewport.contains(label.anchor)) continue;
      final point = (label.anchor - viewport.topLeft) * factor;
      final bounds = Rect.fromCenter(
        center: point,
        width: label.text.width,
        height: label.text.height,
      );
      if (occupied.any((r) => r.overlaps(bounds))) continue;
      occupied.add(bounds.inflate(5));
      label.text.paint(canvas, bounds.topLeft);
    }
  }

  @override
  bool shouldRepaint(_SheetPainter old) =>
      old.camera != camera || old.dark != dark || old.names != names;
}

enum _LabelKind { water, landscape }

class _Place {
  const _Place(
    this.point,
    this.ru,
    this.kk,
    this.en,
    this.kind, {
    this.minZoom = 3,
    this.maxZoom = 8,
  });
  final LatLng point;
  final String ru, kk, en;
  final _LabelKind kind;
  final double minZoom, maxZoom;
}

const _placeNames = [
  _Place(
    LatLng(48.75, 65.6),
    'Казахская степь',
    'Қазақ даласы',
    'Kazakh Steppe',
    _LabelKind.landscape,
    maxZoom: 5.6,
  ),
  _Place(
    LatLng(42.3, 50.8),
    'Каспийское море',
    'Каспий теңізі',
    'Caspian Sea',
    _LabelKind.water,
  ),
  _Place(
    LatLng(42.0, 78.3),
    'Тянь-Шань',
    'Тянь-Шань',
    'Tian Shan',
    _LabelKind.landscape,
  ),
  _Place(LatLng(49.85, 87.2), 'Алтай', 'Алтай', 'Altai', _LabelKind.landscape),
  _Place(
    LatLng(46.4, 74.7),
    'Балхаш',
    'Балқаш',
    'Balkhash',
    _LabelKind.water,
    minZoom: 4.3,
  ),
  _Place(
    LatLng(45.35, 59.45),
    'Аральское море',
    'Арал теңізі',
    'Aral Sea',
    _LabelKind.water,
    minZoom: 4.3,
  ),
  _Place(
    LatLng(48.0, 72.6),
    'Сарыарка',
    'Сарыарқа',
    'Saryarka',
    _LabelKind.landscape,
    minZoom: 5.2,
  ),
  _Place(
    LatLng(42.1, 63.7),
    'Кызылкум',
    'Қызылқұм',
    'Kyzylkum',
    _LabelKind.landscape,
    minZoom: 4.6,
  ),
  _Place(
    LatLng(46.35, 70.1),
    'Бетпак-Дала',
    'Бетпақдала',
    'Betpak-Dala',
    _LabelKind.landscape,
    minZoom: 5.4,
  ),
  _Place(
    LatLng(43.3, 55.3),
    'Устюрт',
    'Үстірт',
    'Ustyurt',
    _LabelKind.landscape,
    minZoom: 5.3,
  ),
  _Place(
    LatLng(42.45, 77.3),
    'Иссык-Куль',
    'Ыстықкөл',
    'Issyk-Kul',
    _LabelKind.water,
    minZoom: 6,
  ),
  _Place(
    LatLng(47.85, 83.8),
    'Зайсан',
    'Зайсан',
    'Zaysan',
    _LabelKind.water,
    minZoom: 5.8,
  ),
  _Place(
    LatLng(46.1, 81.75),
    'Алаколь',
    'Алакөл',
    'Alakol',
    _LabelKind.water,
    minZoom: 6,
  ),
];

class _PrintedName {
  _PrintedName(this.place, (String, bool, double) style)
    : anchor = _world(place.point) {
    final (language, dark, scale) = style;
    final water = place.kind == _LabelKind.water;
    final name = switch (language) {
      'kk' => place.kk,
      'en' => place.en,
      _ => place.ru,
    };
    text = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: water ? name : name.toUpperCase(),
        style: TextStyle(
          fontFamily: 'serif',
          fontSize: (water ? 12 : 11) * scale.clamp(1.0, 1.6),
          fontStyle: water ? FontStyle.italic : FontStyle.normal,
          letterSpacing: water ? .4 : 1.9,
          color: water
              ? (dark ? const Color(0xffb3d0cd) : const Color(0xff3b625d))
              : (dark ? const Color(0xffcad0bd) : const Color(0xff666a53)),
          shadows: [
            Shadow(
              color: dark ? const Color(0xff253c3e) : const Color(0xffece9da),
              blurRadius: 3,
            ),
          ],
        ),
      ),
    )..layout();
  }

  final _Place place;
  final Offset anchor;
  late final TextPainter text;
}
