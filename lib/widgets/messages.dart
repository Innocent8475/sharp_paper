import 'package:material_ui/material_ui.dart';

/// Root messenger so messages can be shown from anywhere (even from state).
final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();

void showGlobalMessage(String text) {
  final m = messengerKey.currentState;
  if (m == null) return;
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 3)));
}

void showMessage(BuildContext context, String text) => showGlobalMessage(text);
