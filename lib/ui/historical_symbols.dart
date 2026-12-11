import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Drawn formation and narrative symbols; the number of figures is illustrative.
class HistoricalUnitPainter extends CustomPainter {
  const HistoricalUnitPainter(
    this.mode,
    this.color, {
    this.phase = 0,
    this.opposing = false,
  });
  final String mode;
  final Color color;
  final double phase;
  final bool opposing;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 80, size.height / 64);
    final ink = Color.lerp(color, const Color(0xff233c40), .23)!;
    switch (mode) {
      case 'scroll':
        _scroll(canvas);
        break;
      case 'felt':
        canvas.drawOval(
          const Rect.fromLTWH(12, 13, 56, 35),
          Paint()..color = const Color(0x50442e1c),
        );
        canvas.drawOval(
          const Rect.fromLTWH(9, 9, 56, 35),
          Paint()..color = const Color(0xfffff2d2),
        );
        _person(canvas, const Offset(37, 21), const Color(0xff334e5d), 8);
        _banner(canvas, const Offset(65, 12), ink);
        break;
      case 'letter':
        if (phase < .72) {
          _horse(canvas, const Offset(30, 35), ink);
          _banner(canvas, const Offset(48, 18), ink);
        } else {
          _scroll(canvas, small: true);
        }
        break;
      case 'caravan':
        for (var i = 0; i < 3; i++) {
          _camel(canvas, Offset(13 + i * 23, 34 + (i.isEven ? 4 : 0)), ink);
        }
        break;
      case 'delegate':
        _person(canvas, const Offset(40, 34), ink, 15);
        canvas.drawRect(
          const Rect.fromLTWH(47, 30, 12, 17),
          Paint()..color = const Color(0xffe1c78d),
        );
        break;
      case 'council':
        canvas.drawOval(
          const Rect.fromLTWH(19, 17, 41, 28),
          Paint()..color = const Color(0xffddbc7e),
        );
        for (var i = 0; i < 5; i++) {
          final a = i * math.pi * 2 / 5;
          _person(
            canvas,
            Offset(40 + 26 * math.cos(a), 31 + 18 * math.sin(a)),
            i == 0 ? const Color(0xff554536) : ink,
            5,
          );
        }
        break;
      case 'prisoner':
        _person(canvas, const Offset(35, 32), ink, 9);
        for (var i = 0; i < 5; i++) {
          canvas.drawLine(
            Offset(12 + i * 12, 10),
            Offset(12 + i * 12, 54),
            Paint()
              ..color = const Color(0xff6c583d)
              ..strokeWidth = 2,
          );
        }
        break;
      case 'memorial':
        // A folded standard denotes historical memory, not a located grave.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(12, 18, 58, 31),
            const Radius.circular(3),
          ),
          Paint()..color = const Color(0xffe8d7ad),
        );
        canvas.drawPath(
          Path()
            ..moveTo(17, 23)
            ..lineTo(60, 25)
            ..lineTo(53, 41)
            ..lineTo(18, 40)
            ..close(),
          Paint()..color = ink,
        );
        canvas.drawLine(
          const Offset(17, 23),
          const Offset(53, 41),
          Paint()
            ..color = Colors.white.withValues(alpha: .35)
            ..strokeWidth = 2,
        );
        canvas.drawLine(
          const Offset(58, 18),
          const Offset(70, 30),
          Paint()
            ..color = const Color(0xff4d4031)
            ..strokeWidth = 5,
        );
        break;
      case 'banner':
        _banner(canvas, const Offset(40, 8), ink);
        break;
      case 'cannon':
        for (var i = 0; i < 2; i++) {
          final p = Offset(23 + i * 31, 33);
          canvas.drawCircle(
            p + const Offset(0, 7),
            8,
            Paint()..color = const Color(0xff4e4230),
          );
          canvas.drawLine(
            p,
            p + const Offset(-19, -8),
            Paint()
              ..color = const Color(0xff495350)
              ..strokeWidth = 7,
          );
          canvas.drawCircle(
            p + const Offset(0, 7),
            4,
            Paint()..color = const Color(0xffbfa574),
          );
        }
        _banner(canvas, const Offset(64, 8), ink);
        break;
      default:
        for (var i = 0; i < 6; i++) {
          final p = Offset(14 + (i % 3) * 23, 24 + (i ~/ 3) * 24);
          if (opposing) {
            _person(canvas, p, ink, 5);
            canvas.drawLine(
              p + const Offset(6, 4),
              p + const Offset(8, -14),
              Paint()
                ..color = const Color(0xff554530)
                ..strokeWidth = 1.4,
            );
          } else {
            _horse(canvas, p, ink, scale: .63);
          }
        }
        _banner(canvas, const Offset(72, 7), ink);
    }
    canvas.restore();
  }

  void _scroll(Canvas c, {bool small = false}) {
    final rect = small
        ? const Rect.fromLTWH(17, 14, 46, 36)
        : const Rect.fromLTWH(11, 7, 58, 49);
    c.drawRRect(
      RRect.fromRectAndRadius(
        rect.shift(const Offset(3, 4)),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0x60453422),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xffecd6a0), Color(0xffffefbd), Color(0xffddbf7c)],
        ).createShader(rect),
    );
    final lines = (phase * 5).ceil().clamp(1, 5);
    for (var i = 0; i < lines; i++) {
      c.drawLine(
        Offset(rect.left + 8, rect.top + 8 + i * 6),
        Offset(rect.right - 8 - (i % 2) * 7, rect.top + 8 + i * 6),
        Paint()
          ..color = const Color(0xff745330)
          ..strokeWidth = 1.5,
      );
    }
    c.drawCircle(
      Offset(rect.right - 10, rect.bottom - 8),
      5,
      Paint()..color = const Color(0xff984735),
    );
  }

  void _banner(Canvas c, Offset p, Color ink) {
    c.drawOval(
      Rect.fromCenter(center: p + const Offset(5, 44), width: 20, height: 6),
      Paint()..color = const Color(0x503b3020),
    );
    c.drawLine(
      p,
      p + const Offset(0, 43),
      Paint()
        ..color = const Color(0xff54432d)
        ..strokeWidth = 2,
    );
    c.drawPath(
      Path()
        ..moveTo(p.dx, p.dy)
        ..lineTo(p.dx + 23, p.dy + 4)
        ..lineTo(p.dx + 18, p.dy + 11)
        ..lineTo(p.dx, p.dy + 9)
        ..close(),
      Paint()..color = ink,
    );
  }

  void _person(Canvas c, Offset p, Color ink, double r) {
    c.drawOval(
      Rect.fromCenter(center: p + Offset(3, r), width: r * 2.4, height: r),
      Paint()..color = const Color(0x50443826),
    );
    c.drawOval(
      Rect.fromCenter(
        center: p + Offset(0, r * .3),
        width: r * 1.8,
        height: r * 2,
      ),
      Paint()..color = ink,
    );
    c.drawCircle(
      p - Offset(0, r * .7),
      r * .6,
      Paint()..color = const Color(0xffd2ae7d),
    );
    c.drawArc(
      Rect.fromCircle(center: p - Offset(0, r * .9), radius: r * .6),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xff4d3d2e),
    );
  }

  void _horse(Canvas c, Offset p, Color ink, {double scale = 1}) {
    c.save();
    c.translate(p.dx, p.dy);
    c.scale(scale);
    c.drawOval(
      const Rect.fromLTWH(-11, -5, 25, 10),
      Paint()..color = const Color(0xff62482f),
    );
    c.drawLine(
      const Offset(8, -3),
      const Offset(14, -11),
      Paint()
        ..color = const Color(0xff62482f)
        ..strokeWidth = 5,
    );
    for (final x in [-6.0, 8.0]) {
      c.drawLine(
        Offset(x, 3),
        Offset(x - 3 + math.sin(phase * math.pi * 10 + x) * 4, 11),
        Paint()
          ..color = const Color(0xff453425)
          ..strokeWidth = 2,
      );
    }
    _person(c, const Offset(0, -9), ink, 5);
    c.drawLine(
      const Offset(4, -10),
      const Offset(8, -26),
      Paint()
        ..color = const Color(0xff534129)
        ..strokeWidth = 1.4,
    );
    c.restore();
  }

  void _camel(Canvas c, Offset p, Color ink) {
    c.drawOval(
      Rect.fromCenter(center: p, width: 18, height: 10),
      Paint()..color = const Color(0xff8f6a3f),
    );
    c.drawCircle(
      p + const Offset(-4, -5),
      5,
      Paint()..color = const Color(0xffa07b4c),
    );
    c.drawCircle(
      p + const Offset(3, -5),
      5,
      Paint()..color = const Color(0xffa07b4c),
    );
    c.drawLine(
      p + const Offset(7, 0),
      p + const Offset(11, -12),
      Paint()
        ..color = const Color(0xff8f6a3f)
        ..strokeWidth = 4,
    );
    for (final x in [-6.0, 5.0]) {
      c.drawLine(
        p + Offset(x, 2),
        p + Offset(x + math.sin(phase * math.pi * 8 + x) * 3, 12),
        Paint()
          ..color = const Color(0xff6a4d30)
          ..strokeWidth = 2,
      );
    }
    c.drawRect(
      Rect.fromCenter(center: p + const Offset(-1, -5), width: 10, height: 8),
      Paint()..color = ink,
    );
  }

  @override
  bool shouldRepaint(covariant HistoricalUnitPainter old) =>
      old.mode != mode ||
      old.color != color ||
      old.phase != phase ||
      old.opposing != opposing;
}
