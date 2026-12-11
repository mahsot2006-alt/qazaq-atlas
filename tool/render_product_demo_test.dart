import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khanate_atlas/main.dart';
import 'package:khanate_atlas/ui/atlas_chrome.dart';
import 'package:khanate_atlas/ui/year_navigation_bar.dart';
import 'package:khanate_atlas/data/affiliated_lands.dart';
import 'package:latlong2/latlong.dart';

void main() {
  testWidgets('Capture the product demo', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 890);
    await tester.runAsync(() async {
      for (final (name,path) in [
        ('Roboto','C:/Windows/Fonts/arial.ttf'),
        ('serif','C:/Windows/Fonts/arial.ttf'),
        ('Georgia','C:/Windows/Fonts/arial.ttf'),
        ('Noto Serif','C:/Windows/Fonts/arial.ttf'),
        ('MaterialIcons','build/unit_test_assets/fonts/MaterialIcons-Regular.otf'),
      ]) {
        await (FontLoader(name)..addFont(File(path).readAsBytes().then(ByteData.sublistView))).load();
      }
    });
    for (final lang in ['ru','kk']) {
      final key = GlobalKey();
      Future<void> snap(String name) async {
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          final img = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 1.6);
          final bytes = (await img.toByteData(format:ui.ImageByteFormat.png))!;
          await File('build/product-demo/$lang-$name.png').writeAsBytes(bytes.buffer.asUint8List());
          img.dispose();
        });
      }
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }
      await tester.pumpWidget(RepaintBoundary(key:key, child: const AtlasApp(loadTiles:false)));
      await tester.pumpAndSettle();
      if(lang=='kk') await tap(find.byKey(const Key('language')));
      tester.widget<Slider>(find.byKey(const Key('map-year-slider'))).onChanged!(1575);
      await tester.pumpAndSettle();
      await snap('map');
      final map = tester.widget<FlutterMap>(find.byType(FlutterMap).first);
      final point = map.mapController!.camera.latLngToScreenOffset(const LatLng(48.9,53.65));
      await tester.tapAt(tester.getTopLeft(find.byType(FlutterMap).first)+point);
      await tester.pumpAndSettle();
      expect(find.text(affiliatedLandsForYear(1575).first.name(lang=='kk')),findsOneWidget);
      await snap('source');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap(find.byKey(const Key('territory-mode')));
      final rulers = find.descendant(of: find.byWidgetPredicate((widget) => widget is DropdownMenu), matching: find.byType(TextField)).first;
      await tap(rulers);
      await snap('rulers');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      tester.widget<Slider>(find.byKey(const Key('map-year-slider'))).onChanged!(1594);
      await snap('compare');
      tester.widget<YearNavigationBar>(find.byType(YearNavigationBar)).onReset();
      await tester.pumpAndSettle();
      final groups = find.byWidgetPredicate((widget) => widget is AtlasMapPin && widget.count > 1).hitTestable();
      await tap(groups.first);
      await snap('group');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      tester.widget<Slider>(find.byKey(const Key('map-year-slider'))).onChanged!(1643);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('search')), '1643');
      await tester.pumpAndSettle();
      final event=find.byKey(const Key('event-orbulak'));
       await tap(event);
      await snap('event');
      await tap(find.byKey(const Key('open-chronology')));
      await snap('chronology');
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(event);
      final assistant = find.widgetWithIcon(OutlinedButton, Icons.auto_awesome_outlined);
      if (assistant.evaluate().isEmpty) {
        await tester.scrollUntilVisible(assistant, 130, scrollable: find.descendant(of: find.byKey(const Key('event-reading-scroll')), matching: find.byType(Scrollable)).first);
      }
      await tap(assistant);
      await snap('assistant');
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(find.byKey(const Key('bookmark-event')));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap(find.byKey(const Key('atlas-menu')));
      await tap(find.text(lang=='kk' ? 'Таңдаулылар' : 'Избранное'));
      await snap('saved');
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    }
  });
}







