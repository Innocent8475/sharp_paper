import 'package:material_ui/material_ui.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:provider/provider.dart';

import '../navigation/nav.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../utils/insets.dart';
import '../widgets/paper_screen.dart';
import '../widgets/sharp_box.dart';
import '../widgets/sharp_switch.dart';
import 'welcome_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.embedded = false});

  /// True when shown as the bottom-nav tab (no back button, nav handles inset).
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    final app = context.watch<AppState>();
    final s = app.settings;

    Widget heading(String t) => Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 12),
          child: Text(t, style: ui(21, w: 800, color: sp.ink, ls: -0.3)),
        );

    Widget row(String label, bool v, ValueChanged<bool> f, {bool last = false}) => Container(
          height: 58,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: last ? Colors.transparent : sp.ink.withValues(alpha: 0.22),
                width: 1.5,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(child: Text(label, style: ui(17, w: 500, color: sp.ink))),
              SharpSwitch(value: v, onChanged: f),
            ],
          ),
        );

    return PaperScreen(
      resizeForKeyboard: false,
      header: TopBar(
        leading: embedded ? null : const BackBtn(),
        title: const BarTitle('Settings'),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          24 + (embedded ? 0 : safeInsets(context).bottom),
        ),
        children: [
          heading('Appearance'),
          SharpSegmented<ThemeMode>(
            options: const {
              ThemeMode.system: 'System',
              ThemeMode.light: 'Light',
              ThemeMode.dark: 'Dark',
            },
            value: s.themeMode,
            onChanged: app.setThemeMode,
          ),
          heading('Features'),
          row('Auto Preview', s.autoPreview, app.setAutoPreview),
          row('Export Options', s.exportOptions, app.setExportOptions),
          row('Line Numbers', s.lineNumbers, app.setLineNumbers, last: true),
          heading('About'),
          Padding(
            padding: const EdgeInsets.only(right: 3),
            child: SharpBox(
              onTap: () => Nav.push(context, const WelcomeScreen()),
              radius: 6,
              shadow: const Offset(2, 2),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: Palette.orange,
                      border: Border.all(color: sp.border, width: 2),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Sharp Paper', style: ui(17, w: 700, color: sp.ink)),
                        Text('v1.0.0', style: ui(14, w: 500, color: sp.inkDim)),
                      ],
                    ),
                  ),
                  Icon(IconsaxPlusBroken.arrow_right_3, size: 20, color: sp.ink),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
