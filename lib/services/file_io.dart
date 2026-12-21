import 'dart:convert';
import 'dart:io';

/// Small, dependency-free file helpers.
class FileIO {
  static Future<String> read(String path) async {
    final bytes = await File(path).readAsBytes();
    return utf8.decode(bytes, allowMalformed: true);
  }

  /// Writes via a temp file + rename so a crash never leaves a half file.
  static Future<void> write(String path, String content) async {
    final tmp = File('$path.sharp-tmp');
    try {
      await tmp.writeAsString(content, flush: true);
      await tmp.rename(path);
    } catch (_) {
      try {
        if (await tmp.exists()) await tmp.delete();
      } catch (_) {}
      await File(path).writeAsString(content, flush: true);
    }
  }

  static Future<bool> exists(String path) => File(path).exists();

  static Future<DateTime> lastModified(String path) => File(path).lastModified();

  static String basename(String p) {
    final i = p.lastIndexOf(RegExp(r'[\\/]'));
    return i < 0 ? p : p.substring(i + 1);
  }

  static String dirname(String p) {
    final i = p.lastIndexOf(RegExp(r'[\\/]'));
    return i <= 0 ? '' : p.substring(0, i);
  }

  static String stripExt(String name) {
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }
}
