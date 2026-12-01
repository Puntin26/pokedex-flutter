import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/connectivity/connection_monitor.dart';
import '../core/domain/sync_activity.dart';
import '../l10n/l10n.dart';
import 'api_outage_simulation.dart';
import 'clock_provider.dart';
import 'connection_indicator_state.dart';

const _white = Color(0xFFFFFFFF);

/// Lo que dice el indicador, igual en el chip, su hoja y el lector de pantalla.
class _IndicatorTexts {
  _IndicatorTexts(WidgetRef ref, AppLocalizations l10n) {
    final state = ref.watch(connectionIndicatorStateProvider);
    final now = ref.watch(clockProvider)();
    final (statusLabel, statusIcon) = switch (state.status) {
      ConnectionStatus.checking => (l10n.statusChecking, Icons.wifi_find),
      ConnectionStatus.online => (l10n.statusOnline, Icons.cloud_done_outlined),
      ConnectionStatus.offline => (l10n.statusOffline, Icons.wifi_off),
      ConnectionStatus.serviceUnavailable => (
        l10n.statusServiceUnavailable,
        Icons.cloud_off_outlined,
      ),
    };
    label = statusLabel;
    icon = statusIcon;
    activity = switch (state.activity) {
      SyncActivity.syncing => (l10n.activitySyncing, Icons.sync),
      SyncActivity.waitingRetry => (l10n.activityRetrying, Icons.schedule),
      SyncActivity.idle || SyncActivity.failed => null,
    };
    final updatedAt = state.updatedAt;
    time = updatedAt == null ? null : formatUpdatedAt(updatedAt, now);
    isStale = state.isStale;
    detail = updatedAt == null
        ? l10n.noStoredData
        : [
            state.origin == DataOrigin.remote
                ? l10n.dataRemote
                : l10n.dataLocal,
            l10n.updatedAt(time!),
            if (state.isStale) l10n.staleData,
          ].join(' · ');
    simulation = ref.watch(apiOutageSimulationProvider)
        ? l10n.outageSimulation
        : null;
  }

  late final String label;
  late final IconData icon;
  late final (String, IconData)? activity;
  late final String? time;
  late final bool isStale;
  late final String detail;
  late final String? simulation;

  String get semantics =>
      [label, ?activity?.$1, detail, ?simulation].join('. ');
}

/// Indicador global (IND-01..07) como chip compacto: icono, estado y la hora
/// de los datos (o la actividad de sync). Al tocarlo, una hoja muestra la
/// procedencia y la vigencia completas. Va siempre bajo la barra superior,
/// a la izquierda, en todas las pantallas. [onColor]: sobre una barra de color.
class ConnectionIndicator extends ConsumerWidget {
  const ConnectionIndicator({super.key, this.onColor = false});

  final bool onColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final texts = _IndicatorTexts(ref, l10n);
    final theme = Theme.of(context);
    final foreground = onColor ? _white : theme.colorScheme.onSurface;
    final background = onColor
        ? _white.withValues(alpha: 0.18)
        : theme.colorScheme.surfaceContainerHighest;
    final style = theme.textTheme.labelMedium?.copyWith(color: foreground);
    final activity = texts.activity;
    final time = texts.time;
    return Semantics(
      label: texts.semantics,
      hint: l10n.connectionDetailsHint,
      button: true,
      // Cambia de estado sin moverse: el lector lo anuncia solo (IND-03).
      liveRegion: true,
      excludeSemantics: true,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          useSafeArea: true,
          builder: (_) => const ConnectionDetailsSheet(),
        ),
        // PA-08 sin reinstalar: solo existe en debug, nunca en la app entregada.
        onLongPress: kDebugMode
            ? () => ref.read(apiOutageSimulationProvider.notifier).toggle()
            : null,
        // 48 dp tocables aunque el chip se vea mas bajo (RNF-ACC-03).
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: background,
                shape: const StadiumBorder(),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(texts.icon, size: 16, color: foreground),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        texts.label,
                        overflow: TextOverflow.ellipsis,
                        style: style?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (activity != null) ...[
                      const SizedBox(width: 8),
                      Icon(activity.$2, size: 14, color: foreground),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          activity.$1,
                          overflow: TextOverflow.ellipsis,
                          style: style,
                        ),
                      ),
                    ] else if (time != null) ...[
                      // Vigencia a simple vista; el aviso si esta vieja.
                      Flexible(
                        child: Text(
                          ' · $time',
                          overflow: TextOverflow.ellipsis,
                          style: style,
                        ),
                      ),
                      if (texts.isStale) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.history_toggle_off,
                          size: 14,
                          color: foreground,
                        ),
                      ],
                    ],
                    if (texts.simulation != null) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.science_outlined, size: 14, color: foreground),
                    ],
                    const SizedBox(width: 2),
                    Icon(Icons.expand_more, size: 16, color: foreground),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fila fija bajo la barra superior con el indicador a la izquierda; asi
/// queda en el mismo lugar en todas las pantallas (IND-01).
class ConnectionIndicatorBar extends StatelessWidget
    implements PreferredSizeWidget {
  const ConnectionIndicatorBar({super.key, this.onColor = false});

  final bool onColor;

  @override
  Size get preferredSize => const Size.fromHeight(52);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
    child: Align(
      alignment: Alignment.centerLeft,
      child: ConnectionIndicator(onColor: onColor),
    ),
  );
}

/// Detalle del indicador: conexion, actividad, procedencia y vigencia
/// por separado (IND-04). Se actualiza en vivo mientras esta abierta.
class ConnectionDetailsSheet extends ConsumerWidget {
  const ConnectionDetailsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final texts = _IndicatorTexts(ref, l10n);
    final theme = Theme.of(context);
    final activity = texts.activity;
    Widget row(IconData icon, String text, {TextStyle? style}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.connectionDetailsTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          row(
            texts.icon,
            texts.label,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          if (activity != null) row(activity.$2, activity.$1),
          row(Icons.storage_outlined, texts.detail),
          if (texts.simulation != null)
            row(
              Icons.science_outlined,
              texts.simulation!,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
        ],
      ),
    );
  }
}
