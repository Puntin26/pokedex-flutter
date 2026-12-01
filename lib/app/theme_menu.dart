import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'theme_mode_controller.dart';

const themeMenuKey = Key('theme-menu');

class ThemeMenu extends ConsumerWidget {
  const ThemeMenu({super.key, this.iconColor});

  /// Color del icono (blanco sobre el encabezado del menu lateral).
  final Color? iconColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current =
        ref.watch(themeModeControllerProvider).value ?? ThemeMode.system;
    final options = [
      (ThemeMode.system, l10n.themeSystem),
      (ThemeMode.light, l10n.themeLight),
      (ThemeMode.dark, l10n.themeDark),
    ];
    return PopupMenuButton<ThemeMode>(
      key: themeMenuKey,
      iconColor: iconColor,
      tooltip: l10n.themeMenu,
      icon: Icon(Icons.brightness_6_outlined, semanticLabel: l10n.themeMenu),
      onSelected: ref.read(themeModeControllerProvider.notifier).select,
      itemBuilder: (_) => [
        for (final (mode, label) in options)
          CheckedPopupMenuItem<ThemeMode>(
            value: mode,
            checked: mode == current,
            child: Text(label),
          ),
      ],
    );
  }
}
