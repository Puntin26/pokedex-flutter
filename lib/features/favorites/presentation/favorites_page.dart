import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/home_app_bar.dart';
import '../../../app/home_shell.dart';
import '../../../l10n/l10n.dart';
import '../../pokemon/domain/catalog_query.dart';
import '../../pokemon/presentation/catalog_filter_bar.dart';
import '../../pokemon/presentation/pokemon_card.dart';
import '../../pokemon/presentation/pokemon_detail_page.dart';
import '../../pokemon/presentation/responsive.dart';
import '../domain/favorite.dart';
import 'favorite_button.dart';
import 'favorites_providers.dart';

/// Pantalla dedicada de favoritos (RF-FAV-02); todo sale de SQLite (RF-FAV-03).
/// Tiene el mismo buscador, filtros y orden que el catalogo, con su propia
/// consulta: filtrar aqui no cambia el catalogo.
class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Sin favoritos no hay nada que filtrar: los iconos no aparecen.
    final hasFavorites =
        ref.watch(favoritesProvider).value?.isNotEmpty ?? false;
    return Scaffold(
      appBar: HomeAppBar(
        tab: HomeTab.favorites,
        title: context.l10n.navFavorites,
        actions: [
          if (hasFavorites)
            CatalogActions(
              queryProvider: favoritesQueryProvider,
              sorts: const [CatalogSort.favoritedAt, ...catalogSorts],
              iconColor: const Color(0xFFFFFFFF),
            ),
        ],
      ),
      body: const SafeArea(child: FavoritesPageBody()),
    );
  }
}

class FavoritesPageBody extends ConsumerWidget {
  const FavoritesPageBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    void retry() {
      ref.invalidate(favoritesProvider);
      ref.invalidate(filteredFavoritesProvider);
    }

    return switch (ref.watch(favoritesProvider)) {
      AsyncData(:final value) when value.isEmpty => const _EmptyFavorites(),
      AsyncData() => _filteredList(context, ref, retry),
      AsyncError() => _readError(l10n, retry),
      _ => _loading(l10n),
    };
  }

  Widget _filteredList(
    BuildContext context,
    WidgetRef ref,
    VoidCallback retry,
  ) {
    final l10n = context.l10n;
    // El buscador va arriba de la lista y se desplaza con ella.
    final header = Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: ref.watch(favoritesQueryProvider).hasValue
          ? CatalogSearchField(
              queryProvider: favoritesQueryProvider,
              hint: l10n.favoritesSearchHint,
            )
          : const SizedBox.shrink(),
    );
    Widget withHeader(Widget state) => ListView(
      padding: const EdgeInsets.all(8),
      children: [
        header,
        Padding(padding: const EdgeInsets.all(24), child: state),
      ],
    );
    return switch (ref.watch(filteredFavoritesProvider)) {
      // Hay favoritos, pero ninguno pasa los filtros.
      AsyncData(:final value) when value.isEmpty => withHeader(
        Column(
          children: [
            Text(l10n.favoritesNoResults, textAlign: TextAlign.center),
            TextButton(
              onPressed: () =>
                  ref.read(favoritesQueryProvider.notifier).clearFilters(),
              child: Text(l10n.clearFilters),
            ),
          ],
        ),
      ),
      AsyncData(:final value) => ResponsiveCardList(
        header: header,
        itemCount: value.length,
        itemBuilder: (_, index) {
          final favorite = value[index];
          final heroTag = 'favorite-${favorite.pokemon.id}';
          return PokemonCard(
            key: ValueKey(favorite.pokemon.id),
            pokemon: favorite.pokemon,
            heroTag: heroTag,
            onTap: () => Navigator.of(context).push(
              pokemonDetailRoute(
                favorite.pokemon.id,
                heroTag: heroTag,
                action: (pokemon) => FavoriteButton(pokemon: pokemon),
              ),
            ),
            trailing: FavoriteButton(
              pokemon: favorite.pokemon,
              onRemoved: () => _offerUndo(context, ref, favorite),
            ),
          );
        },
      ),
      AsyncError() => withHeader(_readError(l10n, retry)),
      _ => withHeader(_loading(l10n)),
    };
  }

  Widget _readError(AppLocalizations l10n, VoidCallback retry) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.favoritesReadError),
        TextButton(onPressed: retry, child: Text(l10n.retry)),
      ],
    ),
  );

  Widget _loading(AppLocalizations l10n) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        Text(l10n.favoritesLoading),
      ],
    ),
  );

  // La tarjeta desaparece al quitarla; "Deshacer" evita perderla por un toque.
  void _offerUndo(BuildContext context, WidgetRef ref, Favorite favorite) {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.favoriteRemoved(favorite.pokemon.name)),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () =>
              ref.read(favoritesControllerProvider).restore(favorite),
        ),
      ),
    );
  }
}

class _EmptyFavorites extends ConsumerWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.favorite_border, size: 48),
            const SizedBox(height: 12),
            Text(l10n.favoritesEmpty, textAlign: TextAlign.center),
            Text(l10n.favoritesEmptyHint, textAlign: TextAlign.center),
            TextButton(
              onPressed: () =>
                  ref.read(homeTabProvider.notifier).select(HomeTab.catalog),
              child: Text(l10n.goToCatalog),
            ),
          ],
        ),
      ),
    );
  }
}
