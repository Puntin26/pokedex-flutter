import '../../pokemon/domain/catalog_query.dart';
import 'favorite.dart';

/// Favoritos sin filtros, del mas reciente al mas antiguo.
const defaultFavoritesQuery = CatalogQuery(
  sort: CatalogSort.favoritedAt,
  descending: true,
);

abstract interface class FavoritesRepository {
  /// Busqueda, filtros y orden como en el catalogo, resueltos en SQLite.
  Stream<List<Favorite>> watchFavorites({
    CatalogQuery query = defaultFavoritesQuery,
  });

  /// Solo los IDs: consulta liviana para pintar el corazon de cada tarjeta.
  Stream<Set<int>> watchFavoriteIds();
  Future<void> addFavorite(int pokemonId, DateTime createdAt);
  Future<void> removeFavorite(int pokemonId);

  /// Agrega o quita de forma atomica y devuelve si quedo como favorito.
  Future<bool> toggleFavorite(int pokemonId, DateTime createdAt);
}
