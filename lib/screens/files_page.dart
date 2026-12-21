import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/library_file.dart';
import '../navigation/nav.dart';
import '../services/file_service.dart';
import '../services/library_service.dart';
import '../state/library_state.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../utils/format.dart';
import '../widgets/buttons.dart';
import '../widgets/paper_screen.dart';
import '../widgets/sharp_box.dart';

/// Files tab: every Markdown file found on the device.
class FilesPage extends StatefulWidget {
  const FilesPage({super.key});

  @override
  State<FilesPage> createState() => _FilesPageState();
}

class _FilesPageState extends State<FilesPage> {
  bool _searching = false;
  final _q = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<LibraryController>().ensureStarted();
    });
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _addFolder() async {
    final lib = context.read<LibraryController>();
    final path = await FileService.pickFolder();
    if (path != null) await lib.addFolder(path);
  }

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    final lib = context.watch<LibraryController>();
    final q = _q.text.trim().toLowerCase();
    final all = lib.sorted;
    final files = q.isEmpty
        ? all
        : all.where((f) => f.name.toLowerCase().contains(q) || f.folderLabel.toLowerCase().contains(q)).toList();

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
                            hintText: 'Search files',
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
                    PopupMenuButton<LibSort>(
                      padding: EdgeInsets.zero,
                      offset: const Offset(0, 48),
                      onSelected: lib.setSort,
                      itemBuilder: (_) => [
                        for (final s in LibSort.values)
                          CheckedPopupMenuItem(
                            value: s,
                            checked: lib.sort == s,
                            child: Text(switch (s) {
                              LibSort.modified => 'Last modified',
                              LibSort.name => 'Name',
                              LibSort.size => 'Size',
                            }),
                          ),
                      ],
                      child: SquareButton(
                        onTap: null,
                        child: Icon(IconsaxPlusBroken.sort, size: 21, color: sp.ink),
                      ),
                    ),
                  ],
                ),
        ),
      ),
      body: _body(sp, lib, files),
    );
  }

  Widget _body(SP sp, LibraryController lib, List<LibraryFile> files) {
    switch (lib.status) {
      case LibStatus.unsupported:
        return _message(
          sp,
          IconsaxPlusBroken.global,
          'Not available here',
          'Browsing device files needs the Android, iOS or desktop app.',
        );
      case LibStatus.needsAccess:
        return _message(
          sp,
          IconsaxPlusBroken.lock,
          'Allow file access',
          'Sharp Paper needs "All files access" to find the Markdown files on your phone. Files are only read on-device and never uploaded.',
          actions: [
            SharpButton(label: 'Allow access', onTap: lib.requestAccess),
            const SizedBox(height: 14),
            SharpButton(
              label: 'Pick files instead',
              kind: BtnKind.outline,
              onTap: () => Nav.importFiles(context),
            ),
          ],
        );
      case LibStatus.needsFolder:
        return _message(
          sp,
          IconsaxPlusBroken.folder_add,
          'Choose a folder',
          'Pick a folder and Sharp Paper will list every Markdown file inside it.',
          actions: [SharpButton(label: 'Choose folder', onTap: _addFolder)],
        );
      case LibStatus.idle:
        if (lib.files.isEmpty) {
          return _message(
            sp,
            IconsaxPlusBroken.search_status,
            lib.error ?? 'Ready to scan',
            'Find every Markdown file on this device.',
            actions: [SharpButton(label: 'Scan now', onTap: lib.refresh)],
          );
        }
      case LibStatus.scanning:
      case LibStatus.ready:
        break;
    }

    final scanning = lib.status == LibStatus.scanning;
    return RefreshIndicator(
      color: Palette.orange,
      backgroundColor: sp.surface,
      onRefresh: lib.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 14, 23, 28),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: Text('My Files', style: ui(25, w: 800, color: sp.ink, ls: -0.5))),
              Text('${files.length} ${files.length == 1 ? 'file' : 'files'}',
                  style: ui(15, w: 500, color: sp.inkDim)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  scanning
                      ? 'Scanning storage…'
                      : (lib.scannedAt == null ? 'Pull down to scan' : 'Scanned ${timeAgo(lib.scannedAt!)}'),
                  style: ui(13.5, w: 500, color: sp.inkDim),
                ),
              ),
              if (!LibraryService.isAndroid)
                GestureDetector(
                  onTap: _addFolder,
                  child: Text('+ Add folder', style: ui(14, w: 700, color: Palette.orange)),
                ),
            ],
          ),
          if (scanning)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: LinearProgressIndicator(
                minHeight: 4,
                color: Palette.orange,
                backgroundColor: sp.tint,
              ),
            ),
          const SizedBox(height: 14),
          if (files.isEmpty && !scanning)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Text(
                _q.text.isEmpty ? 'No Markdown files found.' : 'No matches.',
                textAlign: TextAlign.center,
                style: ui(17, w: 500, color: sp.inkDim),
              ),
            ),
          for (final f in files) _row(sp, f),
        ],
      ),
    );
  }

  Widget _row(SP sp, LibraryFile f) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: SharpBox(
          onTap: () => Nav.openPath(context, f.path),
          radius: 6,
          shadow: const Offset(3, 3),
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 46,
                decoration: BoxDecoration(
                  color: Palette.blue,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(IconsaxPlusBroken.document_text, size: 24, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ui(16.5, w: 700, color: sp.ink)),
                    const SizedBox(height: 3),
                    Text(
                      '${f.folderLabel} • ${sizeLabel(f.size)} • ${timeAgo(f.modifiedAt)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ui(12.5, w: 500, color: sp.inkDim),
                    ),
                  ],
                ),
              ),
              Icon(IconsaxPlusBroken.arrow_right_3, size: 20, color: sp.ink),
            ],
          ),
        ),
      );

  Widget _message(SP sp, IconData icon, String title, String text, {List<Widget> actions = const []}) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 20, 31, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: sp.ink),
            const SizedBox(height: 16),
            Text(title,
                textAlign: TextAlign.center, style: ui(24, w: 800, color: sp.ink, ls: -0.4)),
            const SizedBox(height: 8),
            Text(text,
                textAlign: TextAlign.center, style: ui(16, w: 500, color: sp.inkDim, h: 1.45)),
            const SizedBox(height: 26),
            ...actions,
          ],
        ),
      ),
    );
  }
}
