import 'package:cupertino_ui/cupertino_ui.dart'
    hide GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_i18n/flutter_i18n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goknights/chatknights.dart';
import 'package:material_ui/material_ui.dart' as material_ui;

void main() {
  testWidgets('chat welcome state fits a narrow screen', (tester) async {
    dotenv.loadFromString(isOptional: true);
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      Theme(
        data: ThemeData.light(),
        child: CupertinoApp(
          localizationsDelegates: [
            FlutterI18nDelegate(
              translationLoader: FileTranslationLoader(
                fallbackFile: 'en',
                basePath: 'assets/flutter_i18n',
              ),
            ),
            material_ui.GlobalMaterialLocalizations.delegate,
            material_ui.GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en', 'US')],
          builder: FlutterI18n.rootAppBuilder(),
          home: const MyChatPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
        find.text('I am an AI chatbot at CUNY Queens College that answers '
            'questions about academic resources, student life, and more.'),
        findsOneWidget);
  });
}
