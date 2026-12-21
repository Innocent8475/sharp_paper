import 'dart:convert';

import '../services/file_io.dart';

/// A document. Either an in-app document (content stored in the app) or a
/// file-backed one ([path] != null) that is read from / saved to storage.
class Doc {
  final String id;
  String title;
  String content;
  final DateTime createdAt;
  DateTime updatedAt;
  DateTime openedAt;
  int accent;
  bool autoTitle;
  bool pinned;
  String? path;

  /// Cached byte size for file-backed docs that are not loaded yet.
  int size;

  /// False for a file-backed doc whose content has not been read yet.
  bool loaded;

  Doc({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    DateTime? openedAt,
    this.accent = 0,
    this.autoTitle = true,
    this.pinned = false,
    this.path,
    this.size = 0,
    bool? loaded,
  })  : openedAt = openedAt ?? updatedAt,
        loaded = loaded ?? (path == null);

  bool get isFile => path != null;

  int get bytes => (isFile && !loaded) ? size : utf8.encode(content).length;

  int get words => RegExp(r'\S+').allMatches(content).length;

  int get readMinutes => words == 0 ? 0 : (words / 220).ceil().clamp(1, 9999);

  String get folder => path == null ? '' : FileIO.dirname(path!);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        // File-backed content lives in the file, not in app storage.
        if (!isFile) 'content': content,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'openedAt': openedAt.toIso8601String(),
        'accent': accent,
        'autoTitle': autoTitle,
        'pinned': pinned,
        if (path != null) 'path': path,
        'size': bytes,
      };

  factory Doc.fromJson(Map<String, dynamic> j) {
    final updated = DateTime.parse(j['updatedAt'] as String);
    return Doc(
      id: j['id'] as String,
      title: j['title'] as String,
      content: (j['content'] as String?) ?? '',
      createdAt: DateTime.parse(j['createdAt'] as String),
      updatedAt: updated,
      openedAt: j['openedAt'] == null ? updated : DateTime.parse(j['openedAt'] as String),
      accent: (j['accent'] as int?) ?? 0,
      autoTitle: (j['autoTitle'] as bool?) ?? true,
      pinned: (j['pinned'] as bool?) ?? false,
      path: j['path'] as String?,
      size: (j['size'] as int?) ?? 0,
    );
  }

  /// First markdown heading, or "Untitled".
  static String deriveTitle(String content) {
    var fence = false;
    for (final line in content.split('\n')) {
      if (line.trimLeft().startsWith('```')) {
        fence = !fence;
        continue;
      }
      if (fence) continue;
      final m = RegExp(r'^\s{0,3}#{1,6}\s+(.+?)\s*#*\s*$').firstMatch(line);
      if (m != null) {
        final t = m
            .group(1)!
            .replaceAll(RegExp(r'[*_`~]'), '')
            .replaceAllMapped(RegExp(r'\[([^\]]*)\]\([^)]*\)'), (x) => x.group(1)!)
            .trim();
        if (t.isNotEmpty) return t;
      }
    }
    return 'Untitled';
  }
}
