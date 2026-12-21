import 'package:material_ui/material_ui.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:provider/provider.dart';

import '../markdown/md_view.dart';
import '../models/doc.dart';
import '../services/export_service.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../utils/insets.dart';
import '../widgets/buttons.dart';
import '../widgets/export_flow.dart';
import '../widgets/paper_screen.dart';
import '../widgets/sharp_box.dart';

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key, required this.docId});
  final String docId;

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  final _captureKey = GlobalKey();

  Future<void> _start(Doc doc, ExportFormat f) async {
    final app = context.read<AppState>();
    final ok = await runExportFlow(
      context,
      doc: doc,
      format: f,
      confirm: app.settings.confirmExport,
      action: () => ExportService.export(doc, f, captureKey: _captureKey),
    );
    if (ok) app.markExport();
  }

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    final app = context.watch<AppState>();
    final doc = app.byId(widget.docId);

    final rows = <(ExportFormat, Color, Widget, String, String)>[
      (
        ExportFormat.pdf,
        Palette.orange,
        _tileLabel(IconsaxPlusBroken.document_text, 'PDF'),
        'Export to PDF',
        'High quality print-ready',
      ),
      (
        ExportFormat.html,
        Palette.green,
        _tileLabel(IconsaxPlusBroken.code, 'HTML'),
        'Export to HTML',
        'Share on the web',
      ),
      (
        ExportFormat.markdown,
        Palette.blue,
        _tileLabel(IconsaxPlusBroken.document_text, 'MD'),
        'Export to Markdown',
        'Keep it as Markdown',
      ),
      (
        ExportFormat.image,
        Palette.yellow,
        _tileLabel(IconsaxPlusBroken.gallery, 'PNG'),
        'Export to Image',
        'PNG snapshot',
      ),
    ];

    return PaperScreen(
      header: TopBar(
        leading: const BackBtn(),
        title: const BarTitle('Export'),
        trailing: SquareButton(
          onTap: () => Navigator.of(context).maybePop(),
          child: Icon(IconsaxPlusBroken.close_square, size: 22, color: sp.ink),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: [
          // A full-size render of the document, captured for "Export to Image".
          // It is painted underneath the opaque page below, so it never shows.
          if (doc != null)
            Positioned(
              left: 0,
              top: 0,
              width: 390,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minHeight: 0,
                    maxHeight: double.infinity,
                    child: RepaintBoundary(
                      key: _captureKey,
                      child: Container(
                        width: 390,
                        color: Palette.paper,
                        padding: const EdgeInsets.all(28),
                        child: MdView(data: doc.content, colors: SP.light),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Positioned.fill(
            child: ColoredBox(
              color: sp.bg,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(painter: DotPainter(sp.dot)),
                  ListView(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
              children: [
                Text('Export your document',
                    style: ui(26, w: 800, color: sp.ink, ls: -0.5)),
                const SizedBox(height: 8),
                Text('Choose a format to download.',
                    style: ui(17, w: 500, color: sp.ink)),
                const SizedBox(height: 22),
                for (final r in rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14, right: 3),
                    child: SharpBox(
                      onTap: doc == null ? null : () => _start(doc, r.$1),
                      radius: 6,
                      shadow: const Offset(3, 3),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 50,
                            decoration: BoxDecoration(
                              color: r.$2,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: r.$3,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.$4, style: ui(17, w: 700, color: sp.ink)),
                                const SizedBox(height: 2),
                                Text(r.$5, style: ui(13.5, w: 500, color: sp.inkDim)),
                              ],
                            ),
                          ),
                          Icon(IconsaxPlusBroken.arrow_right_3, size: 20, color: sp.ink),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
                ],
              ),
            ),
          ),
        ],
      ),
      footer: Padding(
        padding: EdgeInsets.fromLTRB(24, 8, 24, 14 + safeInsets(context).bottom),
        child: SharpButton(
          label: 'Cancel',
          onTap: () => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }

  Widget _tileLabel(IconData icon, String label) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: Colors.white),
          const SizedBox(height: 1),
          Text(label, style: ui(9.5, w: 800, color: Colors.white, ls: 0.4)),
        ],
      );
}
