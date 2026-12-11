import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:khanate_atlas/main.dart';

void main() {
  testWidgets(
    'Timeline opens cards and preserves search when returning to map',
    (tester) async {
      await tester.pumpWidget(const AtlasApp(loadTiles: false));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('search')), '1465');
      await tester.tap(find.byKey(const Key('view-mode')));
      await tester.pumpAndSettle();
      expect(find.text('XV век'), findsOneWidget);
      expect(find.byKey(const Key('timeline-foundation')), findsOneWidget);
      expect(find.byKey(const Key('timeline-orbulak')), findsNothing);
      await tester.tap(find.byKey(const Key('view-mode')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('timeline-foundation')), findsOneWidget);
      await tester.tap(find.byKey(const Key('timeline-foundation')));
      await tester.pumpAndSettle();
      expect(find.text('Карточка события'), findsOneWidget);
      await tester.tap(find.byTooltip('Закрыть'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('map-mode')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('marker-foundation')), findsOneWidget);
      expect(find.byKey(const Key('marker-orbulak')), findsNothing);
      final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
      expect(map.mapController!.camera.center.latitude, closeTo(43.2, .01));
    },
  );

  testWidgets('Small screen timeline supports Kazakh and empty state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('view-mode')));
    await tester.tap(find.byKey(const Key('language')));
    await tester.pumpAndSettle();
    expect(find.text('XV ғасыр'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('search')), '9999');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('timeline-foundation')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
