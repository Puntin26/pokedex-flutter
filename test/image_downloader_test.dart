import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/domain/sync_failure.dart';
import 'package:pokedex/core/network/image_downloader.dart';

void main() {
  late HttpServer server;
  late void Function(HttpRequest request) handler;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) => handler(request));
  });

  tearDown(() => server.close(force: true));

  Uri url() => Uri.parse('http://127.0.0.1:${server.port}/25.png');

  HttpImageDownloader downloader({
    Duration timeout = const Duration(seconds: 5),
  }) => HttpImageDownloader(
    // Cliente real hacia el servidor local, sin salir a Internet.
    createClient: () => _RealHttp().createHttpClient(null),
    timeout: timeout,
  );

  void respond(int status, {String type = 'image/png', List<int>? body}) {
    handler = (request) async {
      request.response
        ..statusCode = status
        ..headers.contentType = ContentType.parse(type)
        ..add(body ?? [1, 2, 3]);
      await request.response.close();
    };
  }

  Matcher failure(SyncFailureKind kind) =>
      throwsA(isA<SyncFailure>().having((f) => f.kind, 'kind', kind));

  test('Devuelve los bytes de una imagen valida', () async {
    respond(200);
    expect(await downloader()(url()), [1, 2, 3]);
  });

  test('Traduce 429 y 5xx a fallos temporales', () async {
    respond(429);
    await expectLater(
      downloader()(url()),
      failure(SyncFailureKind.rateLimited),
    );
    respond(503);
    await expectLater(
      downloader()(url()),
      failure(SyncFailureKind.serviceUnavailable),
    );
  });

  test(
    '404, contenido que no es imagen o vacio son respuesta invalida',
    () async {
      respond(404);
      await expectLater(
        downloader()(url()),
        failure(SyncFailureKind.invalidResponse),
      );
      respond(200, type: 'text/html');
      await expectLater(
        downloader()(url()),
        failure(SyncFailureKind.invalidResponse),
      );
      respond(200, body: []);
      await expectLater(
        downloader()(url()),
        failure(SyncFailureKind.invalidResponse),
      );
    },
  );

  test('Una imagen demasiado grande se rechaza', () async {
    respond(200, body: List.filled(maxImageBytes + 1, 0));
    await expectLater(
      downloader()(url()),
      failure(SyncFailureKind.invalidResponse),
    );
  });

  test('Sin servidor es fallo de red', () async {
    respond(200);
    final closed = url();
    await server.close(force: true);
    await expectLater(downloader()(closed), failure(SyncFailureKind.network));
  });

  test('Si el servidor no responde a tiempo es timeout', () async {
    final pending = <HttpRequest>[];
    handler = pending.add;
    await expectLater(
      downloader(timeout: const Duration(milliseconds: 100))(url()),
      failure(SyncFailureKind.timeout),
    );
    for (final request in pending) {
      await request.response.close();
    }
  });
}

// Las pruebas de Flutter bloquean HttpClient; esta usa el real solo en loopback.
class _RealHttp extends HttpOverrides {}
