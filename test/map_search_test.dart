import 'package:flutter/material.dart';
import 'package:flutter_i18n/flutter_i18n.dart';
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
      ],
      home: const MyMapPage(title: 'Map'),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search buildings...'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'kiely');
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
