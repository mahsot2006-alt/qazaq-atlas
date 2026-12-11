import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/chronology.dart';
import '../data/historical_event.dart';
import '../data/kazakhstan_boundary.dart';

class SourceStoryScene extends StatelessWidget {
  const SourceStoryScene({
    super.key,
    required this.eventId,
    required this.stage,
    required this.progress,
    required this.kazakh,
  });
  final String eventId;
  final int stage;
  final double progress;
  final bool kazakh;

  @override
  Widget build(BuildContext context) {
    final steps = eventChronologies[eventId]!;
    final step = steps[stage];
    final event = historicalEvents.singleWhere((e) => e.id == eventId);
    final phase = (progress * steps.length - stage).clamp(0.0, 1.0);
    final sources = step.sources.isEmpty ? event.sources : step.sources;
    String tr(String ru, String kk) => kazakh ? kk : ru;
    return Semantics(
      image: true,
      label:
          '${step.displayDate(kazakh)}. ${step.title(kazakh)}. ${step.area(kazakh)}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 1000,
            height: 562.5,
            child: ColoredBox(
              color: const Color(0xff10283b),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _StoryMap(
                        latitude: step.latitude,
                        longitude: step.longitude,
                        stage: stage,
                        count: steps.length,
                        phase: phase,
                        samarkand: eventId == 'orbulak',
                        kazakh: kazakh,
                        fontFamily: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.fontFamily,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 36,
                    top: 26,
                    child: SizedBox(
                      width: 225,
                      height: 60,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          step.displayDate(kazakh),
                          key: const Key('scene-date'),
                          style: const TextStyle(
                            color: Color(0xffefc47e),
                            fontSize: 42,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 285,
                    right: 36,
                    top: 28,
                    child: Text(
                      step.title(kazakh),
                      maxLines: 2,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 36,
                    top: 106,
                    child: Text(
                      tr('ОБЗОР РЕГИОНА', 'ӨҢІРГЕ ШОЛУ'),
                      style: const TextStyle(
                        color: Color(0xffa1b8ca),
                        fontSize: 13,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 685,
                    right: 32,
                    top: 145,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.area(kazakh),
                          key: const Key('scene-area'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          tr('Основание этапа', 'Кезеңнің дереккөзі'),
                          style: const TextStyle(
                            color: Color(0xffefc47e),
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          sources.first.title,
                          maxLines: 6,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xffc5d5e0),
                            fontSize: 16,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 36,
                    right: 36,
                    bottom: 108,
                    child: Text(
                      tr(
                        'Современный контур — ориентир. Подсветка показывает общий регион.',
                        'Қазіргі шекара — бағдар. Жарықпен жалпы өңір көрсетілген.',
                      ),
                      style: const TextStyle(
                        color: Color(0xff9fb6c9),
                        fontSize: 14,
                      ),
                    ),
                  ),
                  for (final item in steps.indexed)
                    Positioned(
                      left: 36 + item.$1 * 928 / steps.length,
                      bottom: 22,
                      width: 928 / steps.length,
                      child: Text(
                        eventId == 'orbulak'
                            ? '${item.$1 + 1}'
                            : item.$2.displayDate(kazakh),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: item.$1 == stage
                              ? const Color(0xffefc47e)
                              : const Color(0xff91aabe),
                          fontSize: 14,
                          fontWeight: item.$1 == stage
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StoryMap extends CustomPainter {
  const _StoryMap({
    required this.latitude,
    required this.longitude,
    required this.stage,
    required this.count,
    required this.phase,
    this.samarkand = false,
    this.kazakh = false,
    this.fontFamily,
  });
  final String? fontFamily;
  final bool samarkand, kazakh;
  final double latitude, longitude, phase;
  final int stage, count;
  Offset point(double lat, double lon) => Offset(
    36 + (lon - 46) / 42 * 600,
    155 + (56 - lat) / (samarkand ? 20 : 16) * 245,
  );
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = const Color(0xff254052)
      ..strokeWidth = .6;
    for (var lon = 48; lon <= 88; lon += 8) {
      canvas.drawLine(
        point(56, lon.toDouble()),
        point(40, lon.toDouble()),
        grid,
      );
    }
    for (var lat = 40; lat <= 56; lat += 4) {
      canvas.drawLine(
        point(lat.toDouble(), 46),
        point(lat.toDouble(), 88),
        grid,
      );
    }
    for (final ring in kazakhstanBoundary) {
      final path = Path();
      for (final item in ring.indexed) {
        final at = point(item.$2.latitude, item.$2.longitude);
        if (item.$1 == 0) {
          path.moveTo(at.dx, at.dy);
        } else {
          path.lineTo(at.dx, at.dy);
        }
      }
      path.close();
      canvas.drawPath(path, Paint()..color = const Color(0xff28485b));
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xff7fa7ba)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
    if (samarkand) {
      final city = point(39.65, 66.96), region = point(44.3, 79.9);
      canvas.drawCircle(city, 4, Paint()..color = const Color(0xffefc47e));
      final label = TextPainter(
        text: TextSpan(
          text: kazakh ? 'Самарқан · ≈' : 'Самарканд · ≈',
          style: TextStyle(
            color: const Color(0xffefc47e),
            fontSize: 13,
            fontFamily: fontFamily,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, city + const Offset(7, 5));
      if (stage >= 1) {
        final path = Path()
          ..moveTo(city.dx, city.dy)
          ..quadraticBezierTo(
            city.dx + 115,
            city.dy - 90,
            region.dx,
            region.dy,
          );
        final metric = path.computeMetrics().first;
        final length = metric.length * (stage == 1 ? .2 + .8 * phase : 1);
        final ink = Paint()
          ..color = const Color(0xffefc47e)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        for (double d = 0; d < length; d += 13) {
          canvas.drawPath(metric.extractPath(d, math.min(d + 7, length)), ink);
        }
        final current = metric.getTangentForOffset(length);
        if (current != null) {
          canvas.drawCircle(
            current.position,
            5,
            Paint()..color = const Color(0xffefc47e),
          );
        }
      }
    }
    if (latitude != 0 && longitude != 0) {
      final focus = point(latitude, longitude);
      canvas.drawCircle(focus, 45, Paint()..color = const Color(0x35efc47e));
      canvas.drawCircle(
        focus,
        32 + math.sin(phase * math.pi) * 9,
        Paint()
          ..color = const Color(0xffefc47e)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    final y = size.height - 68;
    double x(int i) => 36 + (i + .5) * 928 / count;
    canvas.drawLine(
      Offset(x(0), y),
      Offset(x(count - 1), y),
      Paint()
        ..color = const Color(0xff476277)
        ..strokeWidth = 3,
    );
    canvas.drawLine(
      Offset(x(0), y),
      Offset(
        x(math.min(stage + 1, count - 1)) * phase + x(stage) * (1 - phase),
        y,
      ),
      Paint()
        ..color = const Color(0xffefc47e)
        ..strokeWidth = 3,
    );
    for (var i = 0; i < count; i++) {
      canvas.drawCircle(
        Offset(x(i), y),
        i == stage ? 9 : 5,
        Paint()
          ..color = i <= stage
              ? const Color(0xffefc47e)
              : const Color(0xff476277),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StoryMap old) =>
      old.stage != stage ||
      old.phase != phase ||
      old.latitude != latitude ||
      old.longitude != longitude ||
      old.samarkand != samarkand ||
      old.kazakh != kazakh ||
      old.fontFamily != fontFamily;
}
