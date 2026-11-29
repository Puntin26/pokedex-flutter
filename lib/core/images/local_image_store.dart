import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../database/app_database.dart';
import '../domain/offline_image_store.dart';
import '../domain/sync_failure.dart';
import '../network/image_downloader.dart';

/// Guarda cada imagen mostrada en un archivo y la registra en `image_cache`.
/// Al pasar de [maxBytes] borra las que se usaron hace mas tiempo (LRU, PS-08).
class LocalImageStore implements OfflineImageStore {
  LocalImageStore({
    required this.database,
    required this._directory,
    required this._download,
    DateTime Function()? clock,
    this.maxBytes = 150 * 1024 * 1024,
    void Function(String message)? log,
  }) : _clock = clock ?? DateTime.now,
       _log = log ?? debugPrint;

  final AppDatabase database;
  final int maxBytes;
  final Future<Directory> Function() _directory;
  final ImageDownloader _download;
  final DateTime Function() _clock;
  final void Function(String message) _log;

  Future<Directory>? _folder;
  // Varias tarjetas con la misma URL comparten una sola descarga.
  final _inFlight = <String, Future<String?>>{};

  @override
  Future<String?> resolve(String url) =>
      // Bloque sin valor: si devolviera el Future quitado, whenComplete lo
      // esperaria y se esperaria a si mismo.
      _inFlight[url] ??= _resolve(url).whenComplete(() {
        _inFlight.remove(url);
      });

  Future<String?> _resolve(String url) async {
    final folder = await (_folder ??= _createFolder());
    final table = database.imageCacheEntries;
    final row = await (database.select(
      table,
    )..where((entry) => entry.url.equals(url))).getSingleOrNull();
    if (row != null) {
      final file = File('${folder.path}/${row.localPath}');
      if (file.existsSync()) {
        await (database.update(table)..where((e) => e.url.equals(url))).write(
          ImageCacheEntriesCompanion(lastAccessedAt: Value(_clock())),
        );
        return file.path;
      }
      // El sistema o el usuario borro el archivo: se olvida y se vuelve a bajar.
      await (database.delete(table)..where((e) => e.url.equals(url))).go();
    }
    return _downloadAndSave(url, folder);
  }

  Future<Directory> _createFolder() async {
    final folder = await _directory();
    await folder.create(recursive: true);
    return folder;
  }

  Future<String?> _downloadAndSave(String url, Directory folder) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return null;
    final Uint8List bytes;
    try {
      bytes = await _download(uri);
    } on SyncFailure catch (failure) {
      // Sin red o URL rota: la UI muestra el respaldo (OF-08).
      _log('Imagen no guardada ($url): $failure');
      return null;
    }
    // Nombre estable y valido en disco derivado de la URL.
    final name = base64Url.encode(utf8.encode(url));
    final file = File('${folder.path}/$name');
    final partial = File('${file.path}.part');
    // Se escribe aparte y se renombra: nunca queda un archivo a medias.
    await partial.writeAsBytes(bytes, flush: true);
    await partial.rename(file.path);
    final now = _clock();
    await database
        .into(database.imageCacheEntries)
        .insertOnConflictUpdate(
          ImageCacheEntriesCompanion.insert(
            url: url,
            localPath: name,
            sizeBytes: bytes.length,
            createdAt: now,
            lastAccessedAt: now,
          ),
        );
    await _evict(folder, keep: url);
    return file.path;
  }

  Future<void> _evict(Directory folder, {required String keep}) async {
    final table = database.imageCacheEntries;
    final rows = await (database.select(
      table,
    )..orderBy([(e) => OrderingTerm.asc(e.lastAccessedAt)])).get();
    var total = rows.fold<int>(0, (sum, row) => sum + row.sizeBytes);
    final removed = <ImageCacheRow>[];
    for (final row in rows) {
      if (total <= maxBytes) break;
      if (row.url == keep) continue;
      removed.add(row);
      total -= row.sizeBytes;
    }
    if (removed.isEmpty) return;
    await (database.delete(
      table,
    )..where((e) => e.url.isIn(removed.map((row) => row.url)))).go();
    for (final row in removed) {
      final file = File('${folder.path}/${row.localPath}');
      if (file.existsSync()) await file.delete();
    }
  }
}
