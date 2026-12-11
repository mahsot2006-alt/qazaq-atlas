// Run explicitly with flutter test tool/render_story_previews_test.dart.
// Produces widget renders, not screenshots of an installed Android app.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/chronology.dart';
import 'package:khanate_atlas/data/historical_event.dart';
import 'package:khanate_atlas/ui/chronology_theater.dart';

void main() {
  testWidgets('Render major event scenes for visual review', (tester) async {
    await tester.runAsync(() async {
      await Directory('../outputs').create(recursive: true);
      final body = FontLoader('AtlasPreview')
        ..addFont(
          Future.value(
            ByteData.sublistView(
              await File('C:/Windows/Fonts/arial.ttf').readAsBytes(),
            ),
          ),
        );
      final icons = FontLoader('MaterialIcons')
        ..addFont(
          Future.value(
            ByteData.sublistView(
              await File(
                'build/unit_test_assets/fonts/MaterialIcons-Regular.otf',
              ).readAsBytes(),
            ),
          ),
        );
      await body.load();
      await icons.load();
    });
    tester.view.devicePixelRatio = 1;
    final boundaryKey = GlobalKey();
    final language = ValueNotifier(false);
    final playback = AnimationController(
      vsync: tester,
      duration: const Duration(seconds: 80),
    );
    for (final (id, stage) in [
      ('orbulak', 4),
      ('bulanty', 2),
      ('anyrakai', 2),
      ('foundation', 1),
      ('isatay-1836', 0),
      ('isatay-1836', 3),
      ('tauekel-1598', 2),
      ('zheti-zhargy', 1),
      ('abylai-1771', 1),
      ('envoy-1595', 1),
      ('tobolsk-1697', 1),
      ('akmola-1838', 1),
      ('akbulak-1838', 1),
      ('akbulak-1838', 2),
      ('tastobe-1837', 1),
      ('tastobe-1837', 2),
      ('kasym-law', 1),
      ('esim-law', 1),
      ('kenesary-1837', 4),
      ('kenesary-1837', 5),
    ]) {
      final event = historicalEvents.singleWhere((e) => e.id == id);
      tester.view.physicalSize = const Size(900, 500);
      playback.value = (stage + .8) / eventChronologies[id]!.length;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: 'AtlasPreview'),
          home: RepaintBoundary(
            key: boundaryKey,
            child: ChronologyTheater(
              event: event,
              kazakh: language,
              playback: playback,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: id);
      final boundary =
          boundaryKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1.25);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('../outputs/1.5-$id-$stage.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }
    await tester.pumpWidget(const SizedBox());
    playback.dispose();
    language.dispose();
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
