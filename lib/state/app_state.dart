import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../models/doc.dart';
import '../models/settings.dart';
import '../services/file_io.dart';
import '../services/seed.dart';
import '../services/store.dart';

class AppState extends ChangeNotifier with WidgetsBindingObserver {
  AppState(this._store);

  final AppStore _store;

  List<Doc> docs = [];
  Settings settings = Settings();
  Stats stats = Stats();
  bool onboarded = false;

  /// Shown to the user (snackbar) - wired up in main.dart.
  void Function(String message)? onMessage;

  Timer? _docsTimer;
  Timer? _fileTimer;
  final Set<String> _dirtyFiles = {};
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
    WidgetsBinding.instance.addObserver(this);
  }

  // ---- queries -----------------------------------------------------------

  /// Pinned first, then most recently opened.
  List<Doc> get recents {
    final l = [...docs];
    l.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.openedAt.compareTo(a.openedAt);
    });
    return l;
  }

  Doc? byId(String id) {
    for (final d in docs) {
      if (d.id == id) return d;
    }
    return null;
  }

  int get totalWords => docs.fold(0, (n, d) => n + (d.loaded ? d.words : 0));

  String _newId() => '${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}';

  // ---- create / open -----------------------------------------------------

  Doc createDoc({String? title, String content = '', bool autoTitle = true}) {
    final now = DateTime.now();
    final doc = Doc(
      id: _newId(),
      title: title ?? Doc.deriveTitle(content),
      content: content,
      createdAt: now,
      updatedAt: now,
      accent: stats.created % 4,
      autoTitle: autoTitle,
    );
    docs.add(doc);
    stats.created++;
    _persistDocs(now: true);
    _store.saveStats(stats);
    notifyListeners();
    return doc;
  }

  /// Opens a file from storage in place (edits are saved back to the file).
  /// Throws if the file cannot be read.
  Future<Doc> openFile(String path) async {
    Doc? d;
    for (final x in docs) {
      if (x.path == path) d = x;
    }
    final isNew = d == null;
    final now = DateTime.now();
    d ??= Doc(
      id: _newId(),
      title: FileIO.stripExt(FileIO.basename(path)),
      content: '',
      createdAt: now,
      updatedAt: now,
      accent: docs.length % 4,
      autoTitle: false,
      path: path,
    );
    if (isNew) docs.add(d);
    try {
      await hydrate(d);
    } catch (_) {
      if (isNew) docs.remove(d);
      rethrow;
    }
    d.openedAt = DateTime.now();
    _persistDocs(now: true);
    notifyListeners();
    return d;
  }

  /// (Re)reads a file-backed document from disk, unless it has unsaved edits.
  Future<void> hydrate(Doc d) async {
    if (!d.isFile) return;
    if (_dirtyFiles.contains(d.id)) return;
    final text = await FileIO.read(d.path!);
    d.content = text;
    d.loaded = true;
    d.size = utf8.encode(text).length;
    try {
      d.updatedAt = await _lastModified(d.path!);
    } catch (_) {}
  }

  Future<DateTime> _lastModified(String path) => FileIO.lastModified(path);

  void touch(Doc d) {
    d.openedAt = DateTime.now();
    _persistDocs();
    notifyListeners();
  }

  // ---- editing -----------------------------------------------------------

  void updateContent(String id, String content) {
    final d = byId(id);
    if (d == null || d.content == content) return;
    d.content = content;
    d.updatedAt = DateTime.now();
    d.openedAt = d.updatedAt;
    if (d.autoTitle) d.title = Doc.deriveTitle(content);
    if (d.isFile) {
      d.size = utf8.encode(content).length;
      _dirtyFiles.add(d.id);
      _fileTimer?.cancel();
      _fileTimer = Timer(const Duration(milliseconds: 700), _writeDirty);
    }
    _persistDocs();
    notifyListeners();
  }

  Future<void> _writeDirty() async {
    final ids = _dirtyFiles.toList();
    for (final id in ids) {
      final d = byId(id);
      if (d == null || d.path == null) {
        _dirtyFiles.remove(id);
        continue;
      }
      try {
        await FileIO.write(d.path!, d.content);
        _dirtyFiles.remove(id);
      } catch (_) {
        _dirtyFiles.remove(id);
        onMessage?.call('Could not save "${d.title}". Check storage permission.');
      }
    }
  }

  void rename(String id, String title) {
    final d = byId(id);
    final t = title.trim();
    if (d == null || t.isEmpty) return;
    d.title = t;
    d.autoTitle = false;
    _persistDocs(now: true);
    notifyListeners();
  }

  void togglePin(String id) {
    final d = byId(id);
    if (d == null) return;
    d.pinned = !d.pinned;
    _persistDocs(now: true);
    notifyListeners();
  }

  Doc? duplicate(String id) {
    final d = byId(id);
    if (d == null) return null;
    return createDoc(title: '${d.title} copy', content: d.content, autoTitle: false);
  }

  /// Removes the document from the app. A file-backed document's file on the
  /// device is never deleted.
  void remove(String id) {
    _dirtyFiles.remove(id);
    docs.removeWhere((d) => d.id == id);
    _persistDocs(now: true);
    notifyListeners();
  }

  /// Drops a brand-new document that was left empty.
  void discardIfEmpty(String id) {
    final d = byId(id);
    if (d != null && !d.isFile && d.content.trim().isEmpty && d.autoTitle) {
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

  void setReaderFirst(bool v) {
    settings.readerFirst = v;
    _saveSettings();
  }

  void setConfirmExport(bool v) {
    settings.confirmExport = v;
    _saveSettings();
  }

  void setTextSize(int v) {
    settings.textSize = v;
    _saveSettings();
  }

  void setSpellCheck(bool v) {
    settings.spellCheck = v;
    _saveSettings();
  }

  void _saveSettings() {
    _store.saveSettings(settings);
    notifyListeners();
  }

  // ---- persistence -------------------------------------------------------

  void _persistDocs({bool now = false}) {
    _docsTimer?.cancel();
    if (now) {
      _store.saveDocs(docs);
      return;
    }
    _docsTimer = Timer(const Duration(milliseconds: 400), () => _store.saveDocs(docs));
  }

  /// Writes everything that is pending. Called when the app goes to the
  /// background so edits are never lost.
  Future<void> flush() async {
    _docsTimer?.cancel();
    _fileTimer?.cancel();
    await _writeDirty();
    await _store.saveDocs(docs);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      flush();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _docsTimer?.cancel();
    _fileTimer?.cancel();
    super.dispose();
  }
}
