import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/data/historical_event.dart';
import 'package:khanate_atlas/data/regions.dart';
import 'package:khanate_atlas/main.dart';
import 'package:khanate_atlas/ui/feedback_screen.dart';

void main() {
  test('All seventeen oblasts have sourced events within the khanate-era catalogue', () {
    expect(kazakhstanRegions.where((r) => !r.city).length, 17);
    for (final region in kazakhstanRegions.where((r) => !r.city)) {
      final events = historicalEvents.where(
        (e) => e.regionIds.contains(region.id),
      );
      expect(events, isNotEmpty, reason: region.id);
      expect(events.every((e) => e.allSources.isNotEmpty), isTrue);
    }
    for (final event in historicalEvents) {
      expect(
        event.regionIds.every((id) => kazakhstanRegions.any((r) => r.id == id)),
        isTrue,
      );
      expect(event.details, isNotNull, reason: event.id);
      expect(event.year, inInclusiveRange(1465, 1847));
    }
    final torgai = historicalEvents.singleWhere((e) => e.id == 'torgai-1838');
    expect(torgai.showOnMap, isFalse);
    expect(torgai.matches('Костанайская'), isTrue);
    expect(torgai.matches('Ақтөбе'), isTrue);
    expect(catalogueMaxYear, 1847);
  });

  testWidgets(
    'A region without a precise event location gets an explicit guide, not an event pin',
    (tester) async {
      await tester.pumpWidget(const AtlasApp(loadTiles: false));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('regions-mode')));
      await tester.pumpAndSettle();
      expect(find.text('17 / 17'), findsOneWidget);
      final region = find.byKey(const Key('region-kostanay'));
      await tester.scrollUntilVisible(
        region,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(region);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('active-region')), findsOneWidget);
      expect(find.byKey(const Key('region-guide-kostanay')), findsOneWidget);
      expect(find.byKey(const Key('marker-torgai-1838')), findsNothing);
      expect(find.byKey(const Key('event-torgai-1838')), findsOneWidget);
      await tester.tap(find.byKey(const Key('region-guide-kostanay')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Место не установлено'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Feedback validates, prepares a mail draft and supports copy when no mail app exists',
    (tester) async {
      String? uriText;
      String? copied;
      var canOpen = true;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('qazaq_atlas/contact'),
        (call) async {
          expect(call.method, 'openEmail');
          uriText = call.arguments as String;
          return canOpen;
        },
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('qazaq_atlas/contact'),
          null,
        );
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
      });
      await tester.pumpWidget(
        MaterialApp(
          home: FeedbackScreen(kazakh: false, event: historicalEvents.first),
        ),
      );
      await tester.pumpAndSettle();
      final description = find.byKey(const Key('feedback-description'));
      await tester.scrollUntilVisible(
        description,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        description,
        'Проверьте дату и уточните источник. Ссылка: https://example.org/a?x=1&y=2',
      );
      final email = find.byKey(const Key('feedback-email'));
      await tester.scrollUntilVisible(
        email,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(email);
      await tester.pumpAndSettle();
      final uri = Uri.parse(uriText!);
      expect(uri.scheme, 'mailto');
      expect(uri.path, atlasAuthorEmail);
      expect(uri.queryParameters['body'], contains('ID: foundation'));
      expect(
        uri.queryParameters['body'],
        contains('https://example.org/a?x=1&y=2'),
      );
      canOpen = false;
      await tester.tap(email);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Почтовое приложение не найдено'),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.byType(IconButton),
        ),
      );
      await tester.pumpAndSettle();
      final copy = find.byKey(const Key('feedback-copy'));
      await tester.ensureVisible(copy);
      await tester.pumpAndSettle();
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(copied, contains('ID: foundation'));
      expect(copied, contains('Проверьте дату'));
      expect(tester.takeException(), isNull);
    },
  );
}
