import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../widgets/bottom_nav.dart';
import 'files_page.dart';
import 'recents_page.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _i = 0;
  final _visited = <int>{0};

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    // Tabs are built lazily (the Files tab scans storage when first opened).
    Widget tab(int i, Widget page) => _visited.contains(i) ? page : const SizedBox.shrink();

    return Scaffold(
      backgroundColor: SP.of(context).bg,
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: _i,
              children: [
                tab(0, const RecentsPage()),
                tab(1, const FilesPage()),
                tab(2, const SettingsScreen(embedded: true)),
              ],
            ),
          ),
          if (!keyboard)
            SharpBottomNav(
              index: _i,
              onChanged: (v) => setState(() {
                _i = v;
                _visited.add(v);
              }),
            ),
        ],
      ),
    );
  }
}
