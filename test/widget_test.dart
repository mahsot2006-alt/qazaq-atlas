import 'support/map_markers.dart';
import 'support/filters.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:khanate_atlas/main.dart';

void main() {
  testWidgets('Search submission and category changes reveal matching places', (
    tester,
  ) async {
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    final map = tester
        .widget<FlutterMap>(find.byType(FlutterMap))
        .mapController!;
    await tester.enterText(find.byKey(const Key('search')), '1643');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(map.camera.center.latitude, closeTo(44.3, .01));
    expect(map.camera.center.longitude, closeTo(79.9, .01));
    expect(mapMarkerFor('orbulak').hitTestable(), findsOneWidget);

    await tester.tap(find.byTooltip('Очистить'));
    await tester.pumpAndSettle();
    await openFilters(tester);
    final battle = find.byKey(const Key('category-2'));
    await tester.ensureVisible(battle);
    await tester.tap(battle);
    await tester.pumpAndSettle();
    expect(mapMarkerFor('shaibani-1510').hitTestable(), findsOneWidget);
    expect(mapMarkerFor('orbulak').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Event drawer follows the finger and snaps open or closed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();

    final handle = find.byKey(const Key('toggle-event-list'));
    final map = find.byType(FlutterMap);
    final mapSize = tester.getSize(map);
    final sheet = find.byKey(const Key('atlas-sheet-surface'));
    final compactHeight = tester.getSize(sheet).height;

    final drag = await tester.startGesture(tester.getCenter(handle));
    await drag.moveBy(const Offset(0, -30));
    await drag.moveBy(const Offset(0, -90));
    await tester.pump();
    expect(tester.getSize(sheet).height, greaterThan(compactHeight + 60));
    expect(tester.getSize(map), mapSize);
    await drag.moveBy(const Offset(0, -240));
    await drag.up();
    await tester.pumpAndSettle();
    expect(tester.getSize(sheet).height, greaterThan(compactHeight));
    expect(
      find.byKey(const PageStorageKey('map-events')).hitTestable(),
      findsOneWidget,
    );

    final close = await tester.startGesture(tester.getCenter(handle));
    await close.moveBy(const Offset(0, 30));
    await close.moveBy(const Offset(0, 380));
    await close.up();
    await tester.pumpAndSettle();
    expect(tester.getSize(sheet).height, lessThan(compactHeight));
    expect(tester.getSize(map), mapSize);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Zoom, map expansion and legend preserve event filters', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    final map = tester
        .widget<FlutterMap>(find.byType(FlutterMap))
        .mapController!;
    final zoom = map.camera.zoom;
    await tester.tap(find.byTooltip('Приблизить'));
    await tester.pumpAndSettle();
    expect(map.camera.zoom, closeTo(zoom + 1, .01));
    await tester.tap(find.byTooltip('Отдалить'));
    await tester.pumpAndSettle();
    expect(map.camera.zoom, closeTo(zoom, .01));

    final sheet = find.byKey(const Key('atlas-sheet-surface'));
    final oldHeight = tester.getSize(sheet).height;
    final mapSize = tester.getSize(find.byType(FlutterMap));
    await tester.tap(find.byKey(const Key('toggle-event-list')));
    await tester.pumpAndSettle();
    expect(tester.getSize(sheet).height, lessThan(oldHeight));
    expect(tester.getSize(find.byType(FlutterMap)), mapSize);
    await tester.tap(find.byTooltip('Цвета событий'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Его размер не означает'), findsOneWidget);
    Navigator.of(tester.element(find.textContaining('Его размер не означает')))
        .pop();
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('search')), '1643');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Обзор карты'));
    await tester.pumpAndSettle();
    expect(map.camera.center.latitude, closeTo(44.3, .01));
    expect(mapMarkerFor('orbulak'), findsOneWidget);
    expect(mapMarkerFor('foundation'), findsNothing);
    await tester.tap(find.byKey(const Key('toggle-event-list')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('event-orbulak')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Marker opens sourced card and language remains consistent', (
    tester,
  ) async {
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    await openMapEvent(tester, 'foundation');
    expect(find.text('Карточка события'), findsOneWidget);
    expect(find.textContaining('Н.А. Атыгаев'), findsOneWidget);
    await tester.ensureVisible(find.text('Қазақша'));
    await tester.tap(find.text('Қазақша'));
    await tester.pumpAndSettle();
    expect(find.text('Оқиға туралы'), findsOneWidget);
    await tester.ensureVisible(find.byTooltip('Жабу'));
    await tester.tap(find.byTooltip('Жабу'));
    await tester.pumpAndSettle();
    expect(find.text('Хандық және халық қозғалыстары'), findsOneWidget);
    await tester.tap(find.byKey(const Key('event-foundation')));
    await tester.pumpAndSettle();
    expect(find.text('Оқиға туралы'), findsOneWidget);
  });

  testWidgets('Assistant opens from the selected event in Kazakh', (
    tester,
  ) async {
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language')));
    await tester.pumpAndSettle();
    await openMapEvent(tester, 'foundation');
    final assistant = find.text('ЖИ-ден сұрау');
    await tester.ensureVisible(assistant);
    await tester.tap(assistant);
    await tester.pumpAndSettle();
    expect(find.text('Атлас көмекшісі'), findsOneWidget);
    expect(find.text('Қазақ хандығының құрылуы'), findsOneWidget);
    expect(find.text('Нақты не белгілі?'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Оқиға туралы'), findsOneWidget);
  });

  testWidgets('Search and category filter affect list and map together', (
    tester,
  ) async {
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('search')), '1643');
    await tester.pumpAndSettle();
    expect(mapMarkerFor('orbulak'), findsOneWidget);
    expect(mapMarkerFor('foundation'), findsNothing);
    expect(find.byKey(const Key('event-orbulak')), findsOneWidget);
    await openFilters(tester);
    await tester.tap(find.byKey(const Key('category-1')));
    await tester.pumpAndSettle();
    expect(mapMarkerFor('orbulak'), findsNothing);
    expect(
      find.text('Ничего не найдено. Измените поиск или фильтр.'),
      findsOneWidget,
    );
    await tester.enterText(find.byKey(const Key('search')), '');
    await tester.pumpAndSettle();
    expect(mapMarkerFor('foundation'), findsOneWidget);
  });

  testWidgets(
    'English atlas works offline and finds an English event caption',
    (tester) async {
      await tester.pumpWidget(const AtlasApp());
      await tester.pumpAndSettle();
      expect(find.byType(TileLayer), findsNothing);
      await tester.tap(find.byKey(const Key('language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('language')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('search')), 'Orbulak');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('Battle of Orbulak'), findsOneWidget);
      expect(find.byTooltip('Battle of Orbulak').hitTestable(), findsOneWidget);
      await tester.tap(find.byKey(const Key('atlas-menu')));
      await tester.pumpAndSettle();
      expect(find.text('Detailed OpenStreetMap'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Small screen supports Kazakh and map controls', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const AtlasApp(loadTiles: false));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language')));
    await tester.pumpAndSettle();
    expect(find.text('Хандық және халық қозғалыстары'), findsOneWidget);
    await tester.tap(find.byTooltip('Үлкейту'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Картаға шолу'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
