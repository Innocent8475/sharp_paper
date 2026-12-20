import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// A [TextEditingController] that paints Markdown syntax colours.
///
/// Only colour / weight / style change - never size or font - so the text
/// layout (and the optional line-number gutter) always stays in sync.
class MdEditingController extends TextEditingController {
  MdEditingController({super.text});

  SP? colors;

  static final _heading = RegExp(r'^(\s{0,3})(#{1,6})(\s+)(.*)$');
  static final _list = RegExp(r'^(\s*)([-*+]|\d+[.)])(\s+)(\[[ xX]\])?(.*)$');
  static final _quote = RegExp(r'^(\s*)(>+)(\s?)(.*)$');
  static final _rule = RegExp(r'^\s*([-*_])(\s*\1){2,}\s*$');
  static final _inlineRe = RegExp(
    r'(\*\*[^*\n]+\*\*)|(__[^_\n]+__)|(\*[^*\s][^*\n]*\*)|((?<![A-Za-z0-9])_[^_\n]+_(?![A-Za-z0-9]))|(`[^`\n]+`)|(!?\[[^\]\n]*\]\([^)\n]*\))',
  );
  static final _linkRe = RegExp(r'^(!?\[)([^\]]*)(\]\()([^)]*)(\))$');

  TextStyle _w(TextStyle s, int w) => s.copyWith(
        fontWeight: FontWeight.values[(w ~/ 100) - 1],
        fontVariations: [FontVariation('wght', w.toDouble())],
      );

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final sp = colors ?? SP.of(context);
    final base = (style ?? const TextStyle()).copyWith(color: sp.ink);
    final lines = text.split('\n');
    final spans = <InlineSpan>[];
    var fence = false;

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final trimmed = line.trimLeft();

      if (trimmed.startsWith('```') || trimmed.startsWith('~~~')) {
        fence = !fence;
        spans.add(TextSpan(
          text: line,
          style: base.copyWith(color: Palette.blue),
        ));
      } else if (fence) {
        spans.add(TextSpan(
          text: line,
          style: base.copyWith(color: sp.dark ? const Color(0xFFFFB27F) : const Color(0xFFB4410B)),
        ));
      } else {
        spans.addAll(_line(line, base, sp));
      }
      if (i < lines.length - 1) spans.add(TextSpan(text: '\n', style: base));
    }
    return TextSpan(style: base, children: spans);
  }

  List<InlineSpan> _line(String line, TextStyle base, SP sp) {
    if (line.isEmpty) return const [];

    final h = _heading.firstMatch(line);
    if (h != null) {
      final level = h.group(2)!.length;
      final c = level == 1 ? Palette.blue : Palette.teal;
      return [TextSpan(text: line, style: _w(base.copyWith(color: c), 700))];
    }

    if (_rule.hasMatch(line)) {
      return [TextSpan(text: line, style: base.copyWith(color: sp.inkDim))];
    }

    final q = _quote.firstMatch(line);
    if (q != null) {
      return [
        TextSpan(text: q.group(1)),
        TextSpan(
          text: q.group(2),
          style: _w(base.copyWith(color: Palette.orange), 700),
        ),
        TextSpan(text: q.group(3)),
        ..._inline(q.group(4)!, base.copyWith(color: sp.inkDim), sp),
      ];
    }

    final l = _list.firstMatch(line);
    if (l != null) {
      return [
        TextSpan(text: l.group(1)),
        TextSpan(
          text: l.group(2),
          style: _w(base.copyWith(color: Palette.orange), 700),
        ),
        TextSpan(text: l.group(3)),
        if (l.group(4) != null)
          TextSpan(
            text: l.group(4),
            style: _w(base.copyWith(color: Palette.blue), 600),
          ),
        ..._inline(l.group(5)!, base, sp),
      ];
    }

    return _inline(line, base, sp);
  }

  List<InlineSpan> _inline(String s, TextStyle base, SP sp) {
    final out = <InlineSpan>[];
    var last = 0;
    for (final m in _inlineRe.allMatches(s)) {
      if (m.start > last) {
        out.add(TextSpan(text: s.substring(last, m.start), style: base));
      }
      final t = m.group(0)!;
      if (m.group(1) != null || m.group(2) != null) {
        out.add(TextSpan(text: t, style: _w(base, 700)));
      } else if (m.group(3) != null || m.group(4) != null) {
        out.add(TextSpan(text: t, style: base.copyWith(fontStyle: FontStyle.italic)));
      } else if (m.group(5) != null) {
        out.add(TextSpan(
          text: t,
          style: base.copyWith(
            color: sp.dark ? const Color(0xFFFFB27F) : const Color(0xFFB4410B),
            backgroundColor: Palette.orange.withValues(alpha: 0.12),
          ),
        ));
      } else {
        final lm = _linkRe.firstMatch(t);
        if (lm == null) {
          out.add(TextSpan(text: t, style: base));
        } else {
          final dim = base.copyWith(color: sp.inkDim);
          out.addAll([
            TextSpan(text: lm.group(1), style: dim),
            TextSpan(text: lm.group(2), style: base.copyWith(color: Palette.teal)),
            TextSpan(text: lm.group(3), style: dim),
            TextSpan(text: lm.group(4), style: dim),
            TextSpan(text: lm.group(5), style: dim),
          ]);
        }
      }
      last = m.end;
    }
    if (last < s.length) out.add(TextSpan(text: s.substring(last), style: base));
    return out;
  }
}
