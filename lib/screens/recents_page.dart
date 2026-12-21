import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/doc.dart';
import '../navigation/nav.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../utils/format.dart';
import '../utils/insets.dart';
import '../widgets/buttons.dart';
import '../widgets/dialogs.dart';
import '../widgets/doc_art.dart';
import '../widgets/paper_screen.dart';
import '../widgets/sharp_box.dart';
import 'export_screen.dart';
import 'stats_screen.dart';

/// Home tab: pinned and recent documents.
class RecentsPage extends StatefulWidget {
  const RecentsPage({super.key});

  @override
  State<RecentsPage> createState() => _RecentsPageState();
}

class _RecentsPageState extends State<RecentsPage> {
  bool _searching = false;
  final _q = TextEditingController();

  static const _icons = [
    IconsaxPlusBroken.document_text,
    IconsaxPlusBroken.note_text,
    IconsaxPlusBroken.document_normal,
    IconsaxPlusBroken.text_block,
  ];

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _open(Doc d) async {
    if (d.isFile) {
      await Nav.openPath(context, d.path!);
    } else {
      Nav.openDoc(context, d);
    }
  }

  Future<void> _menu(String v, Doc d) async {
    final app = context.read<AppState>();
    switch (v) {
      case 'open':
        await _open(d);
      case 'pin':
        app.togglePin(d.id);
      case 'rename':
        final t = await showTextPrompt(context, title: 'Rename', initial: d.title, action: 'Save');
        if (t != null) app.rename(d.id, t);
      case 'export':
        if (d.isFile) await app.hydrate(d);
        if (mounted) Nav.push(context, ExportScreen(docId: d.id));
      case 'remove':
        final ok = await showConfirm(
          context,
          title: d.isFile ? 'Remove from Sharp Paper?' : 'Delete "${d.title}"?',
          message: d.isFile
              ? 'The file stays on your device. It just leaves this list.'
              : 'This document will be deleted from your device.',
          action: d.isFile ? 'Remove' : 'Delete',
        );
        if (ok) app.remove(d.id);
    }
  }

  void _add() {
    final sp = SP.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.fromLTRB(20, 18, 20, 18 + safeInsets(ctx).bottom),
        decoration: BoxDecoration(
          color: sp.surface,
          border: Border(top: BorderSide(color: sp.border, width: 2)),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SharpButton(
              label: 'New document',
              icon: const Icon(IconsaxPlusBroken.add, size: 22, color: Palette.yellow),
              onTap: () {
                Navigator.pop(ctx);
                Nav.newDoc(context);
              },
            ),
            const SizedBox(height: 14),
            SharpButton(
              label: 'Open file from device',
              kind: BtnKind.outline,
              icon: Icon(IconsaxPlusBroken.folder_open, size: 22, color: sp.ink),
              onTap: () {
                Navigator.pop(ctx);
                Nav.importFiles(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    final app = context.watch<AppState>();
    final q = _q.text.trim().toLowerCase();
    final all = app.recents;
    final docs = q.isEmpty
        ? all
        : all.where((d) => d.title.toLowerCase().contains(q) || (d.loaded && d.content.toLowerCase().contains(q))).toList();

    return PaperScreen(
      resizeForKeyboard: false,
      header: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
        child: SizedBox(
          height: 44,
          child: _searching
              ? Row(
                  children: [
                    Expanded(
                      child: SharpBox(
                        height: 40,
                        radius: 6,
                        shadow: const Offset(2, 2),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: TextField(
                          controller: _q,
                          autofocus: true,
                          onChanged: (_) => setState(() {}),
                          style: ui(16, w: 600, color: sp.ink),
                          cursorColor: Palette.orange,
                          decoration: InputDecoration(
                            isCollapsed: true,
                            border: InputBorder.none,
                            hintText: 'Search documents',
                            hintStyle: ui(16, w: 500, color: sp.inkDim),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SquareButton(
                      onTap: () => setState(() {
                        _searching = false;
                        _q.clear();
                      }),
                      child: Icon(IconsaxPlusBroken.close_square, size: 22, color: sp.ink),
                    ),
                  ],
                )
              : Row(
                  children: [
                    const Brand(),
                    const Spacer(),
                    SquareButton(
                      onTap: () => setState(() => _searching = true),
                      child: Icon(IconsaxPlusBroken.search_normal_1, size: 21, color: sp.ink),
                    ),
                    const SizedBox(width: 10),
                    SquareButton(
                      onTap: () => Nav.push(context, const StatsScreen()),
                      child: Icon(IconsaxPlusBroken.chart, size: 22, color: sp.ink),
                    ),
                  ],
                ),
        ),
      ),
      body: Stack(
        children: [
          ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 14, 23, 110),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: Text('Recent', style: ui(25, w: 800, color: sp.ink, ls: -0.5))),
                  Text('${docs.length} ${docs.length == 1 ? 'doc' : 'docs'}',
                      style: ui(15, w: 500, color: sp.inkDim)),
                ],
              ),
              const SizedBox(height: 14),
              if (docs.isEmpty) _empty(sp, q.isNotEmpty),
              for (final d in docs) _card(sp, d),
            ],
          ),
          Positioned(
            right: 22,
            bottom: 22,
            child: SharpBox(
              onTap: _add,
              width: 58,
              height: 58,
              radius: 6,
              color: Palette.orange,
              child: const Icon(IconsaxPlusBroken.add, size: 30, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty(SP sp, bool searching) => Padding(
        padding: const EdgeInsets.only(top: 36),
        child: Column(
          children: [
            if (!searching) const DocArt(size: 150),
            const SizedBox(height: 18),
            Text(
              searching ? 'No matches.' : 'No documents yet.\nTap + to write or open one.',
              textAlign: TextAlign.center,
              style: ui(17, w: 500, color: sp.inkDim, h: 1.5),
            ),
          ],
        ),
      );

  Widget _card(SP sp, Doc d) {
    final c = Palette.accents[d.accent % Palette.accents.length];
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SharpBox(
        onTap: () => _open(d),
        radius: 6,
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 50,
              decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(6)),
              child: Icon(_icons[d.accent % _icons.length], size: 26, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (d.pinned) ...[
                        const Icon(IconsaxPlusBroken.star_1, size: 15, color: Palette.orange),
                        const SizedBox(width: 5),
                      ],
                      Expanded(
                        child: Text(d.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ui(17, w: 700, color: sp.ink)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${timeAgo(d.openedAt)} • ${sizeLabel(d.bytes)}${d.isFile ? ' • file' : ''}',
                    style: ui(13.5, w: 500, color: sp.inkDim),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              onSelected: (v) => _menu(v, d),
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'open', child: Text('Open')),
                PopupMenuItem(value: 'pin', child: Text(d.pinned ? 'Unpin' : 'Pin')),
                const PopupMenuItem(value: 'rename', child: Text('Rename')),
                const PopupMenuItem(value: 'export', child: Text('Export…')),
                PopupMenuItem(value: 'remove', child: Text(d.isFile ? 'Remove from list' : 'Delete')),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: DotsIcon(color: sp.ink, size: 5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
