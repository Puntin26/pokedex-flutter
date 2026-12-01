import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/catalog_query.dart';

// Busqueda, filtros y orden de CatalogQuery en SQL; los usan el catalogo y
// los favoritos. Todo ocurre en SQLite, no en Dart (RNF-REN-02).

/// Aplica la busqueda y los filtros a un select que ya une pokemon, especie y
/// generacion.
void whereCatalogQuery(
  AppDatabase database,
  JoinedSelectStatement select,
  CatalogQuery query,
) {
  final pokemon = database.pokemonRecords;
  final links = database.pokemonTypeLinks;
  final species = database.pokemonSpecies;
  final search = query.normalizedSearch;
  if (search.isNotEmpty) {
    select.where(
      pokemon.name.like('%${_escapeLike(search)}%', escapeChar: r'\'),
    );
  }
  final typeId = query.typeId;
  if (typeId != null) {
    // EXISTS y no un where sobre el join: asi el Pokemon conserva sus dos tipos.
    final filter = database.alias(links, 'type_filter');
    select.where(
      existsQuery(
        database.select(filter)..where(
          (row) =>
              row.pokemonId.equalsExp(pokemon.id) & row.typeId.equals(typeId),
        ),
      ),
    );
  }
  final abilityId = query.abilityId;
  if (abilityId != null) {
    final filter = database.alias(database.pokemonAbilities, 'ability_filter');
    select.where(
      existsQuery(
        database.select(filter)..where(
          (row) =>
              row.pokemonId.equalsExp(pokemon.id) &
              row.abilityId.equals(abilityId),
        ),
      ),
    );
  }
  final generationId = query.generationId;
  if (generationId != null) {
    select.where(species.generationId.equals(generationId));
  }
}

/// Orden elegido mas un desempate estable. [favoritedAt] es la fecha en que se
/// marco como favorito, si la consulta la tiene.
List<OrderingTerm> catalogOrdering(
  AppDatabase database,
  CatalogQuery query, {
  Expression<DateTime>? favoritedAt,
}) {
  final pokemon = database.pokemonRecords;
  final links = database.pokemonTypeLinks;
  OrderingTerm by(Expression expression, {NullsOrder? nulls}) =>
      query.descending
      ? OrderingTerm.desc(expression, nulls: nulls)
      : OrderingTerm.asc(expression, nulls: nulls);
  return [
    switch (query.sort) {
      CatalogSort.number => by(pokemon.nationalNumber),
      // Solo los favoritos tienen fecha; en el catalogo vale como numero.
      CatalogSort.favoritedAt =>
        favoritedAt == null ? by(pokemon.nationalNumber) : by(favoritedAt),
      CatalogSort.name => by(pokemon.name),
      // Sin total (fila aun no sincronizada) siempre al final.
      CatalogSort.baseStatTotal => by(
        pokemon.baseStatTotal,
        nulls: NullsOrder.last,
      ),
    },
    // Desempate estable; slot mantiene el orden de tipos para el mapper.
    OrderingTerm.asc(pokemon.nationalNumber),
    OrderingTerm.asc(pokemon.id),
    OrderingTerm.asc(links.slot),
  ];
}

// El texto del usuario se busca literal: %, _ y \ no actuan como comodines.
String _escapeLike(String value) =>
    value.replaceAllMapped(RegExp(r'[\\%_]'), (match) => '\\${match[0]}');
