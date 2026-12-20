import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/doc.dart';
import '../models/settings.dart';
import '../services/seed.dart';
import '../services/store.dart';

class AppState extends ChangeNotifier {
  AppState(this._store);

  final AppStore _store;

  List<Doc> docs = [];
  Settings settings = Settings();
  Stats stats = Stats();
  bool onboarded = false;

  Timer? _saveTimer;
  int _idCounter = 0;

  Future<void> load() async {
    final snap = await _store.load();
    settings = snap.settings;
    stats = snap.stats;
    onboarded = snap.onboarded;
    if (snap.docs == null) {
      docs = seedDocs();
      stats.created = docs.length;
      await _store.saveDocs(docs);
      await _store.saveStats(stats);
    } else {
      docs = snap.docs!;
    }
  }

  // ---- queries -----------------------------------------------------------

  List<Doc> get recent {
    final l = [...docs];
    l.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return l;
  }

  List<Doc> get byName {
    final l = [...docs];
    l.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return l;
  }

  Doc? byId(String id) {
    for (final d in docs) {
      if (d.id == id) return d;
    }
    return null;
  }

  // ---- documents ---------------------------------------------------------

  Doc createDoc({String? title, String content = '', bool autoTitle = true}) {
    final now = DateTime.now();
    final doc = Doc(
      id: '${now.microsecondsSinceEpoch}-${_idCounter++}',
      title: title ?? Doc.deriveTitle(content),
      content: content,
      createdAt: now,
      updatedAt: now,
      accent: stats.created % 3,
      autoTitle: autoTitle,
    );
    docs.add(doc);
    stats.created++;
    _persistDocs(now: true);
    _store.saveStats(stats);
    notifyListeners();
    return doc;
  }

  void updateContent(String id, String content) {
    final d = byId(id);
    if (d == null || d.content == content) return;
    d.content = content;
    d.updatedAt = DateTime.now();
    if (d.autoTitle) d.title = Doc.deriveTitle(content);
    _persistDocs();
    notifyListeners();
  }

  void rename(String id, String title) {
    final d = byId(id);
    if (d == null) return;
    final t = title.trim();
    if (t.isEmpty) return;
    d.title = t;
    d.autoTitle = false;
    d.updatedAt = DateTime.now();
    _persistDocs(now: true);
    notifyListeners();
  }

  void delete(String id) {
    docs.removeWhere((d) => d.id == id);
    _persistDocs(now: true);
    notifyListeners();
  }

  /// Removes a freshly created document that was left empty.
  void discardIfEmpty(String id) {
    final d = byId(id);
    if (d != null && d.content.trim().isEmpty && d.autoTitle) {
      docs.remove(d);
      stats.created = (stats.created - 1).clamp(0, 1 << 30);
      _persistDocs(now: true);
      _store.saveStats(stats);
      notifyListeners();
    }
  }

  /// Toggles the n-th task-list checkbox (document order) in the source.
  void toggleTask(String id, int index) {
    final d = byId(id);
    if (d == null) return;
    final re = RegExp(r'^(\s*(?:[-*+]|\d+[.)])\s+)\[([ xX])\]', multiLine: true);
    var i = 0;
    final out = d.content.replaceAllMapped(re, (m) {
      final hit = i++ == index;
      if (!hit) return m.group(0)!;
      final checked = m.group(2) != ' ';
      return '${m.group(1)}[${checked ? ' ' : 'x'}]';
    });
    updateContent(id, out);
  }

  void markExport() {
    stats.exports++;
    _store.saveStats(stats);
    notifyListeners();
  }

  // ---- onboarding & settings --------------------------------------------

  void completeOnboarding() {
    if (onboarded) return;
    onboarded = true;
    _store.saveOnboarded(true);
    notifyListeners();
  }

  void setThemeMode(ThemeMode m) {
    settings.themeMode = m;
    _saveSettings();
  }

  void setAutoPreview(bool v) {
    settings.autoPreview = v;
    _saveSettings();
  }

  void setExportOptions(bool v) {
    settings.exportOptions = v;
    _saveSettings();
  }

  void setLineNumbers(bool v) {
    settings.lineNumbers = v;
    _saveSettings();
  }

  void _saveSettings() {
    _store.saveSettings(settings);
    notifyListeners();
  }

  void _persistDocs({bool now = false}) {
    _saveTimer?.cancel();
    if (now) {
      _store.saveDocs(docs);
      return;
    }
    _saveTimer = Timer(const Duration(milliseconds: 400), () {
      _store.saveDocs(docs);
    });
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    super.dispose();
  }
}
