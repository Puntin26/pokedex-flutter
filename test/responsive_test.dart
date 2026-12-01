import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/features/pokemon/presentation/pokemon_card.dart';
import 'package:pokedex/features/pokemon/presentation/responsive.dart';

import 'support/app_harness.dart';

void main() {
  test('Columnas segun el ancho: 1 en telefono, hasta 4', () {
    expect(cardColumnsFor(360), 1);
    expect(cardColumnsFor(719), 1);
    expect(cardColumnsFor(720), 2);
    expect(cardColumnsFor(1100), 3);
    expect(cardColumnsFor(4000), maxCardColumns);
  });

  group('Catalogo responsivo (RF-CAT-06)', () {
    late AppHarness app;

    setUp(() => app = AppHarness());
    tearDown(() => app.database.close());

    Future<void> seed(WidgetTester tester, int count) => app.seed(tester, [
      for (var id = 1; id <= count; id++) samplePokemon(id, 'pokemon-$id'),
    ]);

    Rect cardRect(WidgetTester tester, String name) => tester.getRect(
      find.ancestor(
        of: find.text(name.replaceFirst('pokemon-', 'Pokemon ')),
        matching: find.byType(PokemonCard),
      ),
    );

    testWidgets('En telefono una tarjeta por fila a todo el ancho', (
      tester,
    ) async {
      await seed(tester, 3);
      await app.mount(tester, width: 400);

      final first = cardRect(tester, 'pokemon-1');
      final second = cardRect(tester, 'pokemon-2');
      expect(second.top, greaterThan(first.bottom - 1));
      expect(first.width, greaterThan(370));
    });

    testWidgets('En tablet varias columnas en la misma fila', (tester) async {
      await seed(tester, 7);
      await app.mount(tester, width: 1200);

      final first = cardRect(tester, 'pokemon-1');
      final third = cardRect(tester, 'pokemon-3');
      final fourth = cardRect(tester, 'pokemon-4');
      expect(third.top, first.top);
      expect(third.left, greaterThan(first.right - 1));
      // 3 columnas: la cuarta tarjeta abre la segunda fila.
      expect(fourth.top, greaterThan(first.top));
      expect(fourth.left, first.left);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Las filas se construyen bajo demanda (RNF-REN-01)', (
      tester,
    ) async {
      await seed(tester, 300);
      await app.mount(tester, width: 1200);

      expect(find.text('Pokemon 1'), findsOneWidget);
      expect(find.text('Pokemon 300'), findsNothing);
      expect(find.byType(PokemonCard).evaluate().length, lessThan(100));
    });

    testWidgets('Tablet con texto al 200 %: las filas crecen sin desbordes', (
      tester,
    ) async {
      await seed(tester, 6);
      await app.mount(tester, width: 900, height: 1200, textScale: 2);

      expect(tester.takeException(), isNull);
      expect(
        cardRect(tester, 'pokemon-2').top,
        cardRect(tester, 'pokemon-1').top,
      );
    });

    testWidgets('El detalle no se estira en pantallas anchas', (tester) async {
      await seed(tester, 1);
      await app.mount(tester, width: 1400);
      await tester.tap(find.text('Pokemon 1'));
      await tester.pumpAndSettle();
      await app.settle(tester);

      final content = tester.getSize(find.byType(CustomScrollView));
      expect(content.width, lessThanOrEqualTo(840));
    });
  });
}
