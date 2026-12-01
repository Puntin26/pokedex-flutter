import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../features/pokemon/presentation/pokeball_pattern.dart';
import 'connection_indicator.dart';
import 'home_shell.dart';
import 'theme.dart';

const _white = Color(0xFFFFFFFF);

/// Color de cada seccion; el mismo en su barra y en el menu lateral.
/// Oscurecido para que el texto blanco cumpla AA.
Color homeTabColor(HomeTab tab) => switch (tab) {
  HomeTab.catalog => immersiveTypeColor(null),
  HomeTab.favorites => immersiveTypeColor('fairy'),
  HomeTab.trivia => immersiveTypeColor('dragon'),
};

IconData homeTabIcon(HomeTab tab) => switch (tab) {
  HomeTab.catalog => Icons.catching_pokemon,
  HomeTab.favorites => Icons.favorite,
  HomeTab.trivia => Icons.quiz,
};

/// Barra superior de una seccion: degradado de su color, Pokebola tenue,
/// icono y titulo en negrita, con esquinas inferiores redondeadas.
class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({
    super.key,
    required this.tab,
    required this.title,
    this.actions = const [],
  });

  final HomeTab tab;
  final String title;

  /// Botones a la derecha (en blanco sobre el color).
  final List<Widget> actions;

  static const _height = 68.0;
  static const _indicator = ConnectionIndicatorBar(onColor: true);

  @override
  Size get preferredSize =>
      Size.fromHeight(_height + _indicator.preferredSize.height);

  @override
  Widget build(BuildContext context) {
    final color = homeTabColor(tab);
    // El segundo tono es mas oscuro: el contraste solo mejora.
    final hsl = HSLColor.fromColor(color);
    final deeper = hsl
        .withLightness((hsl.lightness - 0.08).clamp(0.0, 1.0))
        .toColor();
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
    );
    return AppBar(
      toolbarHeight: _height,
      leading: const HomeMenuButton(),
      backgroundColor: color,
      foregroundColor: _white,
      surfaceTintColor: const Color(0x00000000),
      // Iconos claros en la barra de estado sobre el color.
      systemOverlayStyle: SystemUiOverlayStyle.light,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      flexibleSpace: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, deeper],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -28,
              top: -36,
              child: PokeballSilhouette(
                size: 140,
                color: _white.withValues(alpha: 0.13),
              ),
            ),
            Positioned(
              right: 110,
              bottom: 10,
              child: DotPattern(
                color: _white.withValues(alpha: 0.16),
                columns: 5,
                rows: 2,
                spacing: 8,
              ),
            ),
          ],
        ),
      ),
      actions: actions,
      // Indicador de conexion dentro de la barra de color (IND-01).
      bottom: _indicator,
      titleSpacing: 4,
      title: Row(
        children: [
          ExcludeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(homeTabIcon(tab), color: _white, size: 22),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
                shadows: [
                  Shadow(
                    color: Color(0x40000000),
                    offset: Offset(0, 2),
                    blurRadius: 4,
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
