import 'package:material_ui/material_ui.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:provider/provider.dart';

import '../models/doc.dart';
import '../navigation/nav.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../utils/format.dart';
import '../widgets/buttons.dart';
import '../widgets/dialogs.dart';
import '../widgets/paper_screen.dart';
import '../widgets/sharp_box.dart';
import 'export_screen.dart';
import 'stats_screen.dart';

/// "My Projects" (Home tab, recent first) and "My Files" (Files tab, A-Z).
class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key, required this.filesMode});
  final bool filesMode;

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  bool _searching = false;
  final _q = TextEditingController();

  static const _icons = [
    IconsaxPlusBroken.document_text,
    IconsaxPlusBroken.gallery,
    IconsaxPlusBroken.code,
    IconsaxPlusBroken.note_text,
  ];

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _open(Doc d) {
    final app = context.read<AppState>();
    Nav.openDoc(context, d, preview: app.settings.autoPreview);
  }

  Future<void> _menu(String v, Doc d) async {
    final app = context.read<AppState>();
    switch (v) {
      case 'open':
        _open(d);
      case 'rename':
        final t = await showTextPrompt(context, title: 'Rename', initial: d.title, action: 'Save');
        if (t != null) app.rename(d.id, t);
      case 'export':
        if (mounted) Nav.push(context, ExportScreen(docId: d.id));
      case 'delete':
        final ok = await showConfirm(
          context,
          title: 'Delete "${d.title}"?',
          message: 'This document will be removed from your device.',
          action: 'Delete',
        );
        if (ok) app.delete(d.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    final app = context.watch<AppState>();
    final all = widget.filesMode ? app.byName : app.recent;
    final q = _q.text.trim().toLowerCase();
    final docs = q.isEmpty
        ? all
        : all.where((d) => d.title.toLowerCase().contains(q) || d.content.toLowerCase().contains(q)).toList();

    return PaperScreen(
      resizeForKeyboard: false,
      header: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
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
                    child: Icon(IconsaxPlusBroken.menu_1, size: 22, color: sp.ink),
                  ),
                ],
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
                  Expanded(
                    child: Text(widget.filesMode ? 'My Files' : 'My Projects',
                        style: ui(25, w: 800, color: sp.ink, ls: -0.5)),
                  ),
                  Text('${docs.length} ${docs.length == 1 ? 'file' : 'files'}',
                      style: ui(15, w: 500, color: sp.inkDim)),
                ],
              ),
              const SizedBox(height: 14),
              if (docs.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: Text(
                    q.isEmpty
                        ? 'No documents yet.\nTap + to start writing.'
                        : 'No matches for "${_q.text.trim()}".',
                    textAlign: TextAlign.center,
                    style: ui(17, w: 500, color: sp.inkDim, h: 1.5),
                  ),
                ),
              for (final d in docs) _card(sp, d),
            ],
          ),
          Positioned(
            right: 22,
            bottom: 22,
            child: SharpBox(
              onTap: () => widget.filesMode ? Nav.importFile(context) : Nav.newDoc(context),
              width: 56,
              height: 56,
              radius: 6,
              color: Palette.orange,
              shadow: const Offset(3, 3),
              child: Icon(
                widget.filesMode ? IconsaxPlusBroken.folder_add : IconsaxPlusBroken.add,
                size: 28,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(SP sp, Doc d) {
    final c = Palette.accents[d.accent % Palette.accents.length];
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SharpBox(
        onTap: () => _open(d),
        radius: 6,
        shadow: const Offset(3, 3),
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
                  Text(d.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ui(17, w: 700, color: sp.ink)),
                  const SizedBox(height: 3),
                  Text('${timeAgo(d.updatedAt)} • ${sizeLabel(d.bytes)}',
                      style: ui(13.5, w: 500, color: sp.inkDim)),
                ],
              ),
            ),
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              onSelected: (v) => _menu(v, d),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'open', child: Text('Open')),
                PopupMenuItem(value: 'rename', child: Text('Rename')),
                PopupMenuItem(value: 'export', child: Text('Export')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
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
