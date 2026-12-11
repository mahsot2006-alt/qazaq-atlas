import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Printed contour lines for the atlas section mastheads.
class AtlasContours extends StatelessWidget {
  const AtlasContours({super.key});

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [Color(0xff10263a), Color(0xff17434a)]),
    ),
    child: CustomPaint(painter: _ContourLines()),
  );
}

class _ContourLines extends CustomPainter {
  const _ContourLines();
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .85;
    canvas.clipRect(Offset.zero & size);
    for (int ring = 0; ring < 15; ring++) {
      pen.color = ring % 4 == 0
          ? const Color(0x628fc1af)
          : const Color(0x388fc1af);
      final path = Path();
      for (int i = 0; i <= 96; i++) {
        final angle = i * math.pi / 48;
        final radius =
            (12 + ring * 8) *
            (1 + .18 * math.sin(angle * 3) + .07 * math.cos(angle * 5));
        final x = size.width * .79 + radius * 1.55 * math.cos(angle);
        final y = size.height * .2 + radius * math.sin(angle);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path..close(), pen);
    }
  }

  @override
  bool shouldRepaint(_ContourLines oldDelegate) => false;
}
