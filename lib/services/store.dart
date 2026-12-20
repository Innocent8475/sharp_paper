import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/doc.dart';
import '../models/settings.dart';

class StoreSnapshot {
  final List<Doc>? docs; // null => first launch
  final Settings settings;
  final Stats stats;
  final bool onboarded;
  StoreSnapshot(this.docs, this.settings, this.stats, this.onboarded);
}

/// Persistence seam. Swap this for a database / cloud implementation later.
abstract class AppStore {
  Future<StoreSnapshot> load();
  Future<void> saveDocs(List<Doc> docs);
  Future<void> saveSettings(Settings s);
  Future<void> saveStats(Stats s);
  Future<void> saveOnboarded(bool v);
}

class PrefsStore implements AppStore {
  static const _kDocs = 'sp.docs.v1';
  static const _kSettings = 'sp.settings.v1';
  static const _kStats = 'sp.stats.v1';
  static const _kOnboarded = 'sp.onboarded.v1';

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
    Settings settings = Settings();
    final s = p.getString(_kSettings);
    if (s != null) {
      try {
        settings = Settings.fromJson(jsonDecode(s) as Map<String, dynamic>);
      } catch (_) {}
    }
    Stats stats = Stats();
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
}
