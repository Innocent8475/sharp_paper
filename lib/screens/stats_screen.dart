import 'package:material_ui/material_ui.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:provider/provider.dart';

import '../navigation/nav.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../utils/insets.dart';
import '../widgets/buttons.dart';
import '../widgets/doc_art.dart';
import '../widgets/paper_screen.dart';
import '../widgets/sharp_box.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    final app = context.watch<AppState>();
    final stats = app.stats;
    final words = app.totalWords;
    final wordLabel = words >= 10000 ? '${(words / 1000).toStringAsFixed(0)}k' : (words >= 1000 ? '${(words / 1000).toStringAsFixed(1)}k' : '$words');

    Widget tile(String n, String l) => Expanded(
          child: SharpBox(
            color: Palette.navy,
            borderColor: sp.dark ? const Color(0xFF2A3754) : Palette.navy,
            shadow: Offset.zero,
            radius: 4,
            padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(n, style: ui(42, w: 800, color: Palette.yellow, ls: -1)),
                ),
                const SizedBox(height: 4),
                Text(l, style: ui(15, w: 600, color: Palette.paper, h: 1.2)),
              ],
            ),
          ),
        );

    return PaperScreen(
      header: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
        child: SizedBox(
          height: 44,
          child: Row(
            children: [
              const BackBtn(),
              const SizedBox(width: 14),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: Palette.teal,
                  border: Border.all(color: sp.border, width: 2),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 12),
              Text('Your Stats', style: ui(21, w: 800, color: sp.ink, ls: -0.3)),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  tile('${app.docs.length}', 'Docs\nin app'),
                  const SizedBox(width: 8),
                  tile('${stats.exports}', 'Exports\nmade'),
                  const SizedBox(width: 8),
                  tile(wordLabel, 'Words\nwritten'),
                ],
              ),
            ),
          ),
          const Spacer(),
          Container(
            height: 150,
            width: double.infinity,
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              color: Palette.tealBanner,
              border: Border.symmetric(
                horizontal: BorderSide(color: sp.dark ? const Color(0xFF2A3754) : Palette.navy, width: 2),
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -6,
                  bottom: -26,
                  child: Transform.scale(
                    scale: 0.8,
                    child: const DocArt(
                      size: 190,
                      sheets: [Palette.yellow, Palette.blue],
                      angle: 0.12,
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  top: 0,
                  bottom: 0,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Markdown\nMade Simple',
                          style: ui(28, w: 800, color: Palette.navy, h: 1.05, ls: -0.6)),
                      const SizedBox(height: 8),
                      Text('Fast. Focused. Yours.',
                          style: ui(14, w: 500, color: Palette.navy)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 23, 14 + safeInsets(context).bottom),
            child: SharpButton(
              label: 'Get Started',
              kind: BtnKind.accent,
              trailing: const Icon(IconsaxPlusBroken.arrow_right_3, size: 20, color: Palette.navy),
              onTap: () => Nav.newDoc(context),
            ),
          ),
        ],
      ),
    );
  }
}
