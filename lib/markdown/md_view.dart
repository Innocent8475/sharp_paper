import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:url_launcher/url_launcher.dart';

import '../theme/tokens.dart';
import '../theme/type.dart';

/// Renders Markdown with the Sharp Paper typography.
class MdView extends StatefulWidget {
  const MdView({
    super.key,
    required this.data,
    this.onToggleTask,
    this.colors,
    this.fontScale = 1,
  });

  final String data;

  /// Called with the index (document order) of a tapped task checkbox.
  final ValueChanged<int>? onToggleTask;

  /// Force a token set (used by the image export so it is always "paper").
  final SP? colors;
  final double fontScale;

  @override
  State<MdView> createState() => _MdViewState();
}

class _Block {
  final Widget w;
  final double top;
  _Block(this.w, [this.top = 14]);
}

class _MdViewState extends State<MdView> {
  final List<TapGestureRecognizer> _rec = [];
  int _task = 0;
  late SP _sp;

  @override
  void dispose() {
    for (final r in _rec) {
      r.dispose();
    }
    super.dispose();
  }

  double get _k => widget.fontScale;

  TextStyle get _body => ui(18 * _k, w: 500, color: _sp.ink, h: 1.55);

  @override
  Widget build(BuildContext context) {
    _sp = widget.colors ?? SP.of(context);
    final old = List<TapGestureRecognizer>.of(_rec);
    _rec.clear();
    if (old.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final r in old) {
          r.dispose();
        }
      });
    }
    _task = 0;

    final doc = md.Document(
      extensionSet: md.ExtensionSet.gitHubFlavored,
      encodeHtml: false,
    );
    final nodes = doc.parseLines(
      widget.data.replaceAll('\r\n', '\n').split('\n'),
    );
    final blocks = _blocks(nodes);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < blocks.length; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : blocks[i].top),
            child: blocks[i].w,
          ),
      ],
    );
  }

  // ---- blocks ------------------------------------------------------------

  static const _blockTags = {
    'p', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'ul', 'ol', 'pre', //
    'blockquote', 'hr', 'table', 'section', 'div',
  };

  List<_Block> _blocks(List<md.Node> nodes, {TextStyle? style}) {
    final out = <_Block>[];
    var run = <md.Node>[];

    void flush() {
      if (run.isEmpty) return;
      final spans = _inline(run, style ?? _body);
      run = [];
      if (spans.isEmpty) return;
      out.add(_Block(Text.rich(TextSpan(children: spans), style: style ?? _body)));
    }

    for (final n in nodes) {
      if (n is md.Element && _blockTags.contains(n.tag)) {
        flush();
        out.addAll(_block(n, style));
      } else {
        run.add(n);
      }
    }
    flush();
    return out;
  }

  List<_Block> _block(md.Element e, TextStyle? style) {
    final tag = e.tag;
    switch (tag) {
      case 'p':
        final s = style ?? _body;
        return [
          _Block(Text.rich(
            TextSpan(children: _inline(e.children ?? [], s)),
            style: s,
          )),
        ];
      case 'h1':
      case 'h2':
      case 'h3':
      case 'h4':
      case 'h5':
      case 'h6':
        return [_heading(e)];
      case 'ul':
      case 'ol':
        return [_Block(_list(e, tag == 'ol'), 10)];
      case 'pre':
        return [_Block(_pre(e), 16)];
      case 'blockquote':
        return [_Block(_quote(e), 16)];
      case 'hr':
        return [
          _Block(Container(height: 2, color: _sp.ink.withValues(alpha: 0.85)), 22),
        ];
      case 'table':
        return [_Block(_table(e), 16)];
      default:
        return _blocks(e.children ?? [], style: style);
    }
  }

  _Block _heading(md.Element e) {
    final level = int.parse(e.tag.substring(1));
    final styles = <int, (double, int, Color, double)>{
      1: (36, 800, _sp.ink, 26),
      2: (27, 800, Palette.teal, 22),
      3: (21, 700, _sp.ink, 20),
      4: (18, 700, _sp.ink, 18),
      5: (16, 700, _sp.inkDim, 16),
      6: (15, 700, _sp.inkDim, 16),
    };
    final (size, weight, color, top) = styles[level]!;
    final s = ui(size * _k,
        w: weight, color: color, h: level == 1 ? 1.1 : 1.2, ls: level <= 2 ? -0.6 : -0.2);
    return _Block(
      Text.rich(TextSpan(children: _inline(e.children ?? [], s)), style: s),
      top,
    );
  }

  Widget _quote(md.Element e) {
    final inner = _blocks(
      e.children ?? [],
      style: _body.copyWith(color: _sp.inkDim, fontStyle: FontStyle.italic),
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
      decoration: BoxDecoration(
        color: Palette.orange.withValues(alpha: 0.09),
        border: const Border(left: BorderSide(color: Palette.orange, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < inner.length; i++)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : inner[i].top),
              child: inner[i].w,
            ),
        ],
      ),
    );
  }

  // ---- lists -------------------------------------------------------------

  Widget _list(md.Element e, bool ordered) {
    final items = (e.children ?? [])
        .whereType<md.Element>()
        .where((x) => x.tag == 'li')
        .toList();
    var n = int.tryParse(e.attributes['start'] ?? '') ?? 1;
    final rows = <Widget>[];

    for (final li in items) {
      final (checked, rest) = _extractTask(li.children ?? []);
      final taskIndex = checked != null ? _task++ : -1;
      final content = _blocks(rest);

      Widget marker;
      if (checked != null) {
        marker = _CheckBox(
          checked: checked,
          sp: _sp,
          size: 22 * _k,
          onTap: widget.onToggleTask == null
              ? null
              : () => widget.onToggleTask!(taskIndex),
        );
      } else if (ordered) {
        marker = SizedBox(
          width: 28 * _k,
          child: Text('${n++}.',
              style: ui(18 * _k, w: 700, color: _sp.ink, h: 1.55)),
        );
      } else {
        marker = SizedBox(
          width: 20 * _k,
          height: 18 * _k * 1.55,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 7 * _k,
              height: 7 * _k,
              color: Palette.orange,
            ),
          ),
        );
      }

      rows.add(Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (checked != null)
              Padding(
                padding: EdgeInsets.only(top: 3 * _k, right: 12),
                child: marker,
              )
            else
              marker,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < content.length; i++)
                    Padding(
                      padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
                      child: content[i].w,
                    ),
                ],
              ),
            ),
          ],
        ),
      ));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows);
  }

  (bool?, List<md.Node>) _extractTask(List<md.Node> nodes) {
    bool? checked;
    final rest = <md.Node>[];
    for (final n in nodes) {
      if (n is md.Element &&
          n.tag == 'input' &&
          n.attributes['type'] == 'checkbox') {
        checked = n.attributes.containsKey('checked');
        continue;
      }
      if (n is md.Element && n.tag == 'p' && n.children != null) {
        final r = _extractTask(n.children!);
        if (r.$1 != null) {
          checked = r.$1;
          rest.add(md.Element('p', r.$2));
          continue;
        }
      }
      rest.add(n);
    }
    if (checked != null && rest.isNotEmpty) {
      final first = rest.first;
      if (first is md.Text) {
        rest[0] = md.Text(first.text.trimLeft());
      } else if (first is md.Element &&
          first.tag == 'p' &&
          (first.children?.isNotEmpty ?? false) &&
          first.children!.first is md.Text) {
        final t = first.children!.first as md.Text;
        final kids = [...first.children!];
        kids[0] = md.Text(t.text.trimLeft());
        rest[0] = md.Element('p', kids);
      }
    }
    return (checked, rest);
  }

  // ---- code --------------------------------------------------------------

  Widget _pre(md.Element e) {
    final code = (e.children?.isNotEmpty ?? false) ? e.children!.first : null;
    var text = code is md.Element ? code.textContent : e.textContent;
    text = text.replaceAll(RegExp(r'\n+$'), '');
    final s = mono(15.5 * _k, color: Palette.paper, h: 1.55);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Palette.navy,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _sp.dark ? const Color(0xFF2A3754) : Palette.navy,
          width: 2,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Text.rich(TextSpan(children: _highlight(text, s)), style: s),
      ),
    );
  }

  static final _codeRe = RegExp(
    r'''("(?:[^"\\\n]|\\.)*"|'(?:[^'\\\n]|\\.)*'|`(?:[^`\\\n]|\\.)*`)|(//.*)|(\b\d+(?:\.\d+)?\b)|(\b(?:const|let|var|function|return|if|else|for|while|import|from|export|class|new|true|false|null|def|async|await|final|void)\b)''',
  );

  List<InlineSpan> _highlight(String text, TextStyle s) {
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in _codeRe.allMatches(text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: text.substring(last, m.start)));
      }
      Color c;
      if (m.group(1) != null) {
        c = const Color(0xFFF7C948);
      } else if (m.group(2) != null) {
        c = const Color(0xFF7C88A6);
      } else if (m.group(3) != null) {
        c = const Color(0xFFFF9A5C);
      } else {
        c = const Color(0xFF5FD4C4);
      }
      spans.add(TextSpan(text: m.group(0), style: s.copyWith(color: c)));
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return spans;
  }

  // ---- tables ------------------------------------------------------------

  Widget _table(md.Element e) {
    final rows = <TableRow>[];
    void collect(md.Element section, bool head) {
      for (final tr in (section.children ?? []).whereType<md.Element>()) {
        if (tr.tag != 'tr') continue;
        final cells = (tr.children ?? []).whereType<md.Element>().map((c) {
          final s = ui(16 * _k, w: head ? 800 : 500, color: _sp.ink, h: 1.4);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Text.rich(
              TextSpan(children: _inline(c.children ?? [], s)),
              style: s,
            ),
          );
        }).toList();
        rows.add(TableRow(
          decoration: head ? BoxDecoration(color: _sp.tint) : null,
          children: cells,
        ));
      }
    }

    for (final part in (e.children ?? []).whereType<md.Element>()) {
      if (part.tag == 'thead') collect(part, true);
      if (part.tag == 'tbody') collect(part, false);
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    final cols = rows.first.children.length;
    for (var i = 0; i < rows.length; i++) {
      final missing = cols - rows[i].children.length;
      if (missing > 0) {
        rows[i] = TableRow(
          decoration: rows[i].decoration,
          children: [...rows[i].children, for (var k = 0; k < missing; k++) const SizedBox()],
        );
      }
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        border: TableBorder.all(color: _sp.ink, width: 1.5),
        children: rows,
      ),
    );
  }

  // ---- inline ------------------------------------------------------------

  List<InlineSpan> _inline(List<md.Node> nodes, TextStyle s) {
    final out = <InlineSpan>[];
    for (final n in nodes) {
      if (n is md.Text) {
        out.add(TextSpan(text: n.text.replaceAll('\n', ' '), style: s));
      } else if (n is md.Element) {
        switch (n.tag) {
          case 'strong':
            out.add(TextSpan(
              style: s.copyWith(
                fontWeight: FontWeight.w800,
                fontVariations: const [FontVariation('wght', 800)],
              ),
              children: _inline(n.children ?? [], s),
            ));
          case 'em':
            out.add(TextSpan(
              style: s.copyWith(fontStyle: FontStyle.italic),
              children: _inline(n.children ?? [], s),
            ));
          case 'del':
            out.add(TextSpan(
              style: s.copyWith(decoration: TextDecoration.lineThrough),
              children: _inline(n.children ?? [], s),
            ));
          case 'code':
            out.add(TextSpan(
              text: n.textContent,
              style: mono(
                (s.fontSize ?? 18) * 0.86,
                w: 500,
                color: _sp.dark ? const Color(0xFFFFB27F) : const Color(0xFFC2480C),
                bg: Palette.orange.withValues(alpha: 0.13),
              ),
            ));
          case 'a':
            final href = n.attributes['href'];
            TapGestureRecognizer? r;
            if (href != null && href.isNotEmpty) {
              r = TapGestureRecognizer()
                ..onTap = () => launchUrl(
                      Uri.parse(href),
                      mode: LaunchMode.externalApplication,
                    );
              _rec.add(r);
            }
            out.add(TextSpan(
              recognizer: r,
              style: s.copyWith(
                color: Palette.teal,
                decoration: TextDecoration.underline,
                decorationColor: Palette.teal,
                fontWeight: FontWeight.w700,
                fontVariations: const [FontVariation('wght', 700)],
              ),
              children: _inline(n.children ?? [], s),
            ));
          case 'img':
            out.add(WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: _image(n.attributes['src'] ?? '', n.attributes['alt'] ?? ''),
            ));
          case 'br':
            out.add(TextSpan(text: '\n', style: s));
          case 'input':
            break;
          default:
            out.addAll(_inline(n.children ?? [], s));
        }
      }
    }
    return out;
  }

  Widget _image(String src, String alt) {
    if (!src.startsWith('http')) return _imageFallback(alt.isEmpty ? src : alt);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.network(
          src,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _imageFallback(alt.isEmpty ? src : alt),
        ),
      ),
    );
  }

  Widget _imageFallback(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: _sp.tint,
          border: Border.all(color: _sp.ink.withValues(alpha: 0.5), width: 1.5),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(IconsaxPlusBroken.gallery, size: 18, color: _sp.inkDim),
            const SizedBox(width: 8),
            Flexible(
              child: Text(label,
                  style: ui(14 * _k, w: 600, color: _sp.inkDim),
                  overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      );
}

class _CheckBox extends StatelessWidget {
  const _CheckBox({
    required this.checked,
    required this.sp,
    required this.size,
    this.onTap,
  });

  final bool checked;
  final SP sp;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: checked ? Palette.orange : Colors.transparent,
          border: Border.all(
            color: checked ? Palette.orange : sp.ink.withValues(alpha: 0.7),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: checked
            ? Icon(IconsaxPlusBroken.check, size: size * 0.78, color: Colors.white)
            : null,
      ),
    );
  }
}
