import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

abstract final class ReceiptFiles {
  static const maxBytes = 20 * 1024 * 1024;

  static Future<Directory> _directory() async {
    final root = await getApplicationDocumentsDirectory();
    return Directory(p.join(root.path, 'receipts')).create(recursive: true);
  }

  static Future<File> resolve(String name) async {
    if (!RegExp(r'^[a-zA-Z0-9_-]+\.[a-zA-Z0-9]{1,8}$').hasMatch(name)) {
      throw const FormatException('Tên ảnh hóa đơn không hợp lệ');
    }
    return File(p.join((await _directory()).path, name));
  }

  static Future<String> persist(Uint8List bytes, String extension) async {
    if (bytes.isEmpty || bytes.length > maxBytes) {
      throw const FormatException('Ảnh hóa đơn phải nhỏ hơn 20 MB');
    }
    final safeExtension = RegExp(r'^\.[a-zA-Z0-9]{1,8}$').hasMatch(extension)
        ? extension
        : '.jpg';
    final nonce = Random.secure().nextInt(1 << 32).toRadixString(16);
    final name =
        '${DateTime.now().microsecondsSinceEpoch}_$nonce$safeExtension';
    final file = await resolve(name);
    try {
      await file.writeAsBytes(bytes, flush: true);
    } catch (_) {
      await remove(name);
      rethrow;
    }
    return name;
  }

  static Future<void> remove(String? name) async {
    if (name == null) return;
    try {
      await (await resolve(name)).delete();
    } on FileSystemException {
      // The database remains authoritative if the file has already gone.
    }
  }
}
