import 'package:flutter_test/flutter_test.dart';
import 'package:sharp_paper/markdown/md_html.dart';

void main() {
  test('builds a complete html document', () {
    final html = buildHtml(title: 'A & B', markdown: '# Hi\n\n- [x] done\n\n| a | b |\n|---|---|\n| 1 | 2 |');
    expect(html, contains('<!doctype html>'));
    expect(html, contains('<title>A &amp; B</title>'));
    expect(html, contains('<h1'));
    expect(html, contains('type="checkbox"'));
    expect(html, contains('<table>'));
  });
}
