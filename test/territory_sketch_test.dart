import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/ui/territory_sketch.dart';

void main() {
  testWidgets(
    'Fullscreen sketch retains the selected comparison and supports zoom limits',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: TerritorySketch(period: 1, kazakh: false),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('compare-territories')));
      await tester.tap(find.byKey(const Key('compare-territories')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('sketch-fullscreen')));
      await tester.tap(find.byKey(const Key('sketch-fullscreen')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('territory-sketch-fullscreen')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<FilterChip>(find.byKey(const Key('compare-territories')))
            .selected,
        isTrue,
      );
      InteractiveViewer viewer() => tester.widget<InteractiveViewer>(
        find.byKey(const Key('territory-sketch-viewer')),
      );
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.byKey(const Key('sketch-zoom-in')));
        await tester.pump();
      }
      expect(viewer().transformationController!.value.getMaxScaleOnAxis(), 4);
      await tester.tap(find.byKey(const Key('sketch-reset')));
      await tester.pump();
      expect(viewer().transformationController!.value.getMaxScaleOnAxis(), 1);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('territory-sketch-fullscreen')),
        findsNothing,
      );
      expect(
        tester
            .widget<FilterChip>(find.byKey(const Key('compare-territories')))
            .selected,
        isTrue,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Fullscreen Kazakh sketch fits a short landscape viewport with large text',
    (tester) async {
      tester.view.physicalSize = const Size(640, 360);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(1.4)),
            child: child!,
          ),
          home: const Scaffold(
            body: SingleChildScrollView(
              child: TerritorySketch(period: 1, kazakh: true),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('sketch-fullscreen')));
      await tester.tap(find.byKey(const Key('sketch-fullscreen')));
      await tester.pumpAndSettle();
      expect(find.text('Аумақ сызбасы'), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const Key('territory-sketch-viewer'))).height,
        greaterThan(90),
      );
      await tester.tap(find.byKey(const Key('sketch-zoom-in')));
      await tester.pump();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Territory comparison zooms, resets and follows the chosen period',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: TerritorySketch(period: 0, kazakh: false),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      InteractiveViewer viewer() => tester.widget<InteractiveViewer>(
        find.byKey(const Key('territory-sketch-viewer')),
      );
      TerritorySketchPainter painter() => tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .whereType<TerritorySketchPainter>()
          .single;
      expect(painter().compare, isFalse);
      await tester.tap(find.byKey(const Key('compare-territories')));
      await tester.pumpAndSettle();
      expect(painter().compare, isTrue);
      expect(find.text('1458–1500'), findsOneWidget);
      expect(find.text('1500–1521'), findsOneWidget);
      await tester.tap(find.byKey(const Key('sketch-zoom-in')));
      await tester.pumpAndSettle();
      expect(viewer().transformationController!.value.getMaxScaleOnAxis(), 1.5);
      await tester.tap(find.byKey(const Key('sketch-zoom-out')));
      await tester.pumpAndSettle();
      expect(viewer().transformationController!.value.getMaxScaleOnAxis(), 1);
      await tester.tap(find.byKey(const Key('sketch-zoom-in')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sketch-reset')));
      await tester.pumpAndSettle();
      expect(viewer().transformationController!.value.getMaxScaleOnAxis(), 1);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: TerritorySketch(period: 1, kazakh: true),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(painter().period, 1);
      expect(painter().kazakh, isTrue);
      expect(find.text('Екі кезеңді салыстыру'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Territory sketch fits narrow screens with enlarged Kazakh text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(1.4)),
            child: child!,
          ),
          home: const Scaffold(
            body: SingleChildScrollView(
              child: TerritorySketch(period: 1, kazakh: true),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final compare = find.byKey(const Key('compare-territories'));
      await tester.ensureVisible(compare);
      await tester.pumpAndSettle();
      await tester.tap(compare);
      await tester.pumpAndSettle();
      expect(tester.widget<FilterChip>(compare).selected, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}
