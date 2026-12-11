import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'story_direction.dart';

/// Original pictorial relief, not satellite imagery or measured historic DEM.
class HistoricalTerrain extends CustomPainter {
  const HistoricalTerrain(
    this.keyName, {
    this.kazakh = false,
    this.fontFamily,
    this.light = 1,
  });
  final String keyName;
  final bool kazakh;
  final String? fontFamily;
  final double light;
  static final _pictures = <String, ui.Picture>{};
  static const _size = Size(1200, 640);
  @override
  void paint(Canvas canvas, Size size) {
    final spec = storyTerrains[keyName]!;
    final picture = _pictures.putIfAbsent(keyName, () => _record(spec));
    canvas.save();
    canvas.scale(size.width / _size.width, size.height / _size.height);
    canvas.drawPicture(picture);
    canvas.restore();
    if (light < 1) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = const Color(0xff0c1634).withValues(alpha: 1 - light),
      );
    }
    for (final site in spec.sites) {
      final name = kazakh ? site.kk : site.ru;
      final label = TextPainter(
        text: TextSpan(
          text: name,
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: 10,
            color: const Color(0xfff7edda),
            shadows: const [
              Shadow(
                color: Color(0xff3e3527),
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 2,
        ellipsis: '…',
      )..layout(maxWidth: math.min(210, size.width * .46));
      final x = (site.x * size.width - label.width / 2).clamp(
        5.0,
        math.max(5, size.width - label.width - 5),
      );
      final extra =
          [
            'town',
            'mausoleum',
            'woodfort',
            'stonefort',
            'house',
            'camp',
            'felt',
          ].contains(site.kind)
          ? -size.height * .18
          : 0.0;
      final y = (site.y * size.height + extra).clamp(
        4.0,
        math.max(4, size.height - label.height - 4),
      );
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 4, y - 2, label.width + 8, label.height + 4),
        const Radius.circular(3),
      );
      canvas.drawRRect(
        r,
        Paint()..color = const Color(0xff3c352b).withValues(alpha: .68),
      );
      label.paint(canvas, Offset(x.toDouble(), y.toDouble()));
    }
  }

  static ui.Picture _record(TerrainSpec spec) {
    final recorder = ui.PictureRecorder();
    // Keep every static landscape in its own display list, outside frame work.
    final canvas = Canvas(recorder);
    if (spec.form == Landform.interior) {
      _interior(canvas, spec);
      return recorder.endRecording();
    }
    _relief(canvas, spec);
    final random = math.Random(spec.seed);
    for (var i = 0; i < 1100; i++) {
      final p = Offset(random.nextDouble() * 1200, random.nextDouble() * 640);
      canvas.drawLine(
        p,
        p + Offset(2 + random.nextDouble() * 5, random.nextDouble() * 2 - 1),
        Paint()
          ..color =
              (i.isEven ? const Color(0xff4c482b) : const Color(0xffffedbf))
                  .withValues(alpha: .06 + random.nextDouble() * .1)
          ..strokeWidth = .7,
      );
    }
    for (final river in spec.rivers) {
      final path = _riverPath(river);
      final winter = spec.seed == 109;
      for (final (width, color) in [
        (35.0, const Color(0xff647c46).withValues(alpha: .34)),
        (22.0, const Color(0xffd0bb83)),
        (15.0, winter ? const Color(0xffd8e5de) : const Color(0xff679f9d)),
        (7.0, winter ? const Color(0xffc2d6d8) : const Color(0xff91c3bd)),
      ]) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..color = color
            ..strokeWidth = width,
        );
      }
    }
    if ([
      Landform.oasis,
      Landform.town,
      Landform.memorial,
    ].contains(spec.form)) {
      for (var i = 0; i < 28; i++) {
        final x = 80 + random.nextDouble() * 1020,
            y = 80 + random.nextDouble() * 480;
        final rect = Rect.fromLTWH(
          x,
          y,
          28 + random.nextDouble() * 55,
          14 + random.nextDouble() * 28,
        );
        canvas.drawRect(
          rect,
          Paint()
            ..color =
                (i.isEven ? const Color(0xff7e8a4d) : const Color(0xffa4a267))
                    .withValues(alpha: .65),
        );
        canvas.drawRect(
          rect,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = const Color(0xff4e643d).withValues(alpha: .35)
            ..strokeWidth = 1,
        );
      }
    }
    if (spec.form == Landform.forest || spec.seed == 163) {
      for (var i = 0; i < 220; i++) {
        final x = random.nextDouble() * 1200, y = random.nextDouble() * 640;
        if (math.sin(x * .006 + spec.seed) * math.cos(y * .009) < .14) continue;
        final p = Offset(x, y), r = 4 + random.nextDouble() * 6;
        canvas.drawOval(
          Rect.fromCenter(
            center: p + const Offset(4, 4),
            width: r * 2,
            height: r,
          ),
          Paint()..color = Colors.black.withValues(alpha: .13),
        );
        canvas.drawCircle(
          p,
          r,
          Paint()
            ..color = spec.seed == 109
                ? const Color(0xff6c7b60)
                : Color.lerp(
                    const Color(0xff36503b),
                    const Color(0xff758051),
                    random.nextDouble(),
                  )!,
        );
        canvas.drawCircle(
          p - Offset(r * .25, r * .25),
          r * .6,
          Paint()..color = const Color(0xffa6b078).withValues(alpha: .18),
        );
      }
    }
    for (final s in spec.sites) {
      final at = Offset(s.x * 1200, s.y * 640);
      switch (s.kind) {
        case 'town':
          _town(canvas, at, spec.seed, wood: false);
          break;
        case 'woodfort':
          _town(canvas, at, spec.seed, wood: true);
          break;
        case 'stonefort':
          _town(canvas, at, spec.seed, wood: false, red: true);
          break;
        case 'mausoleum':
          _mausoleum(canvas, at);
          break;
        case 'camp':
          _camp(canvas, at, spec.seed);
          break;
        case 'felt':
          _camp(canvas, at, spec.seed, felt: true);
          break;
        case 'enclosure':
          _enclosure(canvas, at);
          break;
        case 'house':
          _town(canvas, at, spec.seed, wood: true, small: true);
          break;
        case 'abandoned':
          _camp(canvas, at, spec.seed, abandoned: true);
          break;
      }
    }
    // Pictorial vignette supports relief without a modern map tile layer.
    canvas.drawRect(
      Offset.zero & _size,
      Paint()
        ..shader = const RadialGradient(
          colors: [Colors.transparent, Color(0x303f2b19)],
          radius: .85,
        ).createShader(Offset.zero & _size),
    );
    return recorder.endRecording();
  }

  static double _height(TerrainSpec s, double x, double y) {
    double hill(double a, double b, double sx, double sy) =>
        math.exp(-((x - a) * (x - a) / sx + (y - b) * (y - b) / sy));
    double noise(double u, double v) {
      final ix = u.floor(), iy = v.floor();
      double sample(int a, int b) {
        final n = math.sin(a * 127.1 + b * 311.7 + s.seed * 17.3) * 43758.5453;
        return n - n.floor();
      }

      final fx = u - ix,
          fy = v - iy,
          tx = fx * fx * (3 - 2 * fx),
          ty = fy * fy * (3 - 2 * fy);
      final a = sample(ix, iy) * (1 - tx) + sample(ix + 1, iy) * tx,
          b = sample(ix, iy + 1) * (1 - tx) + sample(ix + 1, iy + 1) * tx;
      return a * (1 - ty) + b * ty;
    }

    final rough =
        .026 * (noise(x * 12, y * 12) - .5) +
        .011 * (noise(x * 29, y * 29) - .5);
    final h = switch (s.form) {
      Landform.gorge =>
        math
                    .pow((y - (.5 + .035 * math.sin(x * 8))).abs() * 2, 1.5)
                    .toDouble() *
                .96 +
            .09 * (noise(x * 13, y * 8) - .5) +
            rough,
      Landform.mountains =>
        .48 * noise(x * 5, y * 5) +
            .24 * noise(x * 11, y * 9) +
            .24 * hill(.8, .2, .04, .08) +
            rough,
      Landform.foothills =>
        .82 * hill(.75, .13, .12, .045) + .24 * hill(.94, .4, .03, .07) + rough,
      Landform.valley =>
        .68 * hill(.85, .1, .065, .065) +
            .48 * hill(.97, .78, .025, .08) +
            rough,
      Landform.dunes =>
        .08 +
            .1 *
                (math.sin(x * 31 + y * 13 + 1.6 * math.sin(y * 7) + s.seed) +
                    1) +
            rough * .2,
      Landform.interfluve =>
        .09 +
            .16 * hill(.74, .35, .018, .025) +
            .1 * hill(.33, .57, .02, .03) +
            rough * .4,
      _ => .08 + .02 * noise(x * 4, y * 4) + rough * .2,
    };
    return h.clamp(0.0, 1.0);
  }

  static void _relief(Canvas canvas, TerrainSpec s) {
    const cols = 96, rows = 52;
    final positions = <Offset>[], colors = <Color>[], indices = <int>[];
    final base = s.seed == 109
        ? const Color(0xffcad0c0)
        : switch (s.form) {
            Landform.gorge => const Color(0xffb3a179),
            Landform.mountains => const Color(0xff98a17e),
            Landform.dunes => const Color(0xffd9bd79),
            Landform.forest => const Color(0xffa2ac81),
            Landform.valley => const Color(0xffb9b47f),
            Landform.foothills => const Color(0xffc9b37e),
            Landform.interfluve => const Color(0xffc7ba85),
            Landform.memorial => const Color(0xffd4bf98),
            _ => const Color(0xffc8b78a),
          };
    for (var y = 0; y <= rows; y++) {
      for (var x = 0; x <= cols; x++) {
        final u = x / cols, v = y / rows, h = _height(s, u, v);
        final dx = (_height(s, u + .004, v) - _height(s, u - .004, v)) / .008,
            dy = (_height(s, u, v + .004) - _height(s, u, v - .004)) / .008;
        final shade =
            (.91 -
                    (dx * .32 + dy * .4) /
                        math.sqrt(dx * dx + dy * dy + 4) *
                        .48)
                .clamp(.48, 1.23);
        final rock = Color.lerp(base, const Color(0xff786e58), h * .65)!;
        Color channel(Color c) => Color.fromARGB(
          255,
          (c.r * 255 * shade).round().clamp(0, 255),
          (c.g * 255 * shade).round().clamp(0, 255),
          (c.b * 255 * shade).round().clamp(0, 255),
        );
        positions.add(Offset(u * 1200, v * 640));
        colors.add(channel(rock));
        if (x < cols && y < rows) {
          final a = y * (cols + 1) + x;
          indices.addAll([
            a,
            a + 1,
            a + cols + 1,
            a + 1,
            a + cols + 2,
            a + cols + 1,
          ]);
        }
      }
    }
    canvas.drawVertices(
      ui.Vertices(
        ui.VertexMode.triangles,
        positions,
        colors: colors,
        indices: indices,
      ),
      BlendMode.srcOver,
      Paint(),
    );
  }

  static Path _riverPath(List<(double, double)> points) {
    Offset p(int i) => Offset(
      points[i.clamp(0, points.length - 1)].$1 * 1200,
      points[i.clamp(0, points.length - 1)].$2 * 640,
    );
    final path = Path()..moveTo(p(0).dx, p(0).dy);
    for (var i = 0; i < points.length - 1; i++) {
      final a = p(i),
          b = p(i + 1),
          c1 = a + (b - p(i - 1)) / 6,
          c2 = b - (p(i + 2) - a) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, b.dx, b.dy);
    }
    return path;
  }

  static void _town(
    Canvas c,
    Offset at,
    int seed, {
    required bool wood,
    bool red = false,
    bool small = false,
  }) {
    final r = small
        ? const Size(105, 70)
        : seed == 43
        ? const Size(235, 170)
        : seed == 19
        ? const Size(180, 142)
        : seed == 41
        ? const Size(245, 146)
        : const Size(190, 130);
    final rect = Rect.fromCenter(center: at, width: r.width, height: r.height);
    final wall = Path();
    if (seed == 43 && !wood) {
      wall.addOval(rect);
    } else if (!wood && (seed == 19 || seed == 157)) {
      wall.moveTo(rect.left, rect.top + 25);
      wall.lineTo(rect.left + 35, rect.top);
      wall.lineTo(rect.right - 16, rect.top + 8);
      wall.lineTo(rect.right, rect.bottom - 24);
      wall.lineTo(rect.right - 30, rect.bottom);
      wall.lineTo(rect.left + 14, rect.bottom - 8);
      wall.close();
    } else {
      wall.addRect(rect);
    }
    c.drawPath(
      wall.shift(const Offset(9, 12)),
      Paint()..color = const Color(0x503d3222),
    );
    c.drawPath(wall, Paint()..color = const Color(0xffb49c72));
    c.drawPath(
      wall,
      Paint()
        ..color = wood
            ? const Color(0xff65523a)
            : red
            ? const Color(0xff994e36)
            : const Color(0xffae8a53)
        ..strokeWidth = wood ? 9 : 12
        ..style = PaintingStyle.stroke,
    );
    final random = math.Random(seed);
    for (var i = 0; i < (small ? 5 : 36); i++) {
      final x = rect.left + 15 + random.nextDouble() * (r.width - 35),
          y = rect.top + 15 + random.nextDouble() * (r.height - 35);
      final roof = Rect.fromLTWH(
        x,
        y,
        14 + random.nextDouble() * 12,
        12 + random.nextDouble() * 9,
      );
      if (!wall.contains(roof.bottomRight)) continue;
      c.drawRect(
        roof.shift(const Offset(4, 4)),
        Paint()..color = const Color(0x503f3020),
      );
      c.drawRect(
        roof,
        Paint()
          ..color = i.isEven
              ? const Color(0xffc6b28e)
              : const Color(0xff9c7c50),
      );
      c.drawLine(
        roof.centerLeft,
        roof.centerRight,
        Paint()..color = const Color(0xff79633f),
      );
    }
    if (seed == 43 || seed == 41) {
      for (var i = 0; i < 2; i++) {
        final p = at + Offset(-30 + i * 65, -18 + i * 27);
        c.drawRect(
          Rect.fromCenter(center: p, width: 35, height: 28),
          Paint()..color = const Color(0xffc6aa75),
        );
        c.drawCircle(
          p,
          12,
          Paint()
            ..shader = const RadialGradient(
              colors: [Color(0xff8ab5a3), Color(0xff3d7b79)],
              center: Alignment(-.3, -.4),
            ).createShader(Rect.fromCircle(center: p, radius: 12)),
        );
      }
    }
    final gate = seed == 43
        ? rect.centerLeft
        : seed == 19
        ? Offset(rect.left + 29, rect.bottom - 8)
        : rect.bottomCenter;
    c.drawRect(
      Rect.fromCenter(center: gate, width: 24, height: 17),
      Paint()..color = const Color(0xff58452c),
    );
    c.drawLine(
      gate,
      gate + (seed == 43 ? const Offset(-150, 0) : const Offset(-110, 100)),
      Paint()
        ..color = const Color(0xffe1cba1).withValues(alpha: .7)
        ..strokeWidth = 13,
    );
    if (wood) {
      for (var x = rect.left; x < rect.right; x += 7) {
        c.drawLine(
          Offset(x, rect.top - 4),
          Offset(x, rect.top + 4),
          Paint()
            ..color = const Color(0xffbaa172)
            ..strokeWidth = 2,
        );
      }
      for (final p in [
        rect.topLeft,
        rect.topRight,
        rect.bottomLeft,
        rect.bottomRight,
      ]) {
        c.drawRect(
          Rect.fromCenter(center: p, width: 22, height: 22),
          Paint()..color = const Color(0xff7f6745),
        );
      }
    }
  }

  static void _mausoleum(Canvas c, Offset at) {
    c.drawRect(
      Rect.fromCenter(
        center: at + const Offset(10, 15),
        width: 146,
        height: 102,
      ),
      Paint()..color = const Color(0x60403323),
    );
    c.drawRect(
      Rect.fromCenter(center: at, width: 140, height: 96),
      Paint()..color = const Color(0xffbb9a6d),
    );
    c.drawOval(
      Rect.fromCenter(center: at - const Offset(0, 8), width: 85, height: 72),
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xff88b5a4), Color(0xff327875)],
          center: Alignment(-.4, -.5),
        ).createShader(Rect.fromCenter(center: at, width: 85, height: 72)),
    );
    c.drawRect(
      Rect.fromCenter(center: at + const Offset(0, 42), width: 88, height: 38),
      Paint()..color = const Color(0xffc6a476),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: at + const Offset(0, 44),
          width: 31,
          height: 30,
        ),
        const Radius.circular(14),
      ),
      Paint()..color = const Color(0xff4d6b61),
    );
    for (var i = 0; i < 7; i++) {
      c.drawLine(
        at + Offset(-40 + i * 13, 25),
        at + Offset(-40 + i * 13, 59),
        Paint()..color = const Color(0xff735f45).withValues(alpha: .4),
      );
    }
  }

  static void _camp(
    Canvas c,
    Offset at,
    int seed, {
    bool felt = false,
    bool abandoned = false,
  }) {
    for (var i = 0; i < 9; i++) {
      final angle = i * math.pi * 2 / 9,
          p = at + Offset(math.cos(angle) * 125, math.sin(angle) * 69);
      _yurt(c, p, 21, abandoned: abandoned);
    }
    if (felt) {
      c.drawOval(
        Rect.fromCenter(center: at, width: 80, height: 55),
        Paint()..color = const Color(0xfff4ecd7),
      );
    } else {
      _yurt(c, at, 37, abandoned: abandoned);
    }
    for (var i = 0; i < 3; i++) {
      final p = at + Offset(55 + i * 14, -35);
      c.drawLine(
        p,
        p + const Offset(0, -25),
        Paint()
          ..color = const Color(0xff6c4a2c)
          ..strokeWidth = 2,
      );
      c.drawPath(
        Path()
          ..moveTo(p.dx, p.dy - 25)
          ..lineTo(p.dx + 12, p.dy - 20)
          ..lineTo(p.dx, p.dy - 15),
        Paint()..color = Color(seed.isEven ? 0xff556e68 : 0xff8f5941),
      );
    }
  }

  static void _yurt(Canvas c, Offset p, double r, {bool abandoned = false}) {
    c.drawOval(
      Rect.fromCenter(
        center: p + const Offset(7, 8),
        width: r * 2,
        height: r * 1.2,
      ),
      Paint()..color = const Color(0x403a3022),
    );
    c.drawOval(
      Rect.fromCenter(center: p, width: r * 2, height: r * 1.2),
      Paint()
        ..shader = LinearGradient(
          colors: abandoned
              ? [const Color(0xff998367), const Color(0xff655d4b)]
              : [const Color(0xfff1e7ca), const Color(0xffac9a76)],
        ).createShader(Rect.fromCircle(center: p, radius: r)),
    );
    c.drawOval(
      Rect.fromCenter(
        center: p - Offset(0, r * .15),
        width: r * .5,
        height: r * .25,
      ),
      Paint()..color = const Color(0xff74694d),
    );
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      c.drawLine(
        p,
        p + Offset(math.cos(a) * r, math.sin(a) * r * .55),
        Paint()
          ..color = const Color(0xff9c8c66).withValues(alpha: .45)
          ..strokeWidth = 1,
      );
    }
    c.drawRect(
      Rect.fromCenter(
        center: p + Offset(0, r * .5),
        width: r * .4,
        height: r * .25,
      ),
      Paint()..color = const Color(0xff65533b),
    );
  }

  static void _enclosure(Canvas c, Offset at) {
    final rect = Rect.fromCenter(center: at, width: 190, height: 135);
    c.drawRect(
      rect,
      Paint()..color = const Color(0xff736d50).withValues(alpha: .25),
    );
    c.drawRect(
      rect,
      Paint()
        ..color = const Color(0xff5e4c34)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    for (var x = rect.left; x <= rect.right; x += 9) {
      c.drawLine(
        Offset(x, rect.top - 6),
        Offset(x, rect.top + 6),
        Paint()
          ..color = const Color(0xffbe9a64)
          ..strokeWidth = 3,
      );
    }
    _yurt(c, at + const Offset(0, -30), 27);
  }

  static void _interior(Canvas c, TerrainSpec spec) {
    final palettes = spec.seed == 57
        ? [const Color(0xffb28a57), const Color(0xff784537)]
        : spec.seed == 61
        ? [const Color(0xffa89a77), const Color(0xff4f6a67)]
        : [const Color(0xffc9ba8c), const Color(0xff355e54)];
    c.drawRect(Offset.zero & _size, Paint()..color = const Color(0xff4c392a));
    c.drawOval(
      Rect.fromCenter(center: const Offset(600, 320), width: 1160, height: 810),
      Paint()..color = palettes[0],
    );
    for (var i = 0; i < 20; i++) {
      final a = i * math.pi / 10;
      c.drawLine(
        const Offset(600, 320),
        Offset(600 + 580 * math.cos(a), 320 + 405 * math.sin(a)),
        Paint()
          ..color = const Color(0xff614c36).withValues(alpha: .3)
          ..strokeWidth = 4,
      );
    }
    if (spec.seed == 61) {
      const centre = Offset(600, 320);
      c.drawOval(
        Rect.fromCenter(
          center: centre + const Offset(8, 10),
          width: 800,
          height: 455,
        ),
        Paint()..color = Colors.black.withValues(alpha: .2),
      );
      c.drawOval(
        Rect.fromCenter(center: centre, width: 800, height: 455),
        Paint()..color = palettes[1],
      );
      c.drawOval(
        Rect.fromCenter(center: centre, width: 750, height: 410),
        Paint()
          ..color = palettes[0]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5,
      );
      for (var i = 0; i < 18; i++) {
        final a = i * math.pi * 2 / 18,
            p = centre + Offset(math.cos(a) * 360, math.sin(a) * 188);
        c.drawPath(
          Path()
            ..moveTo(p.dx, p.dy - 8)
            ..lineTo(p.dx + 10, p.dy)
            ..lineTo(p.dx, p.dy + 8)
            ..lineTo(p.dx - 10, p.dy)
            ..close(),
          Paint()..color = palettes[0],
        );
      }
      c.drawOval(
        Rect.fromCenter(center: centre, width: 220, height: 140),
        Paint()..color = const Color(0xfff1e1b8),
      );
      for (final x in [330.0, 870.0]) {
        for (var y = 235.0; y <= 405; y += 85) {
          c.drawOval(
            Rect.fromCenter(center: Offset(x, y), width: 50, height: 31),
            Paint()..color = const Color(0xffcfb889),
          );
        }
      }
      return;
    }
    final rug = Rect.fromLTWH(230, 95, 740, 450);
    c.drawRect(
      rug.shift(const Offset(9, 12)),
      Paint()..color = Colors.black.withValues(alpha: .22),
    );
    c.drawRect(rug, Paint()..color = palettes[1]);
    c.drawRect(
      rug.deflate(16),
      Paint()
        ..color = palettes[0]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    for (var x = 260.0; x < 950; x += 42) {
      for (final y in [125.0, 513.0]) {
        c.drawPath(
          Path()
            ..moveTo(x, y - 9)
            ..lineTo(x + 14, y)
            ..lineTo(x, y + 9)
            ..lineTo(x - 14, y)
            ..close(),
          Paint()..color = palettes[0].withValues(alpha: .75),
        );
      }
    }
    for (var i = 0; i < 7; i++) {
      final a = i * math.pi * 2 / 7,
          p = Offset(600 + 275 * math.cos(a), 320 + 140 * math.sin(a));
      c.drawOval(
        Rect.fromCenter(center: p, width: 61, height: 34),
        Paint()..color = const Color(0xffd8c59a).withValues(alpha: .7),
      );
    }
    c.drawOval(
      Rect.fromCenter(center: const Offset(600, 320), width: 220, height: 135),
      Paint()..color = const Color(0xffb3935f),
    );
  }

  @override
  bool shouldRepaint(covariant HistoricalTerrain old) =>
      old.keyName != keyName ||
      old.kazakh != kazakh ||
      old.fontFamily != fontFamily ||
      old.light != light;
}
