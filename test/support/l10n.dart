import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/l10n/l10n.dart';

export 'package:pokedex/l10n/l10n.dart'
    show AppLocalizations, appLocalizationsDelegates;

/// El dispositivo de prueba es en_US; las pruebas comparan textos en espanol.
void useLocale(WidgetTester tester, [Locale locale = const Locale('es')]) {
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

/// MaterialApp minima con los textos de la app en [locale].
Widget localizedApp(Widget home, {Locale locale = const Locale('es')}) =>
    MaterialApp(
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );
