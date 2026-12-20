import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/type.dart';
import 'sharp_box.dart';

enum BtnKind { primary, outline, accent }

class SharpButton extends StatelessWidget {
  const SharpButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.trailing,
    this.kind = BtnKind.primary,
    this.height = 56,
    this.busy = false,
    this.fontSize = 17,
  });

  final String label;
  final VoidCallback? onTap;
  final Widget? icon;
  final Widget? trailing;
  final BtnKind kind;
  final double height;
  final bool busy;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    Color bg, fg;
    switch (kind) {
      case BtnKind.primary:
        bg = sp.primary;
        fg = sp.onPrimary;
      case BtnKind.outline:
        bg = sp.surface;
        fg = sp.ink;
      case BtnKind.accent:
        bg = Palette.orange;
        fg = Palette.navy;
    }
    return SharpBox(
      onTap: busy ? null : onTap,
      color: bg,
      height: height,
      radius: 8,
      shadow: const Offset(3, 3),
      child: Center(
        child: busy
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[icon!, const SizedBox(width: 10)],
                  Text(label, style: ui(fontSize, w: 700, color: fg)),
                  if (trailing != null) ...[const SizedBox(width: 10), trailing!],
                ],
              ),
      ),
    );
  }
}

/// Square bordered icon button used in top bars and toolbars.
class SquareButton extends StatelessWidget {
  const SquareButton({
    super.key,
    required this.child,
    required this.onTap,
    this.size = 40,
    this.shadow = const Offset(2, 2),
    this.radius = 6,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double size;
  final Offset shadow;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return SharpBox(
      onTap: onTap,
      width: size,
      height: size,
      radius: radius,
      shadow: shadow,
      child: Center(child: child),
    );
  }
}

/// Three dots drawn by hand (vertical or horizontal).
class DotsIcon extends StatelessWidget {
  const DotsIcon({super.key, this.vertical = true, this.color, this.size = 5});
  final bool vertical;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = color ?? SP.of(context).ink;
    final dot = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
    );
    final gap = SizedBox(width: size * 0.8, height: size * 0.8);
    final kids = [dot, gap, dot, gap, dot];
    return vertical ? Column(mainAxisSize: MainAxisSize.min, children: kids) : Row(mainAxisSize: MainAxisSize.min, children: kids);
  }
}
