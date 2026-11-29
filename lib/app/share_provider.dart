import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Abre la hoja de compartir del sistema (RF-DET-10). Inyectable para tests.
final shareTextProvider = Provider<Future<void> Function(String text)>(
  (ref) =>
      (text) => SharePlus.instance.share(ShareParams(text: text)),
);

/// Comparte una imagen PNG con un texto que la acompana (RF-COM-01).
typedef ShareImage = Future<void> Function(
  Uint8List png,
  String fileName,
  String text,
);

final shareImageProvider = Provider<ShareImage>(
  (ref) =>
      (png, fileName, text) => SharePlus.instance.share(
        ShareParams(
          text: text,
          files: [XFile.fromData(png, mimeType: 'image/png')],
          fileNameOverrides: [fileName],
        ),
      ),
);
