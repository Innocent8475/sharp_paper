import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../widgets/bottom_nav.dart';
import 'projects_page.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      backgroundColor: SP.of(context).bg,
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: _i,
              children: const [
                ProjectsPage(filesMode: false),
                ProjectsPage(filesMode: true),
                SettingsScreen(embedded: true),
              ],
            ),
          ),
          if (!keyboard) SharpBottomNav(index: _i, onChanged: (v) => setState(() => _i = v)),
        ],
      ),
    );
  }
}
