import 'package:material_ui/material_ui.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:provider/provider.dart';

import '../markdown/md_view.dart';
import '../navigation/nav.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../utils/insets.dart';
import '../widgets/buttons.dart';
import '../widgets/doc_art.dart';
import '../widgets/paper_screen.dart';
import 'export_screen.dart';

class PreviewScreen extends StatelessWidget {
  const PreviewScreen({super.key, required this.docId});
  final String docId;

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    final app = context.watch<AppState>();
    final doc = app.byId(docId);
    final empty = (doc?.content.trim().isEmpty ?? true);

    return PaperScreen(
      header: TopBar(
        leading: const BackBtn(),
        title: const BarTitle('Preview'),
        trailing: SquareButton(
          onTap: doc == null ? null : () => Nav.push(context, ExportScreen(docId: docId)),
          child: Icon(IconsaxPlusBroken.export_1, size: 22, color: sp.ink),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 18, 24, 28 + safeInsets(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (empty)
              Text(
                'Nothing to preview yet.\nWrite something in the editor.',
                style: ui(18, w: 500, color: sp.inkDim, h: 1.5),
              )
            else
              MdView(
                data: doc!.content,
                onToggleTask: (i) => context.read<AppState>().toggleTask(docId, i),
              ),
            const SizedBox(height: 32),
            const PreviewArt(),
          ],
        ),
      ),
    );
  }
}
