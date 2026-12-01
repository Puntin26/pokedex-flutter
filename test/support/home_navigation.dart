import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/home_shell.dart';

/// Opcion del menu lateral con ese texto.
Finder drawerItem(String label) => find.descendant(
  of: find.byType(NavigationDrawer),
  matching: find.text(label),
);

/// Abre el menu lateral con el boton de la pantalla visible.
Future<void> openHomeMenu(WidgetTester tester) async {
  await tester.tap(find.byKey(homeMenuButtonKey).hitTestable().first);
  await tester.pumpAndSettle();
}

/// Va a otra pantalla principal desde el menu lateral.
Future<void> goToHomeTab(WidgetTester tester, String label) async {
  await openHomeMenu(tester);
  await tester.tap(drawerItem(label));
  await tester.pumpAndSettle();
}

/// Cierra el menu lateral sin elegir nada.
Future<void> closeHomeMenu(WidgetTester tester) async {
  tester
      .state<ScaffoldState>(
        find.ancestor(
          of: find.byType(NavigationDrawer),
          matching: find.byType(Scaffold),
        ),
      )
      .closeDrawer();
  await tester.pumpAndSettle();
}
