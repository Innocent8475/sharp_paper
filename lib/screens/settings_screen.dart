import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_info.dart';
import '../navigation/nav.dart';
import '../services/library_service.dart';
import '../state/app_state.dart';
import '../state/library_state.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../utils/insets.dart';
import '../widgets/logo.dart';
import '../widgets/messages.dart';
import '../widgets/paper_screen.dart';
import '../widgets/sharp_box.dart';
import '../widgets/sharp_switch.dart';
import 'welcome_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.embedded = false});

  /// True when shown as the bottom-nav tab (no back button, nav handles inset).
  final bool embedded;

  Future<void> _open(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      showGlobalMessage('Could not open the link');
    }
  }

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    final app = context.watch<AppState>();
    final s = app.settings;

    Widget heading(String t) => Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 12),
          child: Text(t, style: ui(21, w: 800, color: sp.ink, ls: -0.3)),
        );

    Widget toggle(String label, String? hint, bool v, ValueChanged<bool> f, {bool last = false}) =>
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: last ? Colors.transparent : sp.ink.withValues(alpha: 0.2),
                width: 1.5,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: ui(17, w: 600, color: sp.ink)),
                    if (hint != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2, right: 12),
                        child: Text(hint, style: ui(13.5, w: 500, color: sp.inkDim, h: 1.3)),
                      ),
                  ],
                ),
              ),
              SharpSwitch(value: v, onChanged: f),
            ],
          ),
        );

    Widget link(IconData icon, String label, VoidCallback onTap, {bool last = false}) =>
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: last ? Colors.transparent : sp.ink.withValues(alpha: 0.2),
                  width: 1.5,
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 22, color: sp.ink),
                const SizedBox(width: 14),
                Expanded(child: Text(label, style: ui(17, w: 600, color: sp.ink))),
                Icon(IconsaxPlusBroken.arrow_right_3, size: 18, color: sp.inkDim),
              ],
            ),
          ),
        );

    return PaperScreen(
      resizeForKeyboard: false,
      header: TopBar(
        leading: embedded ? null : const BackBtn(),
        title: const BarTitle('Settings'),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 28 + (embedded ? 0 : safeInsets(context).bottom)),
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
          const SizedBox(height: 16),
          Text('Text size', style: ui(15, w: 600, color: sp.inkDim)),
          const SizedBox(height: 8),
          SharpSegmented<int>(
            options: const {0: 'Small', 1: 'Medium', 2: 'Large'},
            value: s.textSize,
            onChanged: app.setTextSize,
          ),
          heading('Reading & writing'),
          toggle('Open in reader', 'Documents open as a clean page. Tap Edit to write.', s.readerFirst, app.setReaderFirst),
          toggle('Spell check', 'Underline misspelled words while editing.', s.spellCheck, app.setSpellCheck),
          toggle('Confirm before export', null, s.confirmExport, app.setConfirmExport, last: true),
          heading('Library'),
          link(IconsaxPlusBroken.refresh, 'Rescan device files', () {
            context.read<LibraryController>().refresh();
            showGlobalMessage('Scanning…');
          }, last: !LibraryService.isAndroid),
          if (LibraryService.isAndroid)
            link(IconsaxPlusBroken.lock, 'Storage access', () async {
              final lib = context.read<LibraryController>();
              if (await LibraryService.hasAccess()) {
                showGlobalMessage('Storage access is on');
              } else {
                await lib.requestAccess();
              }
            }, last: true),
          heading('About'),
          Padding(
            padding: const EdgeInsets.only(right: 3, bottom: 14),
            child: SharpBox(
              onTap: () => Nav.push(context, const WelcomeScreen()),
              radius: 6,
              shadow: const Offset(2, 2),
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const LogoMark(size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppInfo.name, style: ui(17, w: 700, color: sp.ink)),
                        Text('v${AppInfo.version}', style: ui(14, w: 500, color: sp.inkDim)),
                      ],
                    ),
                  ),
                  Icon(IconsaxPlusBroken.arrow_right_3, size: 20, color: sp.ink),
                ],
              ),
            ),
          ),
          link(IconsaxPlusBroken.code_1, 'Source code', () => _open(AppInfo.repo)),
          link(IconsaxPlusBroken.message_question, 'Report an issue', () => _open(AppInfo.issues)),
          link(IconsaxPlusBroken.info_circle, 'Open source licenses', () {
            showLicensePage(
              context: context,
              applicationName: AppInfo.name,
              applicationVersion: AppInfo.version,
              applicationIcon: const Padding(
                padding: EdgeInsets.all(8),
                child: LogoMark(size: 56),
              ),
            );
          }, last: true),
        ],
      ),
    );
  }
}
