import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import '../domain/sync_failure.dart';

/// Descarga los bytes de una imagen; los fallos llegan como [SyncFailure].
typedef ImageDownloader = Future<Uint8List> Function(Uri uri);

// Un artwork oficial pesa menos de 1 MB; algo mucho mayor no es una imagen valida.
const maxImageBytes = 5 * 1024 * 1024;

class HttpImageDownloader {
  HttpImageDownloader({
    HttpClient Function()? createClient,
    this.timeout = const Duration(seconds: 30),
  }) : _createClient = createClient ?? HttpClient.new;

  final HttpClient Function() _createClient;
  final Duration timeout;

  Future<Uint8List> call(Uri uri) async {
    final client = _createClient();
    try {
      return await _get(client, uri).timeout(timeout);
    } on TimeoutException {
      throw const SyncFailure(
        SyncFailureKind.timeout,
        'La imagen tardo demasiado en descargarse.',
      );
    } on SocketException {
      throw const SyncFailure(
        SyncFailureKind.network,
        'Sin conexion para descargar la imagen.',
      );
    } on HttpException {
      throw const SyncFailure(
        SyncFailureKind.network,
        'Se corto la descarga de la imagen.',
      );
    } on HandshakeException {
      throw const SyncFailure(
        SyncFailureKind.network,
        'No se pudo establecer una conexion segura.',
      );
    } finally {
      client.close(force: true);
    }
  }

  Future<Uint8List> _get(HttpClient client, Uri uri) async {
    final request = await client.getUrl(uri);
    final response = await request.close();
    final status = response.statusCode;
    if (status != HttpStatus.ok) {
      await response.drain<void>();
      throw SyncFailure(switch (status) {
        429 => SyncFailureKind.rateLimited,
        >= 500 => SyncFailureKind.serviceUnavailable,
        _ => SyncFailureKind.invalidResponse,
      }, 'El servidor de imagenes respondio $status.');
    }
    if (response.headers.contentType?.primaryType != 'image') {
      await response.drain<void>();
      throw const SyncFailure(
        SyncFailureKind.invalidResponse,
        'La URL no devolvio una imagen.',
      );
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in response) {
      bytes.add(chunk);
      if (bytes.length > maxImageBytes) {
        throw const SyncFailure(
          SyncFailureKind.invalidResponse,
          'La imagen supera el tamano permitido.',
        );
      }
    }
    if (bytes.isEmpty) {
      throw const SyncFailure(
        SyncFailureKind.invalidResponse,
        'La imagen llego vacia.',
      );
    }
    return bytes.takeBytes();
  }
}
