import 'package:material_ui/material_ui.dart';

/// Brand colours that never change with the theme.
class Palette {
  static const orange = Color(0xFFF26B22);
  static const teal = Color(0xFF1B9C90);
  static const tealBanner = Color(0xFF2AA79D);
  static const mint = Color(0xFF7FD3C4);
  static const blue = Color(0xFF3D7BEA);
  static const yellow = Color(0xFFF7B52C);
  static const green = Color(0xFF2FA866);
  static const navy = Color(0xFF111A2E);
  static const paper = Color(0xFFFCF4E3);
  static const card = Color(0xFFFFFAEE);
  static const modalScrim = Color(0xF20E1527);
  static const accents = [orange, teal, blue, yellow];
}

/// Design tokens (bg / surface / ink / inkDim / border ...) as a theme extension.
@immutable
class SP extends ThemeExtension<SP> {
  final Color bg;
  final Color surface;
  final Color ink;
  final Color inkDim;
  final Color border;
  final Color shadow;
  final Color dot;
  final Color primary;
  final Color onPrimary;
  final Color tint;
  final bool dark;

  const SP({
    required this.bg,
    required this.surface,
    required this.ink,
    required this.inkDim,
    required this.border,
    required this.shadow,
    required this.dot,
    required this.primary,
    required this.onPrimary,
    required this.tint,
    required this.dark,
  });

  static const light = SP(
    bg: Palette.paper,
    surface: Palette.card,
    ink: Palette.navy,
    inkDim: Color(0xFF5A6074),
    border: Palette.navy,
    shadow: Palette.navy,
    dot: Color(0x1A111A2E),
    primary: Palette.navy,
    onPrimary: Palette.paper,
    tint: Color(0x0F111A2E),
    dark: false,
  );

  static const darkTokens = SP(
    bg: Color(0xFF101A2D),
    surface: Color(0xFF182540),
    ink: Color(0xFFF6EEDC),
    inkDim: Color(0xFF9CA6BC),
    border: Color(0xFFF6EEDC),
    shadow: Color(0xFF04070D),
    dot: Color(0x1AF6EEDC),
    primary: Color(0xFFF6EEDC),
    onPrimary: Palette.navy,
    tint: Color(0x14F6EEDC),
    dark: true,
  );

  static SP of(BuildContext context) =>
      Theme.of(context).extension<SP>() ?? light;

  @override
  SP copyWith() => this;

  @override
  SP lerp(ThemeExtension<SP>? other, double t) =>
      other is SP ? (t < 0.5 ? this : other) : this;
}
