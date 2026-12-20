import 'package:flutter_test/flutter_test.dart';
import 'package:sharp_paper/models/doc.dart';

void main() {
  test('title is derived from the first heading', () {
    expect(Doc.deriveTitle('# Hello **World**\n\ntext'), 'Hello World');
    expect(Doc.deriveTitle('no heading'), 'Untitled');
  });
}
