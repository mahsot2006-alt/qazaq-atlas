import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> openFilters(WidgetTester tester) async {
  if (find.byKey(const Key('category-0')).evaluate().isEmpty) {
    await tester.tap(find.byKey(const Key('filters-toggle')));
    await tester.pumpAndSettle();
  }
}
