import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/clock_provider.dart';
import '../../../app/favorites_dependencies.dart';
import '../../pokemon/presentation/catalog_query_controller.dart';
import '../domain/favorite.dart';
import '../domain/favorites_repository.dart';

final favoritesProvider = StreamProvider<List<Favorite>>(
  (ref) => ref.watch(favoritesRepositoryProvider).watchFavorites(),
  retry: (retryCount, error) => null,
);

const favoritesQuerySettingKey = 'favorites.query';

/// Busqueda, filtros y orden de Favoritos: propios, no los del catalogo, y
/// guardados entre sesiones como los del catalogo (RF-FIL-04).
final favoritesQueryProvider = CatalogQueryProvider(
  () => CatalogQueryController(
    favoritesQuerySettingKey,
    initial: defaultFavoritesQuery,
  ),
);

/// Favoritos con la consulta aplicada en SQLite. [favoritesProvider] sigue
/// siendo la lista completa (contador del menu, "aun no hay favoritos").
final filteredFavoritesProvider = StreamProvider<List<Favorite>>((ref) async* {
  final query = await ref.watch(favoritesQueryProvider.future);
  yield* ref.watch(favoritesRepositoryProvider).watchFavorites(query: query);
}, retry: (retryCount, error) => null);

final favoriteIdsProvider = StreamProvider<Set<int>>(
  (ref) => ref.watch(favoritesRepositoryProvider).watchFavoriteIds(),
);

/// Reactivo por Pokemon: catalogo, favoritos y detalle se actualizan solos
/// cuando cambia SQLite (RF-FAV-04).
final isFavoriteProvider = Provider.family<bool, int>(
  (ref, pokemonId) =>
      ref.watch(favoriteIdsProvider).value?.contains(pokemonId) ?? false,
);

final favoritesControllerProvider = Provider<FavoritesController>(
  FavoritesController.new,
);

class FavoritesController {
  FavoritesController(this._ref);

  final Ref _ref;

  /// Devuelve si quedo como favorito. Mide cuanto tarda en persistir: en el
  /// dispositivo de demo debe ser menos de 150 ms (RF-FAV-04).
  Future<bool> toggle(int pokemonId) async {
    final stopwatch = Stopwatch()..start();
    final isFavorite = await _ref
        .read(favoritesRepositoryProvider)
        .toggleFavorite(pokemonId, _ref.read(clockProvider)().toUtc());
    debugPrint(
      '[favoritos] #$pokemonId ${isFavorite ? 'agregado' : 'quitado'} '
      'en ${stopwatch.elapsedMilliseconds} ms',
    );
    return isFavorite;
  }

  /// Deshacer: vuelve a agregarlo con su fecha original para conservar el orden.
  Future<void> restore(Favorite favorite) => _ref
      .read(favoritesRepositoryProvider)
      .addFavorite(favorite.pokemon.id, favorite.createdAt);
}
