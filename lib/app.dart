import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app_info.dart';
import 'screens/home_shell.dart';
import 'screens/welcome_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'theme/tokens.dart';
import 'widgets/messages.dart';

class SharpPaperApp extends StatelessWidget {
  const SharpPaperApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return MaterialApp(
      title: AppInfo.name,
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: messengerKey,
      theme: buildTheme(SP.light),
      darkTheme: buildTheme(SP.darkTokens),
      themeMode: app.settings.themeMode,
      builder: (context, child) {
        final sp = SP.of(context);
        return AnnotatedRegion(
          value: overlayStyleFor(sp),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: app.onboarded ? const HomeShell() : const WelcomeScreen(),
    );
  }
}
