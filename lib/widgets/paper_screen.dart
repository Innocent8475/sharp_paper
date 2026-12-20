import 'package:material_ui/material_ui.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import '../theme/tokens.dart';
import '../theme/type.dart';
import '../utils/insets.dart';
import 'buttons.dart';

class _DotPainter extends CustomPainter {
  _DotPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    const gap = 16.0;
    for (double y = 8; y < size.height; y += gap) {
      for (double x = 8; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), 1.0, p);
      }
    }
  }

  @override
  bool shouldRepaint(_DotPainter old) => old.color != color;
}

/// Page scaffold: dotted paper background, edge-to-edge, top inset applied.
/// Bottom inset is the responsibility of [footer] / [body] (see [bottomPad]).
class PaperScreen extends StatelessWidget {
  const PaperScreen({
    super.key,
    this.header,
    required this.body,
    this.footer,
    this.resizeForKeyboard = true,
    this.background,
  });

  final Widget? header;
  final Widget body;
  final Widget? footer;
  final bool resizeForKeyboard;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    final ins = safeInsets(context);
    return Scaffold(
      backgroundColor: background ?? sp.bg,
      resizeToAvoidBottomInset: resizeForKeyboard,
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(painter: _DotPainter(sp.dot)),
          ),
          Padding(
            padding: EdgeInsets.only(top: ins.top, left: ins.left, right: ins.right),
            child: Column(
              children: [
                if (header != null) header!,
                Expanded(child: body),
                if (footer != null) footer!,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Centered-title top bar with optional leading / trailing squares.
class TopBar extends StatelessWidget {
  const TopBar({super.key, this.leading, this.title, this.trailing});
  final Widget? leading;
  final Widget? title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            SizedBox(width: 42, child: leading),
            Expanded(child: Center(child: title)),
            SizedBox(width: 42, child: trailing),
          ],
        ),
      ),
    );
  }
}

class BarTitle extends StatelessWidget {
  const BarTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: ui(17, w: 600, color: SP.of(context).ink),
      );
}

class BackBtn extends StatelessWidget {
  const BackBtn({super.key});
  @override
  Widget build(BuildContext context) => SquareButton(
        onTap: () => Navigator.of(context).maybePop(),
        child: Icon(IconsaxPlusBroken.arrow_left, size: 22, color: SP.of(context).ink),
      );
}

/// Orange square + wordmark.
class Brand extends StatelessWidget {
  const Brand({super.key, this.size = 20});
  final double size;
  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size * 0.9,
          height: size * 0.9,
          decoration: BoxDecoration(
            color: Palette.orange,
            border: Border.all(color: sp.border, width: 2),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 10),
        Text('Sharp Paper', style: ui(size, w: 800, color: sp.ink, ls: -0.3)),
      ],
    );
  }
}
