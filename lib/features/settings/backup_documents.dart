import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

abstract final class BackupDocuments {
  static const _channel = MethodChannel('com.tlmobile.socun/documents');

  static Future<File?> open() async {
    try {
      final path = await _channel.invokeMethod<String>('openBackup');
      return path == null ? null : File(path);
    } on PlatformException catch (error) {
      if (error.code == 'invalid_backup') {
        throw FormatException(error.message ?? 'Tệp không hợp lệ');
      }
      rethrow;
    }
  }

  static Future<bool> save(String name, Uint8List bytes) async {
    final temp = await (await getTemporaryDirectory()).createTemp(
      'socun-export-',
    );
    try {
      final file = await File(
        '${temp.path}/backup.json',
      ).writeAsBytes(bytes, flush: true);
      return await _channel.invokeMethod<bool>('saveBackup', {
            'source': file.path,
            'fileName': name,
          }) ??
          false;
    } finally {
      await temp.delete(recursive: true);
    }
  }
}
