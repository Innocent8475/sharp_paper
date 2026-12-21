import 'package:material_ui/material_ui.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import '../navigation/nav.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/buttons.dart';
import '../widgets/doc_art.dart';
import '../widgets/paper_screen.dart';
import 'settings_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    final w = MediaQuery.sizeOf(context).width;
    final size = (w * 0.165).clamp(48.0, 76.0);
    final replace = Navigator.of(context).canPop();
    final head = ui(size, w: 800, color: sp.ink, h: 0.98, ls: -size * 0.04);

    return PaperScreen(
      header: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
        child: Row(
          children: [
            const Brand(),
            const Spacer(),
            SquareButton(
              onTap: () => Nav.push(context, const SettingsScreen()),
              child: Icon(IconsaxPlusBroken.setting_2, size: 22, color: sp.ink),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          const Positioned(left: 0, right: 0, bottom: 0, child: StairBlocks()),
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 28, 28, 78),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Write.', style: head),
                Text('Preview.', style: head),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: size * 0.08,
                        height: size * 0.2,
                        child: const ColoredBox(color: Palette.yellow),
                      ),
                      Text('Export.', style: head.copyWith(color: Palette.orange)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'A beautiful markdown\ncompanion for your ideas.',
                  style: ui(18, w: 500, color: sp.ink, h: 1.35),
                ),
                const Expanded(
                  child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: DocArt(size: 200))),
                ),
                SharpButton(
                  label: 'Create New',
                  icon: const Icon(IconsaxPlusBroken.play, size: 22, color: Palette.yellow),
                  onTap: () => Nav.newDoc(context, replace: replace),
                ),
                const SizedBox(height: 14),
                SharpButton(
                  label: 'Open Files',
                  kind: BtnKind.outline,
                  icon: Icon(IconsaxPlusBroken.folder_open, size: 22, color: sp.ink),
                  onTap: () => Nav.importFiles(context, replace: replace),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
