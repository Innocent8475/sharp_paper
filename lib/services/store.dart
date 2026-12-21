import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/doc.dart';
import '../models/library_file.dart';
import '../models/settings.dart';

class StoreSnapshot {
  final List<Doc>? docs; // null => first launch
  final Settings settings;
  final Stats stats;
  final bool onboarded;
  StoreSnapshot(this.docs, this.settings, this.stats, this.onboarded);
}

class LibraryCache {
  final List<LibraryFile> files;
  final List<String> roots;
  final DateTime? scannedAt;
  const LibraryCache(this.files, this.roots, this.scannedAt);
}

/// Persistence seam. Swap this for a database / cloud implementation later.
abstract class AppStore {
  Future<StoreSnapshot> load();
  Future<void> saveDocs(List<Doc> docs);
  Future<void> saveSettings(Settings s);
  Future<void> saveStats(Stats s);
  Future<void> saveOnboarded(bool v);
  Future<LibraryCache> loadLibrary();
  Future<void> saveLibrary(LibraryCache c);
}

class PrefsStore implements AppStore {
  static const _kDocs = 'sp.docs.v1';
  static const _kSettings = 'sp.settings.v1';
  static const _kStats = 'sp.stats.v1';
  static const _kOnboarded = 'sp.onboarded.v1';
  static const _kLibrary = 'sp.library.v1';

  Future<SharedPreferences> get _p => SharedPreferences.getInstance();

  @override
  Future<StoreSnapshot> load() async {
    final p = await _p;
    List<Doc>? docs;
    final raw = p.getString(_kDocs);
    if (raw != null) {
      try {
        docs = (jsonDecode(raw) as List)
            .map((e) => Doc.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        docs = null;
      }
    }
    var settings = Settings();
    final s = p.getString(_kSettings);
    if (s != null) {
      try {
        settings = Settings.fromJson(jsonDecode(s) as Map<String, dynamic>);
      } catch (_) {}
    }
    var stats = Stats();
    final st = p.getString(_kStats);
    if (st != null) {
      try {
        stats = Stats.fromJson(jsonDecode(st) as Map<String, dynamic>);
      } catch (_) {}
    }
    return StoreSnapshot(docs, settings, stats, p.getBool(_kOnboarded) ?? false);
  }

  @override
  Future<void> saveDocs(List<Doc> docs) async => (await _p)
      .setString(_kDocs, jsonEncode(docs.map((d) => d.toJson()).toList()));

  @override
  Future<void> saveSettings(Settings s) async =>
      (await _p).setString(_kSettings, jsonEncode(s.toJson()));

  @override
  Future<void> saveStats(Stats s) async =>
      (await _p).setString(_kStats, jsonEncode(s.toJson()));

  @override
  Future<void> saveOnboarded(bool v) async => (await _p).setBool(_kOnboarded, v);

  @override
  Future<LibraryCache> loadLibrary() async {
    final p = await _p;
    final raw = p.getString(_kLibrary);
    if (raw == null) return const LibraryCache([], [], null);
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return LibraryCache(
        (j['files'] as List)
            .map((e) => LibraryFile.fromJson(e as Map<String, dynamic>))
            .toList(),
        ((j['roots'] as List?) ?? const []).cast<String>(),
        j['at'] == null ? null : DateTime.tryParse(j['at'] as String),
      );
    } catch (_) {
      return const LibraryCache([], [], null);
    }
  }

  @override
  Future<void> saveLibrary(LibraryCache c) async => (await _p).setString(
        _kLibrary,
        jsonEncode({
          'files': c.files.map((f) => f.toJson()).toList(),
          'roots': c.roots,
          'at': c.scannedAt?.toIso8601String(),
        }),
      );
}
