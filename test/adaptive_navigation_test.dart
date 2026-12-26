import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    hide GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart' as material;
import 'package:flutter/services.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as flutter_material;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_i18n/flutter_i18n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goknights/dept/tutoring.dart';
import 'package:goknights/aboutapp.dart';
import 'package:goknights/home.dart';
import 'package:goknights/main.dart';
import 'package:goknights/map.dart';
import 'package:goknights/options.dart';
import 'package:material_floating_search_bar_plus/material_floating_search_bar_plus.dart';
import 'package:material_ui/material_ui.dart' as material_ui;
import 'package:platform_maps_flutter/platform_maps_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({'role': 'current'});
    dotenv.loadFromString(isOptional: true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/quick_actions'),
      (_) async => null,
    );
  });

  tearDown(() {
    PlatformInfo.debugIsIOSOverride = null;
    PlatformInfo.debugIOS26OrHigher = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/quick_actions'),
      null,
    );
  });

  Widget app({double? topBarTop}) => material.Theme(
        data: material.ThemeData.light(),
        child: CupertinoApp(
          navigatorKey: NavigationService.navigatorKey,
          localizationsDelegates: [
            FlutterI18nDelegate(
              translationLoader: FileTranslationLoader(
                fallbackFile: 'en',
                basePath: 'assets/flutter_i18n',
              ),
            ),
            ...material_ui.GlobalMaterialLocalizations.delegates,
            material_ui.GlobalMaterialLocalizations.delegate,
            // ignore: deprecated_member_use
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => FlutterI18n.rootAppBuilder()(
            context,
            material_ui.Theme(
              data: material_ui.ThemeData.light(),
              child: AdaptiveToolbarHost(
                debugTopBarTop: topBarTop,
                child: child!,
              ),
            ),
          ),
          home: const CupertinoTabBarDemo(),
        ),
      );

  AdaptiveScaffold shell(WidgetTester tester) => tester
      .widgetList<AdaptiveScaffold>(find.byType(AdaptiveScaffold))
      .firstWhere((scaffold) => scaffold.bottomNavigationBar != null);

  testWidgets('tabs preserve their navigation stack and handle back',
      (tester) async {
    PlatformInfo.debugIsIOSOverride = false;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(shell(tester).bottomNavigationBar!.useNativeBottomBar, isTrue);
    await tester.tap(find.text('Tutoring'));
    await tester.pumpAndSettle();
    expect(find.byType(MyTutoringPage), findsOneWidget);
    expect(ModalRoute.of(tester.element(find.byType(MyTutoringPage))),
        isA<material.MaterialPageRoute<void>>());

    shell(tester).bottomNavigationBar!.onTap!(1);
    await tester.pumpAndSettle();
    expect(find.text('Welcome to ChatKnights'), findsOneWidget);
    await tester.tap(find.byIcon(CupertinoIcons.pencil_slash));
    await tester.pumpAndSettle();
    expect(find.text('Remove all messages?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Remove all messages?'), findsNothing);
    shell(tester).bottomNavigationBar!.onTap!(0);
    await tester.pumpAndSettle();
    expect(find.byType(MyTutoringPage), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MyTutoringPage), findsNothing);
    expect(find.text('GoKnights'), findsOneWidget);
  });

  testWidgets('legacy iOS tabs have distinct Cupertino icons', (tester) async {
    PlatformInfo.debugIsIOSOverride = true;
    PlatformInfo.debugIOS26OrHigher = false;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    final destinations = shell(tester).bottomNavigationBar!.items!;
    expect(destinations.map((item) => item.icon), [
      CupertinoIcons.layers_alt,
      CupertinoIcons.chat_bubble_text,
      CupertinoIcons.map,
      CupertinoIcons.profile_circled,
    ]);
    await tester.tap(find.text('Tutoring'));
    await tester.pumpAndSettle();
    expect(find.byType(MyTutoringPage), findsOneWidget);
    expect(ModalRoute.of(tester.element(find.byType(MyTutoringPage))),
        isA<CupertinoPageRoute<void>>());
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MyTutoringPage), findsNothing);
  });

  testWidgets('iOS 26 shell uses native symbols and retains tab state',
      (tester) async {
    PlatformInfo.debugIsIOSOverride = true;
    PlatformInfo.debugIOS26OrHigher = true;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    final bar = shell(tester).bottomNavigationBar!;
    expect(bar.items!.map((item) => item.icon), [
      'square.stack.3d.up',
      'bubble.left.and.bubble.right',
      'map',
      'person.crop.circle',
    ]);
    ToolbarRegistry? registry() =>
        ToolbarRegistry.maybeOf(tester.element(find.byType(MyHomePage)));
    expect(registry()!.active!.appBar!.title, 'GoKnights');
    await tester.tap(find.text('Tutoring'));
    await tester.pumpAndSettle();
    final detailRegistry =
        ToolbarRegistry.maybeOf(tester.element(find.byType(MyTutoringPage)))!;
    expect(detailRegistry.active!.appBar!.title, 'Tutoring');
    expect(detailRegistry.active!.canPop, isTrue);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    bar.onTap!(1);
    await tester.pumpAndSettle();
    expect(find.text('Welcome to ChatKnights'), findsOneWidget);
    final chatContext = tester.element(find.text('Welcome to ChatKnights'));
    final chatRegistry = ToolbarRegistry.maybeOf(chatContext)!;
    expect(chatRegistry.active!.appBar!.title, 'Chat');
    expect(chatRegistry.tabBarOwnerFor(chatRegistry.active), isNotNull);
    shell(tester).bottomNavigationBar!.onTap!(0);
    await tester.pumpAndSettle();
    expect(find.text('GoKnights'), findsOneWidget);
    expect(registry()!.active!.appBar!.title, 'GoKnights');
  });

  testWidgets('vertical Duo bar does not reserve horizontal tab-bar space',
      (tester) async {
    PlatformInfo.debugIsIOSOverride = true;
    PlatformInfo.debugIOS26OrHigher = true;
    tester.view.viewPadding = const FakeViewPadding(right: 84);
    addTearDown(tester.view.resetViewPadding);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    final body = shell(tester).body! as Padding;
    expect(body.padding, EdgeInsets.zero);
    final home = tester
        .widgetList<AdaptiveScaffold>(find.byType(AdaptiveScaffold))
        .firstWhere((scaffold) => scaffold.appBar?.title == 'GoKnights');
    expect(shell(tester).backgroundColor, home.backgroundColor);
    expect(home.backgroundColor, CupertinoColors.white);

    shell(tester).bottomNavigationBar!.onTap!(2);
    await tester.pumpAndSettle();
    final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find
          .ancestor(
            of: find.byType(PlatformMap),
            matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
          )
          .first,
    );
    expect(region.value, SystemUiOverlayStyle.dark);
  });

  testWidgets('unfolded portrait Discover grid fits its last row',
      (tester) async {
    PlatformInfo.debugIsIOSOverride = true;
    PlatformInfo.debugIOS26OrHigher = true;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(700, 1000);
    tester.view.viewPadding = const FakeViewPadding(top: 40, bottom: 34);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetViewPadding);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    final grid = find.byType(GridView);
    final gridRect = tester.getRect(grid);
    for (final label in ['Directory', 'News', 'Athletics']) {
      final button = find.ancestor(
        of: find.text(label),
        matching: find.byType(CupertinoButton),
      );
      final buttonRect = tester.getRect(button);
      expect(buttonRect.bottom, lessThanOrEqualTo(gridRect.bottom));
      expect(find.text(label).hitTestable(), findsOneWidget);
    }
    expect(
        tester
            .getRect(find.ancestor(
              of: find.text('Athletics'),
              matching: find.byType(CupertinoButton),
            ))
            .bottom,
        closeTo(gridRect.bottom, 0.1));
  });

  testWidgets('compact portrait Discover grid can scroll to its last row',
      (tester) async {
    PlatformInfo.debugIsIOSOverride = true;
    PlatformInfo.debugIOS26OrHigher = true;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 480);
    tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 20);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetViewPadding);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.drag(find.byType(GridView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Athletics').hitTestable(), findsOneWidget);
  });

  testWidgets('Duo shell and map status icons adapt to dark mode',
      (tester) async {
    PlatformInfo.debugIsIOSOverride = true;
    PlatformInfo.debugIOS26OrHigher = true;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    tester.view.viewPadding = const FakeViewPadding(right: 84);
    addTearDown(tester.view.resetViewPadding);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    final home = tester
        .widgetList<AdaptiveScaffold>(find.byType(AdaptiveScaffold))
        .firstWhere((scaffold) => scaffold.appBar?.title == 'GoKnights');
    expect(shell(tester).backgroundColor, CupertinoColors.black);
    expect(home.backgroundColor, shell(tester).backgroundColor);
    shell(tester).bottomNavigationBar!.onTap!(2);
    await tester.pumpAndSettle();
    final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find
          .ancestor(
            of: find.byType(PlatformMap),
            matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
          )
          .first,
    );
    expect(region.value, SystemUiOverlayStyle.light);
  });

  testWidgets('map can extend under the horizontal native tab bar',
      (tester) async {
    PlatformInfo.debugIsIOSOverride = true;
    PlatformInfo.debugIOS26OrHigher = true;
    tester.view.viewPadding = const FakeViewPadding(top: 60, bottom: 34);
    addTearDown(tester.view.resetViewPadding);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    shell(tester).bottomNavigationBar!.onTap!(2);
    await tester.pumpAndSettle();

    expect(find.byType(MyMapPage), findsOneWidget);
    final body = shell(tester).body! as Padding;
    expect(body.padding, EdgeInsets.zero);
  });

  for (final onLeft in [false, true]) {
    testWidgets(
        'landscape Duo map fills screen with bar on '
        '${onLeft ? 'left' : 'right'}', (tester) async {
      PlatformInfo.debugIsIOSOverride = true;
      PlatformInfo.debugIOS26OrHigher = true;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1000, 700);
      final insets = onLeft
          ? const FakeViewPadding(left: 84)
          : const FakeViewPadding(right: 84);
      tester.view.padding = insets;
      tester.view.viewPadding = insets;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(shell(tester).extendBody, isFalse);
      shell(tester).bottomNavigationBar!.onTap!(2);
      await tester.pumpAndSettle();

      final map = tester.widget<PlatformMap>(find.byType(PlatformMap));
      final mapState = tester.state(find.byType(PlatformMap));
      expect(tester.getRect(find.byType(PlatformMap)),
          const Rect.fromLTWH(0, 0, 1000, 700));
      expect(map.padding.left, onLeft ? 92 : 8);
      expect(map.padding.right, onLeft ? 8 : 92);
      expect(map.myLocationButtonEnabled, isTrue);
      expect(tester.getRect(find.byType(FloatingSearchAppBar)).left,
          greaterThanOrEqualTo(onLeft ? 84 : 0));
      expect(tester.getRect(find.byType(FloatingSearchAppBar)).right,
          lessThanOrEqualTo(onLeft ? 1000 : 916));
      shell(tester).bottomNavigationBar!.onTap!(0);
      await tester.pumpAndSettle();
      expect(shell(tester).extendBody, isFalse);
      shell(tester).bottomNavigationBar!.onTap!(2);
      await tester.pumpAndSettle();
      expect(tester.widget<PlatformMap>(find.byType(PlatformMap)).key, map.key);
      expect(tester.state(find.byType(PlatformMap)), same(mapState));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('map preserves camera when Duo strip changes', (tester) async {
    PlatformInfo.debugIsIOSOverride = true;
    PlatformInfo.debugIOS26OrHigher = true;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(700, 1000);
    tester.view.padding = const FakeViewPadding(top: 40, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 40, bottom: 34);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    shell(tester).bottomNavigationBar!.onTap!(2);
    await tester.pumpAndSettle();
    final oldMap = tester.widget<PlatformMap>(find.byType(PlatformMap));
    const position = CameraPosition(target: LatLng(40.73, -73.81), zoom: 17);
    oldMap.onCameraMove!(position);

    tester.view.physicalSize = const Size(1000, 700);
    tester.view.padding = const FakeViewPadding(right: 84);
    tester.view.viewPadding = const FakeViewPadding(right: 84);
    await tester.pumpAndSettle();
    final newMap = tester.widget<PlatformMap>(find.byType(PlatformMap));
    expect(newMap.key, isNot(oldMap.key));
    expect(newMap.initialCameraPosition, same(position));
    expect(newMap.padding.right, 92);
    expect(tester.takeException(), isNull);
  });

  for (final brightness in [Brightness.light, Brightness.dark]) {
    testWidgets('Me extends behind the native bar in $brightness',
        (tester) async {
      PlatformInfo.debugIsIOSOverride = true;
      PlatformInfo.debugIOS26OrHigher = true;
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(500, 844);
      tester.view.padding = const FakeViewPadding(top: 60, bottom: 34);
      tester.view.viewPadding = const FakeViewPadding(top: 60, bottom: 34);
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      PackageInfo.setMockInitialValues(
        appName: 'GoKnights',
        packageName: 'goknights',
        version: '1.0',
        buildNumber: '1',
        buildSignature: '',
      );
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      shell(tester).bottomNavigationBar!.onTap!(3);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect((shell(tester).body! as Padding).padding, EdgeInsets.zero);
      final page = find.byType(MyOptionsPage);
      final scaffold = tester.widget<AdaptiveScaffold>(
        find
            .descendant(of: page, matching: find.byType(AdaptiveScaffold))
            .first,
      );
      expect(
        scaffold.backgroundColor,
        CupertinoColors.systemGroupedBackground
            .resolveFrom(tester.element(page)),
      );
      final scroll = find.descendant(
        of: page,
        matching: find.byType(CustomScrollView),
      );
      expect(tester.getRect(scroll).bottom, closeTo(810, 0.1));
      final spacer = tester.widget<CustomScrollView>(scroll).slivers.last
          as SliverToBoxAdapter;
      expect((spacer.child! as SizedBox).height, 80);
      await tester.drag(scroll, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('About GoKnights').hitTestable(), findsOneWidget);
      expect(find.textContaining('GoKnights has enlivened').hitTestable(),
          findsOneWidget);
      expect(
        tester.getBottomLeft(find.textContaining('GoKnights has enlivened')).dy,
        lessThanOrEqualTo(844 - 80),
      );
      await tester.tap(find.text('About GoKnights'));
      await tester.pumpAndSettle();
      expect(find.byType(AboutAppPage), findsOneWidget);
      expect(
        tester
            .widget<Padding>(find
                .ancestor(
                  of: find.byType(AboutAppPage),
                  matching: find.byWidgetPredicate(
                    (widget) =>
                        widget is Padding &&
                        widget.padding == const EdgeInsets.only(bottom: 80),
                  ),
                )
                .first)
            .padding,
        const EdgeInsets.only(bottom: 80),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Me does not reserve horizontal bar space for a vertical bar',
      (tester) async {
    PlatformInfo.debugIsIOSOverride = true;
    PlatformInfo.debugIOS26OrHigher = true;
    tester.view.viewPadding = const FakeViewPadding(right: 84);
    addTearDown(tester.view.resetViewPadding);
    PackageInfo.setMockInitialValues(
      appName: 'GoKnights',
      packageName: 'goknights',
      version: '1.0',
      buildNumber: '1',
      buildSignature: '',
    );
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    shell(tester).bottomNavigationBar!.onTap!(3);
    await tester.pumpAndSettle();

    final scroll = find.descendant(
      of: find.byType(MyOptionsPage),
      matching: find.byType(CustomScrollView),
    );
    final spacer = tester.widget<CustomScrollView>(scroll).slivers.last
        as SliverToBoxAdapter;
    expect((spacer.child! as SizedBox).height, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Me does not add native bar spacing on legacy iOS',
      (tester) async {
    PlatformInfo.debugIsIOSOverride = true;
    PlatformInfo.debugIOS26OrHigher = false;
    PackageInfo.setMockInitialValues(
      appName: 'GoKnights',
      packageName: 'goknights',
      version: '1.0',
      buildNumber: '1',
      buildSignature: '',
    );
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    shell(tester).bottomNavigationBar!.onTap!(3);
    await tester.pumpAndSettle();

    final scroll = find.descendant(
      of: find.byType(MyOptionsPage),
      matching: find.byType(CustomScrollView),
    );
    final spacer = tester.widget<CustomScrollView>(scroll).slivers.last
        as SliverToBoxAdapter;
    expect((spacer.child! as SizedBox).height, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unfolded portrait map search clears the system status area',
      (tester) async {
    PlatformInfo.debugIsIOSOverride = true;
    PlatformInfo.debugIOS26OrHigher = true;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(700, 1000);
    tester.view.padding = const FakeViewPadding(top: 60, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 60, bottom: 34);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    await tester.pumpWidget(app(topBarTop: 16));
    await tester.pumpAndSettle();
    shell(tester).bottomNavigationBar!.onTap!(2);
    await tester.pumpAndSettle();

    final searchBar = find.byType(FloatingSearchAppBar);
    expect(tester.getTopLeft(searchBar).dy, greaterThanOrEqualTo(60));
    await tester.tap(find.text('Search buildings...'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(searchBar).dy, greaterThanOrEqualTo(60));

    tester
        .widget<FloatingSearchBar>(find.byType(FloatingSearchBar))
        .controller!
        .close();
    tester.view.physicalSize = const Size(1000, 700);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(searchBar).dy, closeTo(22, 0.1));
  });

  testWidgets('app map search survives tab changes', (tester) async {
    PlatformInfo.debugIsIOSOverride = true;
    PlatformInfo.debugIOS26OrHigher = true;
    PackageInfo.setMockInitialValues(
      appName: 'GoKnights',
      packageName: 'goknights',
      version: '1.0',
      buildNumber: '1',
      buildSignature: '',
      installerStore: '',
    );
    final previousCounter = counter;
    counter = 1;
    addTearDown(() => counter = previousCounter);
    await tester.pumpWidget(MyApp());
    await tester.pumpAndSettle();

    shell(tester).bottomNavigationBar!.onTap!(2);
    await tester.pumpAndSettle();
    expect(find.text('Search buildings...'), findsOneWidget);
    await tester.tap(find.text('Search buildings...'));
    await tester.pumpAndSettle();
    expect(find.byType(flutter_material.TextField), findsOneWidget);

    shell(tester).bottomNavigationBar!.onTap!(0);
    await tester.pumpAndSettle();
    shell(tester).bottomNavigationBar!.onTap!(2);
    await tester.pumpAndSettle();
    expect(find.byType(flutter_material.TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
