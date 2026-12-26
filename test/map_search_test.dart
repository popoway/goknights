import 'package:material_ui/material_ui.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as flutter_material;
import 'package:flutter_i18n/flutter_i18n.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:goknights/map.dart';
import 'package:material_floating_search_bar_plus/material_floating_search_bar_plus.dart';
import 'package:platform_maps_flutter/platform_maps_flutter.dart';

class _DeniedGeolocator extends GeolocatorPlatform {
  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.deniedForever;
}

void main() {
  testWidgets('map fills its page while search respects the top safe area',
      (tester) async {
    Future<double> pumpWithInsets(EdgeInsets insets) async {
      await tester.pumpWidget(MaterialApp(
        localizationsDelegates: [
          FlutterI18nDelegate(
            translationLoader: FileTranslationLoader(
              fallbackFile: 'en',
              basePath: 'assets/flutter_i18n',
            ),
          ),
          // ignore: deprecated_member_use
          flutter_localizations.GlobalMaterialLocalizations.delegate,
        ],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(padding: insets, viewPadding: insets),
          child: child!,
        ),
        home: const MyMapPage(title: 'Map'),
      ));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(PlatformMap)),
          tester.getRect(find.byType(MyMapPage)));
      return tester.getTopLeft(find.text('Search buildings...')).dy;
    }

    final withoutStatusBar = await pumpWithInsets(EdgeInsets.zero);
    final withStatusBar = await pumpWithInsets(
        const EdgeInsets.only(top: 60, right: 84, bottom: 34));
    expect(withStatusBar - withoutStatusBar, closeTo(60, 0.1));
  });

  testWidgets('map search filters buildings and selects a result',
      (tester) async {
    final geolocator = GeolocatorPlatform.instance;
    GeolocatorPlatform.instance = _DeniedGeolocator();
    addTearDown(() => GeolocatorPlatform.instance = geolocator);

    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: [
        FlutterI18nDelegate(
          translationLoader: FileTranslationLoader(
            fallbackFile: 'en',
            basePath: 'assets/flutter_i18n',
          ),
        ),
        // ignore: deprecated_member_use
        flutter_localizations.GlobalMaterialLocalizations.delegate,
      ],
      home: const MyMapPage(title: 'Map'),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search buildings...'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(flutter_material.TextField), 'kiely');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    final map = tester.widget<PlatformMap>(find.byType(PlatformMap));
    expect(map.markers.map((marker) => marker.infoWindow.title),
        ['Kiely Hall (KY)']);
    await tester.tap(find.text('Kiely Hall (KY)'));
    await tester.pumpAndSettle();

    final controller = tester
        .widget<FloatingSearchBar>(find.byType(FloatingSearchBar))
        .controller!;
    expect(controller.query, 'Kiely Hall (KY)');
    expect(controller.isClosed, isTrue);
  });
}
