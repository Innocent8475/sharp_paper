import 'package:flutter_test/flutter_test.dart';
import 'package:sharp_paper/models/doc.dart';

void main() {
  test('title comes from the first heading', () {
    expect(Doc.deriveTitle('# Hello **World**\n\ntext'), 'Hello World');
    expect(Doc.deriveTitle('intro\n\n## [Link](http://x.y) title'), 'Link title');
    expect(Doc.deriveTitle('no heading'), 'Untitled');
  });

  test('headings inside code fences are ignored', () {
    expect(Doc.deriveTitle('```\n# not a title\n```\n# Real'), 'Real');
  });

  test('word count and reading time', () {
    final d = Doc(
      id: '1',
      title: 't',
      content: List.filled(440, 'word').join(' '),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
    expect(d.words, 440);
    expect(d.readMinutes, 2);
  });

  test('file-backed docs do not store content in app storage', () {
    final d = Doc(
      id: '1',
      title: 'note',
      content: 'secret body',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      path: '/storage/emulated/0/Notes/note.md',
    );
    final json = d.toJson();
    expect(json.containsKey('content'), isFalse);
    expect(Doc.fromJson(json).loaded, isFalse);
  });
}
