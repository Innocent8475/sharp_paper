import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:provider/provider.dart';

import '../markdown/md_actions.dart';
import '../markdown/md_controller.dart';
import '../navigation/nav.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../utils/insets.dart';
import '../widgets/buttons.dart';
import '../widgets/paper_screen.dart';
import '../widgets/sharp_box.dart';
import 'preview_screen.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, required this.docId});
  final String docId;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  static const _fs = 17.0;
  static const _lh = 1.75;

  late final AppState _app;
  late final MdEditingController _c;
  final _focus = FocusNode();
  final _scroll = ScrollController();
  String _last = '';

  @override
  void initState() {
    super.initState();
    _app = context.read<AppState>();
    _last = _app.byId(widget.docId)?.content ?? '';
    _c = MdEditingController(text: _last)..addListener(_onChange);
    if (_last.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  void _onChange() {
    if (_c.text != _last) {
      _last = _c.text;
      _app.updateContent(widget.docId, _last);
    }
  }

  @override
  void dispose() {
    final id = widget.docId;
    final app = _app;
    Future.microtask(() => app.discardIfEmpty(id));
    _c.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _openPreview() {
    FocusManager.instance.primaryFocus?.unfocus();
    Nav.push(context, PreviewScreen(docId: widget.docId));
  }

  void _after(VoidCallback f) {
    f();
    _focus.requestFocus();
  }

  void _more() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _MoreSheet(
        onPick: (fn) {
          Navigator.pop(ctx);
          _after(() => fn(_c));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    final app = context.watch<AppState>();
    final doc = app.byId(widget.docId);
    _c.colors = sp;
    final lineNumbers = app.settings.lineNumbers;

    return PaperScreen(
      header: TopBar(
        leading: const BackBtn(),
        title: BarTitle(doc?.title ?? ''),
        trailing: SquareButton(
          onTap: _openPreview,
          child: Icon(IconsaxPlusBroken.eye, size: 22, color: sp.ink),
        ),
      ),
      body: _editor(sp, lineNumbers),
      footer: _toolbar(sp),
    );
  }

  Widget _editor(SP sp, bool lineNumbers) {
    return LayoutBuilder(builder: (context, box) {
      const padH = 24.0;
      const gutterW = 38.0;
      const padTop = 10.0;
      const padBottom = 24.0;
      final style = mono(_fs, color: sp.ink, h: _lh);
      const strut = StrutStyle(
        fontFamily: 'JetBrainsMono',
        fontSize: _fs,
        height: _lh,
        forceStrutHeight: true,
      );
      final textW = box.maxWidth - padH * 2 - (lineNumbers ? gutterW : 0);

      final field = TextField(
        controller: _c,
        focusNode: _focus,
        maxLines: null,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        style: style,
        strutStyle: strut,
        cursorColor: Palette.orange,
        cursorWidth: 2,
        scrollPadding: const EdgeInsets.only(bottom: 90),
        decoration: InputDecoration(
          isCollapsed: true,
          border: InputBorder.none,
          hintText: 'Start writing in Markdown…',
          hintStyle: style.copyWith(color: sp.inkDim.withValues(alpha: 0.6)),
        ),
      );

      return SingleChildScrollView(
        controller: _scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(padH, padTop, padH, padBottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(0, box.maxHeight - padTop - padBottom),
          ),
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              if (!_focus.hasFocus) {
                _c.selection = TextSelection.collapsed(offset: _c.text.length);
                _focus.requestFocus();
              }
            },
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (lineNumbers)
                  SizedBox(
                    width: gutterW,
                    child: ListenableBuilder(
                      listenable: _c,
                      builder: (_, __) => _gutter(sp, style, strut, textW - 3),
                    ),
                  ),
                Expanded(child: field),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _gutter(SP sp, TextStyle style, StrutStyle strut, double width) {
    final lines = _c.text.split('\n');
    final lineH = _fs * _lh;
    final numStyle = mono(12.5, w: 500, color: sp.inkDim.withValues(alpha: 0.8), h: _lh * _fs / 12.5);
    final kids = <Widget>[];
    for (var i = 0; i < lines.length; i++) {
      final tp = TextPainter(
        text: TextSpan(text: lines[i].isEmpty ? ' ' : lines[i], style: style),
        strutStyle: strut,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: math.max(20, width));
      final n = math.max(1, tp.computeLineMetrics().length);
      tp.dispose();
      kids.add(SizedBox(
        height: n * lineH,
        child: Align(
          alignment: Alignment.topLeft,
          child: Text('${i + 1}', style: numStyle),
        ),
      ));
    }
    return Column(children: kids);
  }

  Widget _toolbar(SP sp) {
    final pad = bottomPad(context, keyboardGap: 10);
    return Container(
      color: sp.bg,
      padding: EdgeInsets.fromLTRB(24, 10, 24, 10 + pad),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SquareButton(
            size: 50,
            onTap: () => _after(() => MdActions.wrap(_c, '**', '**', placeholder: 'bold')),
            child: Text('B', style: ui(21, w: 800, color: sp.ink)),
          ),
          SquareButton(
            size: 50,
            onTap: () => _after(() => MdActions.wrap(_c, '*', '*', placeholder: 'italic')),
            child: Text('I', style: ui(21, w: 600, color: sp.ink, style: FontStyle.italic)),
          ),
          SquareButton(
            size: 50,
            onTap: () => _after(() => MdActions.link(_c)),
            child: Icon(IconsaxPlusBroken.link, size: 22, color: sp.ink),
          ),
          SquareButton(
            size: 50,
            onTap: () => _after(() => MdActions.image(_c)),
            child: Icon(IconsaxPlusBroken.gallery, size: 22, color: sp.ink),
          ),
          SquareButton(
            size: 50,
            onTap: _more,
            child: DotsIcon(vertical: false, color: sp.ink, size: 4.5),
          ),
        ],
      ),
    );
  }
}

class _MoreSheet extends StatelessWidget {
  const _MoreSheet({required this.onPick});
  final void Function(void Function(TextEditingController c) fn) onPick;

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    final items = <(String, String, void Function(TextEditingController))>[
      ('H1', 'Heading 1', (c) => MdActions.linePrefix(c, '# ')),
      ('H2', 'Heading 2', (c) => MdActions.linePrefix(c, '## ')),
      ('H3', 'Heading 3', (c) => MdActions.linePrefix(c, '### ')),
      ('•', 'Bulleted list', (c) => MdActions.linePrefix(c, '- ')),
      ('1.', 'Numbered list', (c) => MdActions.linePrefix(c, '', numbered: true)),
      ('☐', 'Task list', (c) => MdActions.linePrefix(c, '- [ ] ')),
      ('>', 'Quote', (c) => MdActions.linePrefix(c, '> ')),
      ('</>', 'Code block', (c) => MdActions.block(c, '```\ncode\n```', caretBack: 4)),
      ('`', 'Inline code', (c) => MdActions.wrap(c, '`', '`', placeholder: 'code')),
      ('S', 'Strikethrough', (c) => MdActions.wrap(c, '~~', '~~', placeholder: 'text')),
      ('—', 'Divider', (c) => MdActions.block(c, '---')),
      ('▦', 'Table', (c) => MdActions.block(c, '| Column | Column |\n| --- | --- |\n| Cell | Cell |')),
    ];
    return Container(
      padding: EdgeInsets.fromLTRB(20, 18, 20, 16 + safeInsets(context).bottom),
      decoration: BoxDecoration(
        color: sp.surface,
        border: Border(top: BorderSide(color: sp.border, width: 2)),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Insert', style: ui(20, w: 800, color: sp.ink)),
          const SizedBox(height: 12),
          Flexible(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final it in items)
                    SizedBox(
                      width: (MediaQuery.sizeOf(context).width - 40 - 12) / 2,
                      child: SharpBox(
                        onTap: () => onPick(it.$3),
                        radius: 6,
                        shadow: const Offset(2, 2),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: sp.tint,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(it.$1, style: mono(14, w: 700, color: Palette.orange)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(it.$2,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: ui(14.5, w: 600, color: sp.ink)),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
