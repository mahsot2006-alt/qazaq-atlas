// Explicit visual review: widget renders, not installed Android screenshots.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/main.dart';

void main() {
  testWidgets('Render light and dark year maps', (tester) async {
    await tester.runAsync(() async {
      for (final (name, path) in [
        ('Roboto', 'C:/Windows/Fonts/arial.ttf'),
        (
          'MaterialIcons',
          'build/unit_test_assets/fonts/MaterialIcons-Regular.otf',
        ),
      ]) {
        await (FontLoader(name)..addFont(
              Future.value(
                ByteData.sublistView(await File(path).readAsBytes()),
              ),
            ))
            .load();
      }
    });
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final (mode, width, height, year, kk) in [
      ('light', 412.0, 892.0, 1643, false),
      ('dark', 412.0, 892.0, 1847, false),
      ('dark', 320.0, 568.0, 1847, true),
      ('light', 412.0, 892.0, 1465, true),
    ]) {
      tester.view.physicalSize = Size(width, height);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('qazaq_atlas/preferences'),
        (call) async => call.method == 'getTheme' ? mode : null,
      );
      final boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: AtlasApp(key: UniqueKey(), loadTiles: false),
        ),
      );
      await tester.pumpAndSettle();
      if (kk) {
        await tester.tap(find.byKey(const Key('language')));
        await tester.pumpAndSettle();
      }
      tester
          .widget<Slider>(find.byKey(const Key('map-year-slider')))
          .onChanged!(year.toDouble());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.runAsync(() async {
        final image =
            await (boundary.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(
          '../outputs/1.7-$mode-${width.toInt()}-$year-${kk ? 'kk' : 'ru'}.png',
        ).writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }
    await tester.pumpWidget(const SizedBox());
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('qazaq_atlas/preferences'),
      null,
    );
  });
}
