import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/connection_indicator.dart';
import 'package:pokedex/app/favorites_dependencies.dart';
import 'package:pokedex/app/home_app_bar.dart';
import 'package:pokedex/app/home_shell.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/favorites/data/local_favorites_repository.dart';
import 'package:pokedex/features/favorites/domain/favorite.dart';
import 'package:pokedex/features/favorites/domain/favorites_repository.dart';
import 'package:pokedex/features/pokemon/domain/catalog_query.dart';
import 'package:pokedex/features/favorites/presentation/favorite_button.dart';
import 'package:pokedex/features/favorites/presentation/favorites_page.dart';
import 'package:pokedex/features/pokemon/data/local_pokemon_repository.dart';
import 'package:pokedex/features/pokemon/presentation/pokemon_card.dart';
import 'package:pokedex/core/domain/sync_metadata.dart';

import 'support/home_navigation.dart';
import 'support/app_harness.dart';

class FailingFavorites extends LocalFavoritesRepository {
  FailingFavorites(super.database);
  bool fail = true;

  @override
  Stream<List<Favorite>> watchFavorites({
    CatalogQuery query = defaultFavoritesQuery,
  }) => fail
      ? Stream.error(StateError('lectura fallida'))
      : super.watchFavorites(query: query);
}

void main() {
  group('Repositorio de favoritos (3.2)', () {
    late AppDatabase database;
    late LocalFavoritesRepository favorites;

    setUp(() async {
      database = AppDatabase(NativeDatabase.memory());
      favorites = LocalFavoritesRepository(database);
      await LocalPokemonRepository(database).savePage(
        [samplePokemon(1, 'bulbasaur'), samplePokemon(4, 'charmander')],
        const SyncMetadata(
          resourceKey: 'pokemon_catalog',
          nextOffset: 2,
          totalCount: 2,
          isComplete: true,
        ),
      );
    });
    tearDown(() => database.close());

    test('toggle agrega y quita; dos toques seguidos se anulan', () async {
      expect(await favorites.toggleFavorite(1, DateTime.utc(2026)), isTrue);
      expect(await favorites.watchFavoriteIds().first, {1});
      expect(await favorites.toggleFavorite(1, DateTime.utc(2026)), isFalse);
      expect(await favorites.watchFavoriteIds().first, isEmpty);

      // Simultaneos: la transaccion los serializa, no quedan inconsistentes.
      final results = await Future.wait([
        favorites.toggleFavorite(4, DateTime.utc(2026)),
        favorites.toggleFavorite(4, DateTime.utc(2026)),
      ]);
      expect(results, [true, false]);
      expect(await favorites.watchFavoriteIds().first, isEmpty);
    });

    test('Guardar un favorito tarda menos de 150 ms (RF-FAV-04)', () async {
      // Calienta la conexion: la primera consulta abre la base.
      await favorites.watchFavoriteIds().first;
      final stopwatch = Stopwatch()..start();
      await favorites.toggleFavorite(1, DateTime.utc(2026));
      stopwatch.stop();
      expect(stopwatch.elapsedMilliseconds, lessThan(150));
    });
  });

  group('Navegacion y favoritos en la app (3.1-3.4)', () {
    late AppHarness app;

    setUp(() => app = AppHarness());
    tearDown(() => app.database.close());

    Future<void> openTab(WidgetTester tester, String label) async {
      await goToHomeTab(tester, label);
      await app.settle(tester);
    }

    // La tarjeta muestra el nombre con mayuscula inicial.
    Finder heartOf(String name) => find.descendant(
      of: find.ancestor(
        of: find.text(name[0].toUpperCase() + name.substring(1)),
        matching: find.byType(PokemonCard),
      ),
      matching: find.byType(FavoriteButton),
    );

    testWidgets('Menu lateral con 3 opciones e indicador siempre visible', (
      tester,
    ) async {
      await app.seed(tester, [samplePokemon(1, 'bulbasaur')]);
      await app.mount(tester);
      for (final label in ['Pokémon', 'Favoritos', 'Trivia']) {
        await openHomeMenu(tester);
        expect(drawerItem(label), findsOneWidget);
        await tester.tap(drawerItem(label));
        await tester.pumpAndSettle();
        await app.settle(tester);
        // El menu se cierra al elegir y el indicador sigue a la vista.
        expect(find.byType(HomeDrawer), findsNothing);
        expect(find.byType(ConnectionIndicator), findsOneWidget);
        // Arriba a la izquierda, bajo la barra, en todas (IND-01).
        final position = tester.getTopLeft(find.byType(ConnectionIndicator));
        expect(position.dx, lessThan(24), reason: label);
        expect(position.dy, lessThan(160), reason: label);
      }
    });

    testWidgets('Cada seccion tiene su barra con titulo y color propios', (
      tester,
    ) async {
      await app.mount(tester);
      for (final (label, tab) in [
        ('Favoritos', HomeTab.favorites),
        ('Trivia', HomeTab.trivia),
      ]) {
        await openTab(tester, label);
        final bar = find.ancestor(
          of: find.text(label).hitTestable(),
          matching: find.byType(HomeAppBar),
        );
        expect(bar, findsOneWidget, reason: label);
        final appBar = tester.widget<AppBar>(
          find.descendant(of: bar, matching: find.byType(AppBar)),
        );
        // El mismo color que su opcion en el menu lateral.
        expect(appBar.backgroundColor, homeTabColor(tab), reason: label);
      }
    });

    testWidgets('El menu marca la pantalla actual y cuenta los favoritos', (
      tester,
    ) async {
      await app.seed(tester, [samplePokemon(1, 'bulbasaur')]);
      await app.mount(tester);
      await openHomeMenu(tester);
      // Sin favoritos no hay contador; la opcion actual se anuncia elegida.
      expect(
        tester.getSemantics(drawerItem('Pokémon')),
        isSemantics(isSelected: true, isButton: true),
      );
      await closeHomeMenu(tester);

      await tester.tap(find.byTooltip('Agregar bulbasaur a favoritos'));
      await app.settle(tester);
      await openHomeMenu(tester);
      expect(
        find.descendant(of: find.byType(HomeDrawer), matching: find.text('1')),
        findsOneWidget,
      );
    });

    testWidgets('Atras desde otra pestana vuelve al catalogo', (tester) async {
      await app.mount(tester);
      await openTab(tester, 'Favoritos');
      expect(app.container!.read(homeTabProvider), HomeTab.favorites);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(app.container!.read(homeTabProvider), HomeTab.catalog);
    });

    testWidgets(
      'Favorito offline: corazon en el catalogo y pantalla dedicada',
      (tester) async {
        await app.seed(tester, [
          samplePokemon(1, 'bulbasaur'),
          samplePokemon(4, 'charmander'),
        ]);
        await app.mount(tester);
        expect(
          find.bySemanticsLabel('Agregar bulbasaur a favoritos'),
          findsOneWidget,
        );

        await tester.tap(heartOf('bulbasaur'));
        await tester.pumpAndSettle();
        await app.settle(tester);
        expect(
          find.bySemanticsLabel('Quitar bulbasaur de favoritos'),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.favorite), findsOneWidget);

        await openTab(tester, 'Favoritos');
        expect(find.text('Bulbasaur'), findsWidgets);
        expect(
          find.descendant(
            of: find.byType(FavoritesPageBody),
            matching: find.text('Charmander'),
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'Quitar desde Favoritos actualiza el catalogo y se puede deshacer',
      (tester) async {
        await app.seed(tester, [samplePokemon(1, 'bulbasaur')]);
        await tester.runAsync(
          () =>
              LocalFavoritesRepository(app.database)
                  .addFavorite(1, DateTime.utc(2026, 11, 20)),
        );
        await app.mount(tester);
        await openTab(tester, 'Favoritos');

        await tester.tap(
          find.descendant(
            of: find.byType(FavoritesPageBody),
            matching: find.byType(FavoriteButton),
          ),
        );
        await tester.pumpAndSettle();
        await app.settle(tester);
        expect(find.text('Aún no tienes favoritos.'), findsOneWidget);
        expect(find.text('bulbasaur quitado de favoritos'), findsOneWidget);

        await tester.tap(find.text('Deshacer'));
        await tester.pumpAndSettle();
        await app.settle(tester);
        final restored = await tester.runAsync(
          () => LocalFavoritesRepository(app.database).watchFavorites().first,
        );
        expect(restored!.single.createdAt, DateTime.utc(2026, 11, 20));

        // El catalogo refleja el estado sin recargar (RF-FAV-04).
        await openTab(tester, 'Pokémon');
        expect(
          find.bySemanticsLabel('Quitar bulbasaur de favoritos'),
          findsOneWidget,
        );
      },
    );

    testWidgets('Sin favoritos: estado vacio que lleva al catalogo (PA-15)', (
      tester,
    ) async {
      await app.mount(tester);
      await openTab(tester, 'Favoritos');
      expect(find.text('Aún no tienes favoritos.'), findsOneWidget);
      await tester.tap(find.text('Ir al catálogo'));
      await tester.pumpAndSettle();
      expect(app.container!.read(homeTabProvider), HomeTab.catalog);
    });

    testWidgets('Error al leer favoritos ofrece Reintentar', (tester) async {
      final failing = FailingFavorites(app.database);
      await app.mount(
        tester,
        overrides: [favoritesRepositoryProvider.overrideWithValue(failing)],
      );
      await openTab(tester, 'Favoritos');
      expect(find.text('No se pudieron leer los favoritos.'), findsOneWidget);
      failing.fail = false;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      await app.settle(tester);
      expect(find.text('Aún no tienes favoritos.'), findsOneWidget);
    });

    testWidgets('Los favoritos sobreviven a cerrar y abrir la app', (
      tester,
    ) async {
      await app.seed(tester, [samplePokemon(1, 'bulbasaur')]);
      await app.mount(tester);
      await tester.tap(heartOf('bulbasaur'));
      await tester.pumpAndSettle();
      await app.settle(tester);
      await tester.pumpWidget(const SizedBox());
      app.dispose();

      await app.mount(tester);
      await openTab(tester, 'Favoritos');
      expect(
        find.descendant(
          of: find.byType(FavoritesPageBody),
          matching: find.text('Bulbasaur'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Texto al 200 % en pantalla estrecha no desborda', (
      tester,
    ) async {
      await app.seed(tester, [samplePokemon(1, 'bulbasaur')]);
      await app.mount(tester, width: 360, textScale: 2);
      expect(tester.takeException(), isNull);
      await openTab(tester, 'Favoritos');
      expect(tester.takeException(), isNull);
    });

    // Durante la transicion del AnimatedSwitcher conviven el icono viejo y el nuevo.
    Finder heartIcons() =>
        find.descendant(of: heartOf('bulbasaur'), matching: find.byType(Icon));

    testWidgets('El corazon anima el cambio (RF-COM-03)', (tester) async {
      await app.seed(tester, [samplePokemon(1, 'bulbasaur')]);
      await app.mount(tester);
      await tester.tap(heartOf('bulbasaur'));
      await app.settle(tester);
      await tester.pump(const Duration(milliseconds: 100));
      expect(heartIcons(), findsNWidgets(2));
      await tester.pumpAndSettle();
      expect(heartIcons(), findsOneWidget);
    });

    testWidgets('Con animaciones reducidas el corazon cambia sin animar', (
      tester,
    ) async {
      await app.seed(tester, [samplePokemon(1, 'bulbasaur')]);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await app.mount(tester);
      await tester.tap(heartOf('bulbasaur'));
      await app.settle(tester);
      await tester.pump(const Duration(milliseconds: 100));
      expect(heartIcons(), findsOneWidget);
      expect(
        find.descendant(
          of: heartOf('bulbasaur'),
          matching: find.byIcon(Icons.favorite),
        ),
        findsOneWidget,
      );
    });
  });
}
