import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../core/domain/offline_image_store.dart';
import '../core/images/local_image_store.dart';
import '../core/network/image_downloader.dart';
import 'clock_provider.dart';
import 'pokemon_dependencies.dart';

// Directorio de soporte: privado de la app y el sistema no lo vacia como la cache.
final offlineImageStoreProvider = Provider<OfflineImageStore>(
  (ref) => LocalImageStore(
    database: ref.watch(appDatabaseProvider),
    directory: () async =>
        Directory('${(await getApplicationSupportDirectory()).path}/images'),
    download: HttpImageDownloader().call,
    clock: ref.watch(clockProvider),
  ),
);

/// Ruta local de una imagen; null si no se pudo guardar (se muestra respaldo).
final localImagePathProvider = FutureProvider.autoDispose
    .family<String?, String>(
      (ref, url) => ref.watch(offlineImageStoreProvider).resolve(url),
      retry: (retryCount, error) => null,
    );
