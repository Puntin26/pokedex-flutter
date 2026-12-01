import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/favorites/presentation/favorite_button.dart';
import '../features/favorites/presentation/favorites_page.dart';
import '../features/favorites/presentation/favorites_providers.dart';
import '../features/pokemon/presentation/pokeball_pattern.dart';
import '../features/pokemon/presentation/pokemon_page.dart';
import '../features/trivia/presentation/trivia_page.dart';
import '../l10n/l10n.dart';
import 'home_app_bar.dart';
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

/// Menu lateral con la estetica de la app: encabezado rojo Pokedex con la
/// silueta de Pokebola, y cada pantalla como una tarjeta con su icono de color.
class HomeDrawer extends ConsumerWidget {
  const HomeDrawer({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final HomeTab selected;
  final ValueChanged<HomeTab> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final favorites = ref.watch(favoritesProvider).value?.length;
    void open(HomeTab tab) {
      onSelected(tab);
      Scaffold.of(context).closeDrawer();
    }

    return Drawer(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      // Todo se desplaza: con texto grande en pantallas bajas el encabezado
      // no cabe fijo. El pie queda abajo cuando sobra espacio.
      child: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: _DrawerHeader()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
            sliver: SliverList.list(
              children: [
                _DrawerItem(
                  icon: homeTabIcon(HomeTab.catalog),
                  color: homeTabColor(HomeTab.catalog),
                  label: l10n.navCatalog,
                  hint: l10n.drawerCatalogHint,
                  selected: selected == HomeTab.catalog,
                  onTap: () => open(HomeTab.catalog),
                ),
                _DrawerItem(
                  icon: homeTabIcon(HomeTab.favorites),
                  color: homeTabColor(HomeTab.favorites),
                  label: l10n.navFavorites,
                  hint: l10n.drawerFavoritesHint,
                  count: favorites == null || favorites == 0 ? null : favorites,
                  selected: selected == HomeTab.favorites,
                  onTap: () => open(HomeTab.favorites),
                ),
                _DrawerItem(
                  icon: homeTabIcon(HomeTab.trivia),
                  color: homeTabColor(HomeTab.trivia),
                  label: l10n.navTrivia,
                  hint: l10n.drawerTriviaHint,
                  selected: selected == HomeTab.trivia,
                  onTap: () => open(HomeTab.trivia),
                ),
              ],
            ),
          ),
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: _DrawerFooter(),
            ),
          ),
        ],
      ),
    );
  }
}

const _white = Color(0xFFFFFFFF);

/// Rojo Pokedex con Pokebola y puntos; tema e idioma arriba, donde sus menus
/// emergentes tienen espacio para abrirse.
class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return ColoredBox(
      color: homeTabColor(HomeTab.catalog),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            bottom: -50,
            child: PokeballSilhouette(
              size: 190,
              color: _white.withValues(alpha: 0.14),
            ),
          ),
          Positioned(
            left: 20,
            bottom: 14,
            child: DotPattern(color: _white.withValues(alpha: 0.18), rows: 2),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          color: _white,
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(
                            Icons.catching_pokemon,
                            size: 28,
                            color: Color(0xFFB71C1C),
                          ),
                        ),
                      ),
                      const Spacer(),
                      const ThemeMenu(iconColor: _white),
                      const LanguageMenu(iconColor: _white),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.appTitle,
                    style: text.headlineMedium?.copyWith(
                      color: _white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.drawerSubtitle,
                    style: text.bodyMedium?.copyWith(
                      color: _white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opcion del menu: icono en un circulo de color, nombre, una pista corta y,
/// si hay, un contador. La elegida se tine y lleva una barra a la izquierda
/// (no solo color: tambien Semantics "seleccionado").
class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.color,
    required this.label,
    required this.hint,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String hint;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final count = this.count;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected
              ? color.withValues(alpha: 0.12)
              : const Color(0x00000000),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 4,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected ? color : const Color(0x00000000),
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(4),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 12, 12, 12),
                    child: Row(
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Icon(icon, color: _white, size: 22),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                label,
                                style: text.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                hint,
                                style: text.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (count != null)
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 2,
                              ),
                              child: Text(
                                '$count',
                                style: text.labelLarge?.copyWith(
                                  color: _white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Fuente de los datos y recordatorio de que funciona offline.
class _DrawerFooter extends StatelessWidget {
  const _DrawerFooter();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: Row(
          children: [
            Icon(Icons.cloud_done_outlined, size: 18, color: scheme.outline),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.l10n.drawerFooter,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
