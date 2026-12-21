import 'package:flutter/services.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../markdown/md_actions.dart';
import '../models/doc.dart';
import '../markdown/md_view.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../utils/insets.dart';
import '../widgets/buttons.dart';
import '../widgets/dialogs.dart';
import '../widgets/messages.dart';
import '../widgets/paper_screen.dart';
import '../widgets/sharp_box.dart';
import '../navigation/nav.dart';
import 'export_screen.dart';

/// One screen, two modes: a clean reader and a plain writing surface.
class DocScreen extends StatefulWidget {
  const DocScreen({super.key, required this.docId, this.startEditing = false});
  final String docId;
  final bool startEditing;

  @override
  State<DocScreen> createState() => _DocScreenState();
}

class _DocScreenState extends State<DocScreen> {
  late final AppState _app;
  late final TextEditingController _c;
  final _focus = FocusNode();
  final _undo = UndoHistoryController();
  final _scroll = ScrollController();
  final _outline = ValueNotifier<List<OutlineItem>>(const []);
  late bool _editing;
  String _last = '';

  @override
  void initState() {
    super.initState();
    _app = context.read<AppState>();
    _last = _app.byId(widget.docId)?.content ?? '';
    _c = TextEditingController(text: _last)..addListener(_onChange);
    _editing = widget.startEditing;
    if (_editing) _focusSoon();
  }

