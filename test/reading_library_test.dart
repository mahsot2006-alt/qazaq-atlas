import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/main.dart';
import 'package:khanate_atlas/ui/year_navigation_bar.dart';

void main() {
  testWidgets('A saved event opens after restart at the saved chapter', (
    tester,
  ) async {
    const channel = MethodChannel('qazaq_atlas/reading');
    final stored = <String, Object?>{};
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'read') return Map.of(stored);
      final args = call.arguments as Map;
      if (args['value'] == null) {
        stored.remove(args['key']);
      } else {
        stored[args['key'] as String] = args['value'];
      }
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('search')), '1643');
    await tester.pumpAndSettle();
    await tap(find.byKey(const Key('event-orbulak')));
    await tap(find.byKey(const Key('bookmark-event')));
    await tap(find.byKey(const Key('open-chronology')));
    await tap(find.byKey(const Key('next-stage')));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(stored['saved/orbulak'], true);
    expect(double.parse(stored['at/orbulak'] as String), closeTo(.1, .00001));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    await tap(find.byKey(const Key('atlas-menu')));
    await tap(find.text('Избранное'));
    await tap(find.widgetWithText(ListTile, 'Орбулакская битва').last);
    expect(find.text('Продолжить просмотр'), findsOneWidget);
    await tap(find.byKey(const Key('bookmark-event')));
    expect(stored.containsKey('saved/orbulak'), false);
    await tap(find.byKey(const Key('open-chronology')));
    expect(
      tester.widget<Text>(find.byKey(const Key('stage-number'))).data,
      '2 / 10',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Source-period navigation selects the next documented year', (
    tester,
  ) async {
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    tester.widget<Slider>(find.byKey(const Key('map-year-slider'))).onChanged!(
      1845,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('territory-period-label')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Следующий срез'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<YearNavigationBar>(find.byType(YearNavigationBar)).year,
      1846,
    );
    await tester.tap(find.byKey(const Key('territory-period-label')));
    await tester.pumpAndSettle();
    expect(find.text('Следующий срез'), findsNothing);
    expect(find.text('Предыдущий срез'), findsOneWidget);
  });
}
