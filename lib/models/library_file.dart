import '../services/file_io.dart';

/// A Markdown file found on device storage.
class LibraryFile {
  final String path;
  final int size;
  final int modified; // ms since epoch

  const LibraryFile(this.path, this.size, this.modified);

  String get name => FileIO.basename(path);
  String get title => FileIO.stripExt(name);
  DateTime get modifiedAt => DateTime.fromMillisecondsSinceEpoch(modified);

  /// "Documents/Notes" - the last two folders of the path.
  String get folderLabel {
    final parts = FileIO.dirname(path).split(RegExp(r'[\\/]')).where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return '/';
    return parts.length <= 2 ? parts.join('/') : parts.sublist(parts.length - 2).join('/');
  }

  Map<String, dynamic> toJson() => {'p': path, 's': size, 'm': modified};

  factory LibraryFile.fromJson(Map<String, dynamic> j) =>
      LibraryFile(j['p'] as String, (j['s'] as int?) ?? 0, (j['m'] as int?) ?? 0);
}
