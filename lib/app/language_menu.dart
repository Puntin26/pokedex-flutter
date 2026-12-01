import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'locale_controller.dart';

const languageMenuKey = Key('language-menu');

/// Cambia el idioma sin salir de la app (util para la demostracion en vivo).
class LanguageMenu extends ConsumerWidget {
  const LanguageMenu({super.key, this.iconColor});

  /// Color del icono (blanco sobre el encabezado del menu lateral).
  final Color? iconColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Un valor null cerraria el menu como cancelado; "system" es explicito.
    final current =
        ref.watch(localeControllerProvider).value?.languageCode ?? 'system';
    final options = [
      ('system', l10n.languageSystem),
      ('es', l10n.languageSpanish),
      ('en', l10n.languageEnglish),
    ];
    return PopupMenuButton<String>(
      key: languageMenuKey,
      iconColor: iconColor,
      tooltip: l10n.languageMenu,
      icon: Icon(Icons.translate, semanticLabel: l10n.languageMenu),
      onSelected: (code) => ref
          .read(localeControllerProvider.notifier)
          .select(code == 'system' ? null : Locale(code)),
      itemBuilder: (_) => [
        for (final (code, label) in options)
          CheckedPopupMenuItem<String>(
            value: code,
            checked: code == current,
            child: Text(label),
          ),
      ],
    );
  }
}
