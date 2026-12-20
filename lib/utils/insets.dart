import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Edge-to-edge insets with an Android fallback.
///
/// The app draws behind the status/navigation bars. When the OS reports a
/// zero inset on Android (legacy devices / 3-button modes that don't report),
/// a minimum is applied so content never sits under the system bars.
EdgeInsets safeInsets(BuildContext context) {
  final p = MediaQuery.viewPaddingOf(context);
  final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  return EdgeInsets.fromLTRB(
    p.left,
    math.max(p.top, android ? 24 : 0),
    p.right,
    math.max(p.bottom, android ? 16 : 0),
  );
}

/// Bottom padding for content that sits at the bottom of a screen.
/// Collapses to a small gap while the keyboard is open.
double bottomPad(BuildContext context, {double keyboardGap = 8}) {
  final keyboard = MediaQuery.viewInsetsOf(context).bottom;
  return keyboard > 0 ? keyboardGap : safeInsets(context).bottom;
}
