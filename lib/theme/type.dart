import 'package:material_ui/material_ui.dart';

FontWeight _fw(int w) => FontWeight.values[(w ~/ 100).clamp(1, 9) - 1];

/// UI text (Plus Jakarta Sans, variable).
TextStyle ui(
  double size, {
  int w = 500,
  Color? color,
  double? h,
  double? ls,
  FontStyle? style,
}) =>
    TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontSize: size,
      fontWeight: _fw(w),
      fontVariations: [FontVariation('wght', w.toDouble())],
      color: color,
      height: h,
      letterSpacing: ls,
      fontStyle: style,
    );

/// Editor / code text (JetBrains Mono, variable).
TextStyle mono(
  double size, {
  int w = 400,
  Color? color,
  double? h,
  Color? bg,
}) =>
    TextStyle(
      fontFamily: 'JetBrainsMono',
      fontSize: size,
      fontWeight: _fw(w),
      fontVariations: [FontVariation('wght', w.toDouble())],
      color: color,
      height: h,
      backgroundColor: bg,
    );
