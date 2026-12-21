import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';

class PickedFile {
  final String name;
  final String content;
  PickedFile(this.name, this.content);
}

/// System file / folder pickers.
class FileService {
  static List<XTypeGroup> get _groups {
    final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    // Android has no registered MIME type for .md on many providers; a filter
    // would grey the files out.
    if (android) return <XTypeGroup>[];
    return const [
      XTypeGroup(
        label: 'Markdown',
        extensions: ['md', 'markdown', 'mdown', 'mkd', 'txt'],
        uniformTypeIdentifiers: ['net.daringfireball.markdown', 'public.plain-text'],
      ),
    ];
  }

  /// Pick one or more Markdown / text files. Returns copies of their content.
  static Future<List<PickedFile>> pickMarkdownFiles() async {
    final files = await openFiles(acceptedTypeGroups: _groups);
    final out = <PickedFile>[];
    for (final f in files) {
      final text = await f.readAsString();
      var name = f.name;
      final dot = name.lastIndexOf('.');
      if (dot > 0) name = name.substring(0, dot);
      out.add(PickedFile(name, text));
    }
    return out;
  }

  static Future<String?> pickFolder() => getDirectoryPath();
}
