import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/doc.dart';
import '../screens/doc_screen.dart';
import '../services/file_service.dart';
import '../state/app_state.dart';
import '../widgets/messages.dart';

class Nav {
  static Future<T?> push<T>(BuildContext context, Widget page) =>
      Navigator.of(context).push<T>(MaterialPageRoute<T>(builder: (_) => page));

  /// Opens a document. Existing documents open in the reader by default
  /// (changeable in Settings); empty ones go straight to the editor.
  static void openDoc(
    BuildContext context,
    Doc doc, {
    bool? edit,
    bool replace = false,
  }) {
    final app = context.read<AppState>();
    final startEditing = edit ?? (!app.settings.readerFirst || doc.content.trim().isEmpty);
    app.touch(doc);
    final route = MaterialPageRoute<void>(
      builder: (_) => DocScreen(docId: doc.id, startEditing: startEditing),
    );
    final nav = Navigator.of(context);
    if (replace) {
      nav.pushReplacement(route);
    } else {
      nav.push(route);
    }
  }

  static void newDoc(BuildContext context, {bool replace = false}) {
    final app = context.read<AppState>();
    final doc = app.createDoc();
    app.completeOnboarding();
    openDoc(context, doc, edit: true, replace: replace);
  }

  /// Opens a file from device storage in place.
  static Future<void> openPath(BuildContext context, String path) async {
    final app = context.read<AppState>();
    try {
      final doc = await app.openFile(path);
      if (!context.mounted) return;
      openDoc(context, doc);
    } catch (_) {
      if (context.mounted) {
        showMessage(context, 'Could not open that file. It may have moved or access was denied.');
      }
    }
  }

  /// System file picker (multi-select). Picked files are imported as copies.
  static Future<void> importFiles(BuildContext context, {bool replace = false}) async {
    final app = context.read<AppState>();
    try {
      final picked = await FileService.pickMarkdownFiles();
      if (picked.isEmpty) return;
      Doc? first;
      for (final f in picked) {
        final d = app.createDoc(title: f.name, content: f.content, autoTitle: false);
        first ??= d;
      }
      app.completeOnboarding();
      if (picked.length > 1) showGlobalMessage('Imported ${picked.length} files');
      if (!context.mounted) return;
      openDoc(context, first!, replace: replace && picked.length == 1);
    } catch (_) {
      if (context.mounted) showMessage(context, 'Could not open that file');
    }
  }
}
