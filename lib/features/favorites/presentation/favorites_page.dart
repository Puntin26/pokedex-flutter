import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/home_app_bar.dart';
import '../../../app/home_shell.dart';
import '../../../l10n/l10n.dart';
import '../../pokemon/presentation/pokemon_card.dart';
import '../../pokemon/presentation/pokemon_detail_page.dart';
import '../../pokemon/presentation/responsive.dart';
import '../domain/favorite.dart';
import 'favorite_button.dart';
import 'favorites_providers.dart';

/// Pantalla dedicada de favoritos (RF-FAV-02); todo sale de SQLite (RF-FAV-03).
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HomeAppBar(
        tab: HomeTab.favorites,
        title: context.l10n.navFavorites,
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
    return switch (ref.watch(favoritesProvider)) {
      AsyncData(:final value) when value.isEmpty => const _EmptyFavorites(),
      AsyncData(:final value) => ResponsiveCardList(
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
      AsyncError() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.favoritesReadError),
            TextButton(
              onPressed: () => ref.invalidate(favoritesProvider),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
      _ => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(l10n.favoritesLoading),
          ],
        ),
      ),
    };
  }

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
