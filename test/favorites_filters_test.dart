import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/database/local_settings_repository.dart';
import 'package:pokedex/core/domain/sync_metadata.dart';
import 'package:pokedex/features/favorites/data/local_favorites_repository.dart';
import 'package:pokedex/features/favorites/domain/favorites_repository.dart';
import 'package:pokedex/features/favorites/presentation/favorites_page.dart';
import 'package:pokedex/features/favorites/presentation/favorites_providers.dart';
import 'package:pokedex/features/pokemon/data/local_pokemon_repository.dart';
import 'package:pokedex/features/pokemon/domain/catalog_query.dart';
import 'package:pokedex/features/pokemon/domain/pokemon.dart';
import 'package:pokedex/features/pokemon/presentation/catalog_filter_bar.dart';
import 'package:pokedex/features/pokemon/presentation/catalog_query_controller.dart';

import 'support/app_harness.dart';
import 'support/home_navigation.dart';

Pokemon typed(int id, String name, int typeId, String type) => Pokemon(
  id: id,
  nationalNumber: id,
  name: name,
  updatedAt: DateTime.utc(2026),
  types: [
    PokemonTypeSlot(
      type: PokemonType(id: typeId, name: type),
      slot: 1,
    ),
  ],
);

final team = [
  typed(1, 'bulbasaur', 12, 'grass'),
  typed(4, 'charmander', 10, 'fire'),
  typed(25, 'pikachu', 13, 'electric'),
];

const metadata = SyncMetadata(
  resourceKey: 'pokemon_catalog',
  nextOffset: 3,
  totalCount: 3,
  isComplete: true,
);

// Marcados en orden: bulbasaur primero, pikachu al final.
Future<void> favoriteAll(AppDatabase database) async {
  final favorites = LocalFavoritesRepository(database);
  for (final (index, pokemon) in team.indexed) {
    await favorites.addFavorite(pokemon.id, DateTime.utc(2026, 11, 1 + index));
  }
}

void main() {
  group('Consulta de favoritos en SQLite', () {
    late AppDatabase database;
    late LocalFavoritesRepository favorites;

    setUp(() async {
      database = AppDatabase(NativeDatabase.memory());
      favorites = LocalFavoritesRepository(database);
      await LocalPokemonRepository(database).savePage(team, metadata);
      await favoriteAll(database);
    });
    tearDown(() => database.close());

    Future<List<String>> names(CatalogQuery query) async => [
      for (final favorite in await favorites.watchFavorites(query: query).first)
        favorite.pokemon.name,
    ];

    test('Por defecto, del mas reciente al mas antiguo', () async {
      expect(
        [
          for (final favorite in await favorites.watchFavorites().first)
            favorite.pokemon.name,
        ],
        ['pikachu', 'charmander', 'bulbasaur'],
      );
    });

    test('Busca, filtra por tipo y ordena como el catalogo', () async {
      expect(await names(defaultFavoritesQuery.copyWith(search: 'char')), [
        'charmander',
      ]);
      expect(await names(defaultFavoritesQuery.copyWith(typeId: 13)), [
        'pikachu',
      ]);
      expect(await names(const CatalogQuery(sort: CatalogSort.name)), [
        'bulbasaur',
        'charmander',
        'pikachu',
      ]);
      expect(
        await names(defaultFavoritesQuery.copyWith(search: 'zzz')),
        isEmpty,
      );
    });

    test(
      'En el catalogo, "agregados recientemente" vale como numero',
      () async {
        final catalog = await LocalPokemonRepository(database)
            .watchCatalog(
              const CatalogQuery(
                sort: CatalogSort.favoritedAt,
                descending: true,
              ),
            )
            .first;
        expect(catalog.map((pokemon) => pokemon.id), [25, 4, 1]);
      },
    );
  });

  group('Pantalla de favoritos con buscador y filtros', () {
    late AppHarness app;

    setUp(() => app = AppHarness());
    tearDown(() => app.database.close());

    Future<void> openFavorites(WidgetTester tester) async {
      await app.seed(tester, team);
      await tester.runAsync(() => favoriteAll(app.database));
      await app.mount(tester);
      await goToHomeTab(tester, 'Favoritos');
      await app.settle(tester);
    }

    // Solo las tarjetas de la pantalla de favoritos.
    List<String> shown(WidgetTester tester) => [
      for (final name in ['Bulbasaur', 'Charmander', 'Pikachu'])
        if (find
            .descendant(
              of: find.byType(FavoritesPageBody),
              matching: find.text(name),
            )
            .evaluate()
            .isNotEmpty)
          name,
    ];

    Finder visible(Key key) => find.byKey(key).hitTestable();

    testWidgets('Busca solo en favoritos, sin tocar el catalogo', (
      tester,
    ) async {
      await openFavorites(tester);
      expect(shown(tester), hasLength(3));
      expect(find.text('Busca entre tus favoritos'), findsOneWidget);

      await tester.enterText(visible(catalogSearchFieldKey), 'pika');
      await tester.pump(searchDebounce);
      await app.settle(tester);
      expect(shown(tester), ['Pikachu']);
      // El catalogo conserva su propia consulta.
      expect(app.container!.read(catalogQueryProvider).value!.search, isEmpty);
      // Y la de favoritos se guarda aparte (RF-FIL-04).
      final saved = await tester.runAsync(
        () =>
            LocalSettingsRepository(app.database)
                .read(favoritesQuerySettingKey),
      );
      expect(CatalogQuery.decode(saved).search, 'pika');
    });

    testWidgets('Filtra por tipo desde la barra y ofrece limpiar filtros', (
      tester,
    ) async {
      await openFavorites(tester);

      await tester.tap(visible(catalogFiltersButtonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Fuego'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();
      await app.settle(tester);
      expect(shown(tester), ['Charmander']);
      expect(find.bySemanticsLabel('Filtros (activo)'), findsOneWidget);

      await tester.enterText(visible(catalogSearchFieldKey), 'zzz');
      await tester.pump(searchDebounce);
      await app.settle(tester);
      expect(
        find.text('Ningún favorito coincide con la búsqueda o los filtros.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Limpiar filtros'));
      await tester.pump();
      await app.settle(tester);
      expect(shown(tester), hasLength(3));
    });

    testWidgets('Ordena por "Agregados recientemente" o por nombre', (
      tester,
    ) async {
      await openFavorites(tester);
      double top(String name) => tester
          .getTopLeft(
            find.descendant(
              of: find.byType(FavoritesPageBody),
              matching: find.text(name),
            ),
          )
          .dy;
      // Por defecto, el ultimo agregado arriba.
      expect(top('Pikachu'), lessThan(top('Bulbasaur')));

      await tester.tap(visible(catalogSortButtonKey));
      await tester.pumpAndSettle();
      expect(find.text('Agregados recientemente'), findsOneWidget);
      await tester.tap(find.text('Nombre'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();
      await app.settle(tester);
      expect(top('Bulbasaur'), lessThan(top('Pikachu')));
    });

    testWidgets('Sin favoritos no aparecen buscador ni filtros', (
      tester,
    ) async {
      await app.mount(tester);
      await goToHomeTab(tester, 'Favoritos');
      await app.settle(tester);
      expect(visible(catalogFiltersButtonKey), findsNothing);
      expect(find.text('Busca entre tus favoritos'), findsNothing);
    });
  });
}
