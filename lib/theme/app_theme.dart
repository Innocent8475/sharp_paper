import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';
import 'type.dart';

ThemeData buildTheme(SP sp) {
  final brightness = sp.dark ? Brightness.dark : Brightness.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: Palette.orange,
    brightness: brightness,
  ).copyWith(
    primary: sp.primary,
    onPrimary: sp.onPrimary,
    surface: sp.surface,
    onSurface: sp.ink,
    outline: sp.border,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: sp.bg,
    fontFamily: 'PlusJakartaSans',
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    extensions: [sp],
    textTheme: ThemeData(brightness: brightness)
        .textTheme
        .apply(bodyColor: sp.ink, displayColor: sp.ink, fontFamily: 'PlusJakartaSans'),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: SharpPageTransitions(),
      TargetPlatform.iOS: SharpPageTransitions(),
      TargetPlatform.linux: SharpPageTransitions(),
      TargetPlatform.macOS: SharpPageTransitions(),
      TargetPlatform.windows: SharpPageTransitions(),
      TargetPlatform.fuchsia: SharpPageTransitions(),
    }),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: Palette.orange,
      selectionColor: Palette.orange.withValues(alpha: 0.28),
      selectionHandleColor: Palette.orange,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: sp.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: sp.border, width: 2),
      ),
      textStyle: ui(15, w: 600, color: sp.ink),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: sp.primary,
      contentTextStyle: ui(14, w: 600, color: sp.onPrimary),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: sp.border, width: 2),
      ),
    ),
  );
}

SystemUiOverlayStyle overlayStyleFor(SP sp) => SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
      statusBarIconBrightness: sp.dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: sp.dark ? Brightness.dark : Brightness.light,
      systemNavigationBarIconBrightness:
          sp.dark ? Brightness.light : Brightness.dark,
    );

/// Clean page transition: the new page fades and slides in a few pixels while
/// the page underneath nudges back. No bounce, no overshoot.
class SharpPageTransitions extends PageTransitionsBuilder {
  const SharpPageTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final enter = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    final leave = secondaryAnimation.drive(CurveTween(curve: Curves.easeOutCubic));
    return SlideTransition(
      position: leave.drive(Tween(begin: Offset.zero, end: const Offset(-0.04, 0))),
      child: FadeTransition(
        opacity: enter,
        child: SlideTransition(
          position: enter.drive(Tween(begin: const Offset(0.05, 0), end: Offset.zero)),
          child: child,
        ),
      ),
    );
  }
}
