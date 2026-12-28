import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

class ExportService {
  ExportService._();

  static String escapeCsvCell(String value) {
    final String sanitized = value.replaceAll('\r\n', ' ').replaceAll('\n', ' ');
    if (sanitized.contains(',') || sanitized.contains('"')) {
      return '"${sanitized.replaceAll('"', '""')}"';
    }
    return sanitized;
  }

  static Future<void> shareText({
    required String content,
    required String subject,
    required String fileName,
    String mimeType = 'text/plain',
  }) async {
    if (kIsWeb) {
      await Clipboard.setData(ClipboardData(text: content));
      return;
    }

    final XFile file = XFile.fromData(
      Uint8List.fromList(utf8.encode(content)),
      name: fileName,
      mimeType: mimeType,
    );
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[file],
        subject: subject,
      ),
    );
  }
}
