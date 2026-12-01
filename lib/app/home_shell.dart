import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/favorites/presentation/favorite_button.dart';
import '../features/favorites/presentation/favorites_page.dart';
import '../features/pokemon/presentation/pokemon_page.dart';
import '../features/trivia/presentation/trivia_page.dart';
import '../l10n/l10n.dart';
import 'language_menu.dart';
import 'theme_menu.dart';

enum HomeTab { catalog, favorites, trivia }

class HomeTabController extends Notifier<HomeTab> {
  @override
  HomeTab build() => HomeTab.catalog;

  void select(HomeTab tab) => state = tab;
}

final homeTabProvider = NotifierProvider<HomeTabController, HomeTab>(
  HomeTabController.new,
);

/// Da a cada pantalla la forma de abrir el menu lateral: cada una tiene su
/// propio Scaffold, y el menu vive en el de HomeShell.
class HomeMenuScope extends InheritedWidget {
  const HomeMenuScope({super.key, required this.open, required super.child});

  final VoidCallback open;

  static HomeMenuScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HomeMenuScope>();

  @override
  bool updateShouldNotify(HomeMenuScope oldWidget) => false;
}

const homeMenuButtonKey = Key('home-menu');

/// Boton hamburguesa que abre el menu lateral desde cualquier pantalla principal.
class HomeMenuButton extends StatelessWidget {
  const HomeMenuButton({super.key = homeMenuButtonKey});

  @override
  Widget build(BuildContext context) {
    final label = MaterialLocalizations.of(context).openAppDrawerTooltip;
    return IconButton(
      tooltip: label,
      icon: Icon(Icons.menu, semanticLabel: label),
      onPressed: HomeMenuScope.maybeOf(context)?.open,
    );
  }
}

/// Pantallas principales con menu lateral. IndexedStack conserva el estado
/// de cada una (scroll, busqueda) al cambiar. El indicador de conexion vive
/// fuera, en PokedexApp, y se ve en todas (IND-01).
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(homeTabProvider);
    final tabs = ref.read(homeTabProvider.notifier);
    return PopScope(
      // "Atras" desde Favoritos o Trivia vuelve al catalogo antes de salir.
      canPop: tab == HomeTab.catalog,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) tabs.select(HomeTab.catalog);
      },
      child: Scaffold(
        drawer: HomeDrawer(selected: tab, onSelected: tabs.select),
        // Builder: su contexto ya esta debajo de este Scaffold.
        body: Builder(
          builder: (context) => HomeMenuScope(
            open: Scaffold.of(context).openDrawer,
            child: IndexedStack(
              index: tab.index,
              children: [
                // Aqui se compone el corazon en el catalogo: asi la feature pokemon
                // no depende de favorites (que ya depende de pokemon).
                PokemonPage(
                  cardTrailing: (pokemon) => FavoriteButton(pokemon: pokemon),
                ),
                const FavoritesPage(),
                const TriviaPage(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Menu lateral: titulo con tema e idioma, y las 3 pantallas principales.
class HomeDrawer extends StatelessWidget {
  const HomeDrawer({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final HomeTab selected;
  final ValueChanged<HomeTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return NavigationDrawer(
      selectedIndex: selected.index,
      onDestinationSelected: (index) {
        onSelected(HomeTab.values[index]);
        Scaffold.of(context).closeDrawer();
      },
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 24, 16, 16),
          child: Row(
            children: [
              const Icon(Icons.catching_pokemon, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.appTitle,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              // Arriba: sus menus emergentes tienen espacio para abrirse.
              const ThemeMenu(),
              const LanguageMenu(),
            ],
          ),
        ),
        NavigationDrawerDestination(
          icon: const Icon(Icons.catching_pokemon_outlined),
          selectedIcon: const Icon(Icons.catching_pokemon),
          label: Flexible(child: Text(l10n.navCatalog)),
        ),
        NavigationDrawerDestination(
          icon: const Icon(Icons.favorite_border),
          selectedIcon: const Icon(Icons.favorite),
          label: Flexible(child: Text(l10n.navFavorites)),
        ),
        NavigationDrawerDestination(
          icon: const Icon(Icons.quiz_outlined),
          selectedIcon: const Icon(Icons.quiz),
          label: Flexible(child: Text(l10n.navTrivia)),
        ),
      ],
    );
  }
}
