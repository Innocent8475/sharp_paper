import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/doc.dart';
import '../screens/editor_screen.dart';
import '../screens/preview_screen.dart';
import '../services/file_service.dart';
import '../state/app_state.dart';
import '../widgets/messages.dart';

class Nav {
  static Route<T> _route<T>(Widget page, {bool instant = false}) {
    if (instant) {
      return PageRouteBuilder<T>(
        pageBuilder: (_, __, ___) => page,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      );
    }
    return MaterialPageRoute<T>(builder: (_) => page);
  }

  static Future<T?> push<T>(BuildContext context, Widget page) =>
      Navigator.of(context).push<T>(_route<T>(page));

  /// Opens the editor. With [preview] the preview is stacked on top, so back
  /// from the preview lands in the editor (quick switch).
  static void openDoc(
    BuildContext context,
    Doc doc, {
    bool preview = false,
    bool replace = false,
  }) {
    final nav = Navigator.of(context);
    final editor = _route<void>(EditorScreen(docId: doc.id), instant: preview);
    if (replace) {
      nav.pushReplacement(editor);
    } else {
      nav.push(editor);
    }
    if (preview) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (nav.mounted) nav.push(_route<void>(PreviewScreen(docId: doc.id)));
      });
    }
  }

  static void newDoc(BuildContext context, {bool replace = false}) {
    final app = context.read<AppState>();
    final doc = app.createDoc();
    app.completeOnboarding();
    openDoc(context, doc, replace: replace);
  }

  static Future<void> importFile(BuildContext context, {bool replace = false}) async {
    final app = context.read<AppState>();
    try {
      final f = await FileService.pickMarkdown();
      if (f == null) return;
      final doc = app.createDoc(title: f.name, content: f.content, autoTitle: false);
      app.completeOnboarding();
      if (!context.mounted) return;
      openDoc(context, doc, preview: app.settings.autoPreview, replace: replace);
    } catch (_) {
      if (context.mounted) showMessage(context, 'Could not open that file');
    }
  }
}
