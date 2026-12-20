import 'dart:convert';

class Doc {
  final String id;
  String title;
  String content;
  final DateTime createdAt;
  DateTime updatedAt;
  int accent;
  bool autoTitle;

  Doc({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.accent = 0,
    this.autoTitle = true,
  });

  int get bytes => utf8.encode(content).length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'accent': accent,
        'autoTitle': autoTitle,
      };

  factory Doc.fromJson(Map<String, dynamic> j) => Doc(
        id: j['id'] as String,
        title: j['title'] as String,
        content: j['content'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        updatedAt: DateTime.parse(j['updatedAt'] as String),
        accent: (j['accent'] as int?) ?? 0,
        autoTitle: (j['autoTitle'] as bool?) ?? true,
      );

  /// First markdown heading, or "Untitled".
  static String deriveTitle(String content) {
    for (final line in content.split('\n')) {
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
