import 'package:flutter/widgets.dart';

/// Formatting helpers that edit a [TextEditingController] in place.
class MdActions {
  static TextSelection _sel(TextEditingController c) {
    final s = c.selection;
    if (!s.isValid) return TextSelection.collapsed(offset: c.text.length);
    return s;
  }

  /// Wraps the selection (or a placeholder). Toggles off if already wrapped.
  static void wrap(
    TextEditingController c,
    String left,
    String right, {
    String placeholder = 'text',
  }) {
    final t = c.text;
    final s = _sel(c);
    final a = s.start, b = s.end;
    final selected = t.substring(a, b);

    final wrapped = a >= left.length &&
        t.length >= b + right.length &&
        t.substring(a - left.length, a) == left &&
        t.substring(b, b + right.length) == right;
    if (wrapped) {
      c.value = TextEditingValue(
        text: t.replaceRange(a - left.length, b + right.length, selected),
        selection: TextSelection(
          baseOffset: a - left.length,
          extentOffset: b - left.length,
        ),
      );
      return;
    }

    final inner = selected.isEmpty ? placeholder : selected;
    c.value = TextEditingValue(
      text: t.replaceRange(a, b, '$left$inner$right'),
      selection: TextSelection(
        baseOffset: a + left.length,
        extentOffset: a + left.length + inner.length,
      ),
    );
  }

  /// `[text](https://)` - selects the URL part.
  static void link(TextEditingController c) {
    final t = c.text;
    final s = _sel(c);
    final text = s.textInside(t).isEmpty ? 'link text' : s.textInside(t);
    final snippet = '[$text](https://)';
    final urlStart = s.start + text.length + 3;
    c.value = TextEditingValue(
      text: t.replaceRange(s.start, s.end, snippet),
      selection: TextSelection(baseOffset: urlStart, extentOffset: urlStart + 8),
    );
  }

  /// `![alt](https://)` - selects the URL part.
  static void image(TextEditingController c) {
    final t = c.text;
    final s = _sel(c);
    final alt = s.textInside(t).isEmpty ? 'image' : s.textInside(t);
    final snippet = '![$alt](https://)';
    final urlStart = s.start + alt.length + 4;
    c.value = TextEditingValue(
      text: t.replaceRange(s.start, s.end, snippet),
      selection: TextSelection(baseOffset: urlStart, extentOffset: urlStart + 8),
    );
  }

  /// Adds / removes a prefix on every selected line. [numbered] numbers them.
  static void linePrefix(
    TextEditingController c,
    String prefix, {
    bool numbered = false,
  }) {
    final t = c.text;
    final s = _sel(c);
    final ls = s.start == 0 ? 0 : t.lastIndexOf('\n', s.start - 1) + 1;
    var le = t.indexOf('\n', s.end);
    if (le == -1) le = t.length;

    final lines = t.substring(ls, le).split('\n');
    final isHeading = prefix.startsWith('#');
    final hasAll = lines.every((l) => numbered
        ? RegExp(r'^\d+\.\s').hasMatch(l)
        : l.startsWith(prefix));

    final out = <String>[];
    for (var i = 0; i < lines.length; i++) {
      var l = lines[i];
      if (hasAll) {
        l = numbered ? l.replaceFirst(RegExp(r'^\d+\.\s'), '') : l.substring(prefix.length);
      } else {
        if (isHeading) l = l.replaceFirst(RegExp(r'^#{1,6}\s+'), '');
        l = numbered ? '${i + 1}. $l' : '$prefix$l';
      }
      out.add(l);
    }
    final block = out.join('\n');
    c.value = TextEditingValue(
      text: t.replaceRange(ls, le, block),
      selection: TextSelection.collapsed(offset: ls + block.length),
    );
  }

  /// Inserts a block on its own lines at the caret.
  static void block(TextEditingController c, String snippet, {int caretBack = 0}) {
    final t = c.text;
    final s = _sel(c);
    final before = t.substring(0, s.start);
    final after = t.substring(s.end);
    final lead = before.isEmpty || before.endsWith('\n\n')
        ? ''
        : (before.endsWith('\n') ? '\n' : '\n\n');
    final trail = after.startsWith('\n') ? '' : '\n';
    final inserted = '$lead$snippet$trail';
    final caret = before.length + lead.length + snippet.length - caretBack;
    c.value = TextEditingValue(
      text: '$before$inserted$after',
      selection: TextSelection.collapsed(offset: caret),
    );
  }
}
