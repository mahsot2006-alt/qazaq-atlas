import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/historical_event.dart';

// A zoomed-out marker may represent several nearby events.
Finder mapMarkerFor(String id) {
  final event = historicalEvents.singleWhere((e) => e.id == id);
  return find.byTooltip(
    RegExp('${RegExp.escape(event.titleRu)}|${RegExp.escape(event.titleKk)}'),
  );
}

Future<void> openMapEvent(WidgetTester tester, String id) async {
  await tester.tap(mapMarkerFor(id));
  await tester.pumpAndSettle();
  final grouped = find.byKey(Key('group-$id'));
  if (grouped.evaluate().isNotEmpty) {
    await tester.ensureVisible(grouped);
    await tester.pumpAndSettle();
    await tester.tap(grouped);
    await tester.pumpAndSettle();
  }
}