  void _focusSoon() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _editing) _focus.requestFocus();
    });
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
    Future.microtask(() {
      app.discardIfEmpty(id);
      app.flush();
    });
    _c.dispose();
    _focus.dispose();
    _undo.dispose();
    _scroll.dispose();
    _outline.dispose();
    super.dispose();
  }

  void _setEditing(bool v) {
    if (v == _editing) return;
    if (v) {
      final d = _app.byId(widget.docId);
      if (d != null && d.content != _c.text) {
        _last = d.content;
        _c.text = d.content; // reader may have toggled a checkbox
      }
    } else {
      FocusManager.instance.primaryFocus?.unfocus();
    }
    setState(() => _editing = v);
    if (v) _focusSoon();
  }

  Future<void> _menu(String v) async {
    final d = _app.byId(widget.docId);
    if (d == null) return;
    switch (v) {
      case 'outline':
        _showOutline();
      case 'pin':
        _app.togglePin(d.id);
      case 'rename':
        final t = await showTextPrompt(context, title: 'Rename', initial: d.title, action: 'Save');
        if (t != null) _app.rename(d.id, t);
      case 'copy':
        await Clipboard.setData(ClipboardData(text: d.content));
        showGlobalMessage('Markdown copied');
      case 'duplicate':
        final copy = _app.duplicate(d.id);
        if (copy != null && mounted) {
          Nav.openDoc(context, copy, replace: true);
        }
      case 'export':
        FocusManager.instance.primaryFocus?.unfocus();
        if (mounted) Nav.push(context, ExportScreen(docId: d.id));
      case 'remove':
        final ok = await showConfirm(
          context,
          title: d.isFile ? 'Remove from Sharp Paper?' : 'Delete "${d.title}"?',
          message: d.isFile
              ? 'The file stays on your device. It just leaves your recent list.'
              : 'This document will be deleted from your device.',
          action: d.isFile ? 'Remove' : 'Delete',
        );
        if (ok && mounted) {
          _app.remove(d.id);
          Navigator.of(context).pop();
        }
    }
  }

  void _showOutline() {
    final items = _outline.value;
    if (items.isEmpty) return;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        final sp = SP.of(ctx);
        return Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.7),
          padding: EdgeInsets.fromLTRB(20, 18, 20, 12 + safeInsets(ctx).bottom),
          decoration: BoxDecoration(
            color: sp.surface,
            border: Border(top: BorderSide(color: sp.border, width: 2)),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Outline', style: ui(20, w: 800, color: sp.ink)),
              const SizedBox(height: 8),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final it in items)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          Navigator.pop(ctx);
                          final c = it.key.currentContext;
                          if (c != null) {
                            Scrollable.ensureVisible(
                              c,
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                              alignment: 0.04,
                            );
                          }
                        },
                        child: Padding(
                          padding: EdgeInsets.fromLTRB((it.level - 1).clamp(0, 4) * 16.0, 11, 0, 11),
                          child: Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                color: it.level <= 1 ? Palette.orange : Palette.teal,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  it.text,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: ui(it.level <= 1 ? 17 : 16, w: it.level <= 2 ? 700 : 500, color: sp.ink),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    final app = context.watch<AppState>();
    final doc = app.byId(widget.docId);

    return PaperScreen(
      header: _header(sp, doc),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 160),
        switchInCurve: Curves.easeOut,
        child: _editing
            ? KeyedSubtree(key: const ValueKey('edit'), child: _editor(sp, app))
            : KeyedSubtree(key: const ValueKey('read'), child: _reader(sp, app)),
      ),
      footer: _editing ? _toolbar(sp) : null,
    );
  }

  // ---- header ------------------------------------------------------------

  Widget _header(SP sp, Doc? doc) {
    final words = doc?.words ?? 0;
    final sub = _editing
        ? 'Editing'
        : (words == 0 ? 'Empty' : '$words words · ${doc!.readMinutes} min read');
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            const BackBtn(),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doc?.title ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ui(17, w: 800, color: sp.ink, ls: -0.2),
                  ),
                  Text(sub, style: ui(12.5, w: 500, color: sp.inkDim)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SquareButton(
              onTap: () => _setEditing(!_editing),
              child: Icon(
                _editing ? IconsaxPlusBroken.eye : IconsaxPlusBroken.edit_2,
                size: 21,
                color: sp.ink,
              ),
            ),
            const SizedBox(width: 10),
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              offset: const Offset(0, 48),
              onSelected: _menu,
              itemBuilder: (_) => [
                if (!_editing && _outline.value.isNotEmpty)
                  const PopupMenuItem(value: 'outline', child: Text('Outline')),
                PopupMenuItem(value: 'pin', child: Text(doc?.pinned == true ? 'Unpin' : 'Pin')),
                const PopupMenuItem(value: 'rename', child: Text('Rename')),
                const PopupMenuItem(value: 'copy', child: Text('Copy Markdown')),
                const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                const PopupMenuItem(value: 'export', child: Text('Export…')),
                PopupMenuItem(
                  value: 'remove',
                  child: Text(doc?.isFile == true ? 'Remove from app' : 'Delete'),
                ),
              ],
              child: SquareButton(
                onTap: null,
                child: DotsIcon(color: sp.ink, size: 4.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- reader ------------------------------------------------------------

  Widget _reader(SP sp, AppState app) {
    final doc = app.byId(widget.docId);
    final empty = doc == null || doc.content.trim().isEmpty;
    final ins = safeInsets(context);

    return Stack(
      children: [
        if (empty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(IconsaxPlusBroken.document_text, size: 56, color: sp.inkDim),
                  const SizedBox(height: 14),
                  Text('Nothing here yet', style: ui(20, w: 800, color: sp.ink)),
                  const SizedBox(height: 6),
                  Text('Tap Edit to start writing.',
                      style: ui(16, w: 500, color: sp.inkDim)),
                ],
              ),
            ),
          )
        else
          SelectionArea(
            child: SingleChildScrollView(
              controller: _scroll,
              padding: EdgeInsets.fromLTRB(24, 14, 24, 120 + ins.bottom),
              child: MdView(
                data: doc.content,
                fontScale: app.settings.scale,
                outline: _outline,
                onToggleTask: (i) => context.read<AppState>().toggleTask(widget.docId, i),
              ),
            ),
          ),
        Positioned(
          right: 22,
          bottom: 20 + ins.bottom,
          child: SharpBox(
            onTap: () => _setEditing(true),
            height: 54,
            radius: 6,
            color: Palette.orange,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(IconsaxPlusBroken.edit_2, size: 22, color: Colors.white),
                const SizedBox(width: 10),
                Text('Edit', style: ui(17, w: 700, color: Colors.white)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---- editor ------------------------------------------------------------

  Widget _editor(SP sp, AppState app) {
    final size = 17.5 * app.settings.scale;
    final style = ui(size, w: 500, color: sp.ink, h: 1.65);
    return TextField(
      controller: _c,
      focusNode: _focus,
      undoController: _undo,
      expands: true,
      maxLines: null,
      minLines: null,
      textAlignVertical: TextAlignVertical.top,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
      spellCheckConfiguration: app.settings.spellCheck ? const SpellCheckConfiguration() : null,
      style: style,
      cursorColor: Palette.orange,
      cursorWidth: 2.5,
      scrollPadding: const EdgeInsets.only(bottom: 90),
      decoration: InputDecoration(
        border: InputBorder.none,
        contentPadding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
        hintText: 'Start writing…',
        hintStyle: style.copyWith(color: sp.inkDim.withValues(alpha: 0.55)),
      ),
    );
  }

  Widget _toolbar(SP sp) {
    final pad = bottomPad(context, keyboardGap: 10);

    Widget btn(Widget child, VoidCallback? onTap) => Padding(
          padding: const EdgeInsets.only(right: 12),
          child: SquareButton(size: 46, onTap: onTap, child: child),
        );
    void act(VoidCallback f) {
      f();
      _focus.requestFocus();
    }

    Widget glyph(String t, {int w = 800, FontStyle? style}) =>
        Text(t, style: ui(19, w: w, color: sp.ink, style: style));

    return Container(
      color: sp.bg,
      padding: EdgeInsets.fromLTRB(24, 10, 12, 10 + pad),
      child: ValueListenableBuilder<UndoHistoryValue>(
        valueListenable: _undo,
        builder: (_, u, __) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              btn(
                Icon(IconsaxPlusBroken.undo, size: 21, color: u.canUndo ? sp.ink : sp.inkDim.withValues(alpha: 0.4)),
                u.canUndo ? () => act(_undo.undo) : null,
              ),
              btn(
                Icon(IconsaxPlusBroken.redo, size: 21, color: u.canRedo ? sp.ink : sp.inkDim.withValues(alpha: 0.4)),
                u.canRedo ? () => act(_undo.redo) : null,
              ),
              btn(glyph('B'), () => act(() => MdActions.wrap(_c, '**', '**', placeholder: 'bold'))),
              btn(glyph('I', w: 600, style: FontStyle.italic),
                  () => act(() => MdActions.wrap(_c, '*', '*', placeholder: 'italic'))),
              btn(glyph('H', w: 800), () => act(() => MdActions.linePrefix(_c, '## '))),
              btn(glyph('•', w: 800), () => act(() => MdActions.linePrefix(_c, '- '))),
              btn(Icon(IconsaxPlusBroken.task_square, size: 21, color: sp.ink),
                  () => act(() => MdActions.linePrefix(_c, '- [ ] '))),
              btn(Icon(IconsaxPlusBroken.link, size: 21, color: sp.ink), () => act(() => MdActions.link(_c))),
              btn(Icon(IconsaxPlusBroken.gallery, size: 21, color: sp.ink), () => act(() => MdActions.image(_c))),
              btn(DotsIcon(vertical: false, color: sp.ink, size: 4.5), _more),
            ],
          ),
        ),
      ),
    );
  }

  void _more() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _MoreSheet(
        onPick: (fn) {
          Navigator.pop(ctx);
          fn(_c);
          _focus.requestFocus();
        },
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
                        padding: const EdgeInsets.all(10),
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
                              child: Text(it.$1, style: ui(14, w: 800, color: Palette.orange)),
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
