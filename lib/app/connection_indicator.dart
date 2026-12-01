import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/connectivity/connection_monitor.dart';
import '../core/domain/sync_activity.dart';
import '../l10n/l10n.dart';
import 'api_outage_simulation.dart';
import 'clock_provider.dart';
import 'connection_indicator_state.dart';

class ConnectionIndicator extends ConsumerWidget {
  const ConnectionIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(connectionIndicatorStateProvider);
    final now = ref.watch(clockProvider)();
    final l10n = context.l10n;
    final (label, icon) = switch (state.status) {
      ConnectionStatus.checking => (l10n.statusChecking, Icons.wifi_find),
      ConnectionStatus.online => (l10n.statusOnline, Icons.cloud_done_outlined),
      ConnectionStatus.offline => (l10n.statusOffline, Icons.wifi_off),
      ConnectionStatus.serviceUnavailable => (
        l10n.statusServiceUnavailable,
        Icons.cloud_off_outlined,
      ),
    };
    final activity = switch (state.activity) {
      SyncActivity.syncing => (l10n.activitySyncing, Icons.sync),
      SyncActivity.waitingRetry => (l10n.activityRetrying, Icons.schedule),
      SyncActivity.idle || SyncActivity.failed => null,
    };
    final updatedAt = state.updatedAt;
    final detail = updatedAt == null
        ? l10n.noStoredData
        : [
            state.origin == DataOrigin.remote
                ? l10n.dataRemote
                : l10n.dataLocal,
            l10n.updatedAt(formatUpdatedAt(updatedAt, now)),
            if (state.isStale) l10n.staleData,
          ].join(' · ');
    final simulatingOutage = ref.watch(apiOutageSimulationProvider);
    final simulationLabel = l10n.outageSimulation;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final indicator = Semantics(
      label: [
        label,
        ?activity?.$1,
        detail,
        if (simulatingOutage) simulationLabel,
      ].join('. '),
      liveRegion: true,
      excludeSemantics: true,
      // Discreto: una linea pequena sobre el fondo, siempre en el mismo lugar
      // (IND-01). Texto + icono, nunca solo color (IND-05).
      // Material: el indicador esta fuera de las rutas y da el estilo de texto.
      child: Material(
        color: theme.colorScheme.surface,
        shape: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          // Wrap: con texto grande el detalle baja de linea sin desbordar.
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 2,
            children: [
              Icon(icon, size: 16),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (activity != null) ...[
                Icon(activity.$2, size: 14),
                Text(activity.$1, style: theme.textTheme.labelMedium),
              ],
              Text(detail, style: muted),
              if (simulatingOutage)
                Text(
                  simulationLabel,
                  style: muted?.copyWith(fontWeight: FontWeight.bold),
                ),
            ],
          ),
        ),
      ),
    );
    // PA-08 sin reinstalar: solo existe en debug, nunca en la app entregada.
    if (!kDebugMode) return indicator;
    return GestureDetector(
      onLongPress: () =>
          ref.read(apiOutageSimulationProvider.notifier).toggle(),
      child: indicator,
    );
  }
}
