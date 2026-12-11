import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/chronology.dart';
import 'source_story_scene.dart';
import 'battle_sketch.dart';
import 'major_story_scene.dart';

class ChronologyScene extends StatelessWidget {
  const ChronologyScene({
    super.key,
    required this.eventId,
    required this.stage,
    required this.progress,
    required this.kazakh,
    required this.title,
  });

  final String eventId, title;
  final int stage;
  final double progress;
  final bool kazakh;

  @override
  Widget build(BuildContext context) {
    if (battleSketchFor(eventId, stage) != null) {
      return BattleSketch(
        eventId: eventId,
        stage: stage,
        progress: progress,
        kazakh: kazakh,
      );
    }
    if (majorStoryActions.containsKey(eventId)) {
      return MajorStoryScene(
        eventId: eventId,
        stage: stage,
        progress: progress,
        kazakh: kazakh,
      );
    }
    if (eventId == 'orbulak' || uprisingChronologies.containsKey(eventId)) {
      return SourceStoryScene(
        eventId: eventId,
        stage: stage,
        progress: progress,
        kazakh: kazakh,
      );
    }
    final embassy =
        eventId == 'embassy-1594' ||
        eventId == 'envoy-1595' ||
        eventId == 'abulkhair-oath-1731';
    final icons = embassy
        ? [
            Icons.mail_outline,
            Icons.handshake_outlined,
            Icons.mark_email_read_outlined,
          ]
        : [Icons.groups_outlined, Icons.route_outlined, Icons.flag_outlined];
    final color = embassy ? const Color(0xff356db2) : const Color(0xff173f38);
    final phase = (progress * 3 - stage).clamp(0.0, 1.0);
    return Semantics(
      label: '${stage + 1}/3. $title',
      image: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: ColoredBox(
          color: const Color(0xffe9eee9),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _LandscapePainter(
                    embassy: embassy,
                    stage: stage,
                    phase: phase,
                    color: color,
                  ),
                ),
              ),
              Positioned(
                top: 14,
                left: 16,
                right: 16,
                child: Text(
                  kazakh
                      ? 'ОҚИҒА КЕЗЕҢДЕРІ · ${stage + 1}/3'
                      : 'ЭТАПЫ СОБЫТИЯ · ${stage + 1}/3',
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ),
              Align(
                alignment: const Alignment(0, -.1),
                child: Transform.translate(
                  offset: Offset(0, -math.sin(phase * math.pi) * 8),
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .95),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: color.withValues(alpha: .2),
                        width: 6,
                      ),
                    ),
                    child: Icon(icons[stage], color: color, size: 36),
                  ),
                ),
              ),
              Positioned(
                bottom: 18,
                left: 20,
                right: 20,
                child: Row(
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0)
                        Expanded(
                          child: Container(
                            height: 2,
                            color: i <= stage
                                ? color
                                : color.withValues(alpha: .2),
                          ),
                        ),
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i <= stage ? color : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: color.withValues(alpha: .3),
                          ),
                        ),
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            color: i <= stage ? Colors.white : color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LandscapePainter extends CustomPainter {
  const _LandscapePainter({
    required this.embassy,
    required this.stage,
    required this.phase,
    required this.color,
  });
  final bool embassy;
  final int stage;
  final double phase;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final rect = Offset.zero & size;
    paint.shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xffe6f0ef), Color(0xfff8f2df)],
    ).createShader(rect);
    canvas.drawRect(rect, paint);
    paint.shader = null;
    paint.color = const Color(0xffe0be72).withValues(alpha: .5);
    canvas.drawCircle(Offset(size.width * .82, size.height * .26), 24, paint);

    // Decorative scenery conveys the topic; it has no geographic coordinates.
    for (var layer = 0; layer < 2; layer++) {
      final path = Path()..moveTo(0, size.height);
      path.lineTo(0, size.height * (.6 + layer * .15));
      path.quadraticBezierTo(
        size.width * .4,
        size.height * (.3 + layer * .2),
        size.width,
        size.height * (.65 + layer * .1),
      );
      path.lineTo(size.width, size.height);
      path.close();
      paint.color = layer == 0
          ? const Color(0xffb9ccbd)
          : const Color(0xffd1d5b6);
      canvas.drawPath(path, paint);
    }
    if (embassy) {
      paint.color = const Color(0xffa6b8bd);
      for (var i = 0; i < 4; i++) {
        final x = size.width * (.08 + .06 * i);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              x,
              size.height * .4 - (i % 2) * 12,
              14,
              size.height * .25,
            ),
            const Radius.circular(3),
          ),
          paint,
        );
      }
    }
    final route = Path()
      ..moveTo(size.width * .15, size.height * .75)
      ..quadraticBezierTo(
        size.width * .45,
        size.height * .4,
        size.width * .85,
        size.height * .7,
      );
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: .18);
    canvas.drawPath(route, paint);
    final metric = route.computeMetrics().first;
    final amount = (stage + phase) / 3;
    paint.color = color.withValues(alpha: .65);
    canvas.drawPath(metric.extractPath(0, metric.length * amount), paint);
    final position = metric
        .getTangentForOffset(metric.length * amount)
        ?.position;
    if (position != null) {
      paint
        ..style = PaintingStyle.fill
        ..color = Colors.white;
      canvas.drawCircle(position, 7, paint);
      paint.color = color;
      canvas.drawCircle(position, 4, paint);
    }
  }

  @override
  bool shouldRepaint(_LandscapePainter oldDelegate) =>
      oldDelegate.stage != stage ||
      oldDelegate.phase != phase ||
      oldDelegate.embassy != embassy ||
      oldDelegate.color != color;
}
