import 'package:flutter/foundation.dart';
import 'package:file_selector/file_selector.dart';

class PickedFile {
  final String name;
  final String content;
  PickedFile(this.name, this.content);
}

class FileService {
  /// Lets the user pick a Markdown / text file from the device.
  static Future<PickedFile?> pickMarkdown() async {
    final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    // Android has no registered MIME type for .md on many providers, so no
    // filter there (otherwise .md files appear greyed out).
    final groups = android
        ? <XTypeGroup>[]
        : const [
            XTypeGroup(
              label: 'Markdown',
              extensions: ['md', 'markdown', 'mdown', 'txt'],
              uniformTypeIdentifiers: ['net.daringfireball.markdown', 'public.plain-text'],
            ),
          ];
    final file = await openFile(acceptedTypeGroups: groups);
    if (file == null) return null;
    final text = await file.readAsString();
    var name = file.name;
    final dot = name.lastIndexOf('.');
    if (dot > 0) name = name.substring(0, dot);
    return PickedFile(name, text);
  }
}
