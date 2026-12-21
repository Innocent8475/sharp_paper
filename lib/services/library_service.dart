import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/library_file.dart';

/// Finds Markdown files on device storage.
class LibraryService {
  static const extensions = {'.md', '.markdown', '.mdown', '.mkd'};
  static const _maxFiles = 5000;
  static const _maxDepth = 14;
  static const _maxBytes = 5 * 1024 * 1024;
  static const _skipDirs = {
    'node_modules', 'build', 'cache', 'caches', 'lost+found', 'Android', //
    'obj', 'dist', '.git',
  };

  static bool get isAndroid => !kIsWeb && Platform.isAndroid;
  static bool get supported => !kIsWeb;

  static List<String> defaultRoots() =>
      isAndroid ? const ['/storage/emulated/0'] : const [];

  static Future<bool> hasAccess() async {
    if (!isAndroid) return supported;
    if (await Permission.manageExternalStorage.isGranted) return true;
    return Permission.storage.isGranted;
  }

  /// Opens the system "All files access" page (Android 11+) / permission
  /// dialog (older). Returns whether access is granted afterwards.
  static Future<bool> requestAccess() async {
    if (!isAndroid) return supported;
    var s = await Permission.manageExternalStorage.request();
    if (s.isGranted) return true;
    s = await Permission.storage.request();
    return s.isGranted;
  }

  static Future<void> openSettings() => openAppSettings();

  static Future<List<LibraryFile>> scan(List<String> roots) {
    final r = List<String>.of(roots);
    return Isolate.run(() => _scanSync(r));
  }

  static List<LibraryFile> _scanSync(List<String> roots) {
    final out = <LibraryFile>[];
    final seen = <String>{};
    final stack = <(String, int)>[for (final r in roots) (r, 0)];

    while (stack.isNotEmpty && out.length < _maxFiles) {
      final (dir, depth) = stack.removeLast();
      List<FileSystemEntity> items;
      try {
        items = Directory(dir).listSync(followLinks: false);
      } catch (_) {
        continue;
      }
      for (final e in items) {
        final sep = e.path.lastIndexOf('/');
        final name = sep < 0 ? e.path : e.path.substring(sep + 1);
        try {
          if (e is Directory) {
            if (depth >= _maxDepth) continue;
            if (name.startsWith('.') || _skipDirs.contains(name)) continue;
            stack.add((e.path, depth + 1));
          } else if (e is File) {
            final dot = name.lastIndexOf('.');
            if (dot <= 0) continue;
            if (!extensions.contains(name.substring(dot).toLowerCase())) continue;
            if (!seen.add(e.path)) continue;
            final st = e.statSync();
            if (st.size > _maxBytes) continue;
            out.add(LibraryFile(e.path, st.size, st.modified.millisecondsSinceEpoch));
          }
        } catch (_) {}
      }
    }
    out.sort((a, b) => b.modified.compareTo(a.modified));
    return out;
  }
}
