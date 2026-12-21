
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'services/store.dart';
import 'state/app_state.dart';
import 'state/library_state.dart';
import 'widgets/messages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Never crash silently into a white screen: log and keep running.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Unhandled error: $error\n$stack');
    return true;
  };

  // Edge-to-edge: draw behind the status & navigation bars.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final store = PrefsStore();
  final state = AppState(store)..onMessage = showGlobalMessage;
  final library = LibraryController(store);
  await state.load();
  await library.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(value: state),
        ChangeNotifierProvider<LibraryController>.value(value: library),
      ],
      child: const SharpPaperApp(),
    ),
  );
}
