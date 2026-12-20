import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// The core Sharp Paper surface: hard border, hard offset shadow, press-in.
class SharpBox extends StatefulWidget {
  const SharpBox({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.color,
    this.radius = 8,
    this.borderWidth = 2,
    this.shadow = const Offset(3, 3),
    this.shadowColor,
    this.borderColor,
    this.padding,
    this.width,
    this.height,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final double radius;
  final double borderWidth;
  final Offset shadow;
  final Color? shadowColor;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;

  @override
  State<SharpBox> createState() => _SharpBoxState();
}

class _SharpBoxState extends State<SharpBox> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    final pressed = _down && widget.onTap != null;
    final hasShadow = widget.shadow != Offset.zero;

    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 70),
      curve: Curves.easeOut,
      width: widget.width,
      height: widget.height,
      padding: widget.padding,
      transform: Matrix4.translationValues(
        pressed ? widget.shadow.dx : 0,
        pressed ? widget.shadow.dy : 0,
        0,
      ),
      decoration: BoxDecoration(
        color: widget.color ?? sp.surface,
        borderRadius: BorderRadius.circular(widget.radius),
        border: Border.all(
          color: widget.borderColor ?? sp.border,
          width: widget.borderWidth,
        ),
        boxShadow: hasShadow && !pressed
            ? [
                BoxShadow(
                  color: widget.shadowColor ?? sp.shadow,
                  offset: widget.shadow,
                  blurRadius: 0,
                ),
              ]
            : const [],
      ),
      child: widget.child,
    );

    if (widget.onTap == null && widget.onLongPress == null) return box;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: box,
    );
  }
}
