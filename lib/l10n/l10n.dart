import 'package:material_ui/material_ui.dart';

import '../core/domain/sync_failure.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

/// Delegados de la app. Los de Material, Cupertino y Widgets salen de
/// material_ui: la lista generada por gen-l10n usa los de
/// flutter_localizations, obsoletos desde Flutter 3.47.
const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

/// Idiomas de la app. El primero es el de respaldo cuando el del sistema no
/// esta traducido; la lista generada va en orden alfabetico (en primero).
const appSupportedLocales = [Locale('es'), Locale('en')];

extension L10nContext on BuildContext {
  /// Textos de la app en el idioma activo (RF-TRV-06, RF-COM-05).
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Mensaje visible de un fallo: la UI traduce el tipo de fallo; el texto de
/// [SyncFailure.message] queda para la consola (RNF-CAL-03).
String failureMessage(AppLocalizations l10n, Object? error) => switch (error) {
  SyncFailure(:final kind) => switch (kind) {
    SyncFailureKind.timeout => l10n.failureTimeout,
    SyncFailureKind.network => l10n.failureNetwork,
    SyncFailureKind.serviceUnavailable => l10n.failureServiceUnavailable,
    SyncFailureKind.rateLimited => l10n.failureRateLimited,
    SyncFailureKind.graphql ||
    SyncFailureKind.invalidResponse => l10n.failureInvalidResponse,
    SyncFailureKind.storage => l10n.failureStorage,
  },
  _ => l10n.failureUnknown,
};
