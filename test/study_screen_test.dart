import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/main.dart';
import 'support/map_markers.dart';

void main() {
  testWidgets('Opens the event-specific study screen in Kazakh without requiring sign-in for bibliography', (tester) async {
    await tester.pumpWidget(const AtlasApp(loadTiles:false));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language')));
    await tester.pumpAndSettle();
    await openMapEvent(tester,'foundation');
    final action=find.text('Оқу жазбасы мен дереккөздер');
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(find.text('Қазақ хандығының құрылуы'),findsOneWidget);
    expect(find.text('Crossref дерегін ашу'),findsOneWidget);
    expect(find.text('Жеке жазбаны ашу'),findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Оқиға туралы'),findsOneWidget);
  });
}
