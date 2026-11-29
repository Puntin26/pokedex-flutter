import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/domain/sync_failure.dart';
import 'package:pokedex/core/images/local_image_store.dart';

const artwork = 'https://example.com/artwork/25.png';
const shiny = 'https://example.com/artwork/shiny/25.png';
const other = 'https://example.com/artwork/1.png';

/// Servidor de imagenes falso: cuenta descargas y puede estar "sin red".
class FakeDownloader {
  int calls = 0;
  bool online = true;
  Completer<void>? gate;

  Future<Uint8List> call(Uri uri) async {
    calls++;
    await gate?.future;
    if (!online) {
      throw const SyncFailure(SyncFailureKind.network, 'sin red');
    }
    return Uint8List.fromList(List.filled(10, uri.path.length));
  }
}

void main() {
  late Directory folder;
  late AppDatabase database;
  late FakeDownloader downloader;
  var now = DateTime.utc(2026, 11, 29, 10);

  LocalImageStore store({int maxBytes = 1000, AppDatabase? db}) =>
      LocalImageStore(
        database: db ?? database,
        directory: () async => folder,
        download: downloader.call,
        clock: () => now,
        maxBytes: maxBytes,
        log: (_) {},
      );

  Future<List<ImageCacheRow>> rows([AppDatabase? db]) {
    final target = db ?? database;
    return target.select(target.imageCacheEntries).get();
  }

  setUp(() {
    folder = Directory.systemTemp.createTempSync('imagenes_');
    database = AppDatabase(NativeDatabase.memory());
    downloader = FakeDownloader();
    now = DateTime.utc(2026, 11, 29, 10);
  });

  tearDown(() async {
    await database.close();
    if (folder.existsSync()) folder.deleteSync(recursive: true);
  });

  test('Guarda la imagen en disco y la registra en image_cache', () async {
    final path = await store().resolve(artwork);

    expect(path, isNotNull);
    expect(File(path!).readAsBytesSync(), hasLength(10));
    final saved = (await rows()).single;
    expect(saved.url, artwork);
    expect(saved.sizeBytes, 10);
    expect('${folder.path}/${saved.localPath}', path);
    expect(folder.listSync().where((f) => f.path.endsWith('.part')), isEmpty);
  });

  test(
    'Sin red devuelve la copia guardada y actualiza su ultimo uso',
    () async {
      final images = store();
      final first = await images.resolve(artwork);
      downloader.online = false;
      now = now.add(const Duration(hours: 2));

      expect(await images.resolve(artwork), first);
      expect(downloader.calls, 1);
      expect((await rows()).single.lastAccessedAt.toUtc(), now);
    },
  );

  test('Sobrevive a reiniciar la app sin conexion (PA-10)', () async {
    final file = File('${folder.path}/pokedex.sqlite');
    final before = AppDatabase(NativeDatabase(file));
    final path = await store(db: before).resolve(artwork);
    await before.close();

    downloader.online = false;
    final after = AppDatabase(NativeDatabase(file));
    addTearDown(after.close);
    expect(await store(db: after).resolve(artwork), path);
    expect(downloader.calls, 1);
  });

  test('Sin red y sin copia devuelve null y no guarda nada (OF-08)', () async {
    downloader.online = false;

    expect(await store().resolve(artwork), isNull);
    expect(await rows(), isEmpty);
    expect(folder.listSync(), isEmpty);
  });

  test('Una URL invalida no intenta descargar', () async {
    expect(await store().resolve('no es url'), isNull);
    expect(downloader.calls, 0);
  });

  test('Llamadas simultaneas a la misma URL hacen una sola descarga', () async {
    downloader.gate = Completer<void>();
    final images = store();
    final first = images.resolve(artwork);
    final second = images.resolve(artwork);
    downloader.gate!.complete();

    expect(await first, await second);
    expect(downloader.calls, 1);
    expect(await rows(), hasLength(1));
  });

  test('Si el archivo desaparece se vuelve a descargar', () async {
    final images = store();
    final path = await images.resolve(artwork);
    File(path!).deleteSync();

    expect(await images.resolve(artwork), path);
    expect(File(path).existsSync(), isTrue);
    expect(downloader.calls, 2);
    expect(await rows(), hasLength(1));
  });

  test(
    'Al pasar el limite borra la menos usada, fila y archivo (LRU)',
    () async {
      // Cada imagen pesa 10 bytes; caben 2.
      final images = store(maxBytes: 20);
      final oldest = await images.resolve(artwork);
      now = now.add(const Duration(minutes: 1));
      await images.resolve(shiny);
      now = now.add(const Duration(minutes: 1));
      // Usar la primera la vuelve reciente: la que sale es shiny.
      await images.resolve(artwork);
      now = now.add(const Duration(minutes: 1));
      await images.resolve(other);

      final urls = (await rows()).map((row) => row.url).toSet();
      expect(urls, {artwork, other});
      expect(File(oldest!).existsSync(), isTrue);
      expect(folder.listSync(), hasLength(2));
    },
  );

  test('Una imagen mayor que el limite se conserva mientras se usa', () async {
    final path = await store(maxBytes: 5).resolve(artwork);

    expect(File(path!).existsSync(), isTrue);
    expect(await rows(), hasLength(1));
  });
}
