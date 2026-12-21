import 'package:sharp_paper/models/doc.dart';
import 'package:sharp_paper/models/settings.dart';
import 'package:sharp_paper/services/store.dart';

/// In-memory [AppStore] for tests.
class MemoryStore implements AppStore {
  List<Doc>? docs;
  Settings settings = Settings();
  Stats stats = Stats();
  bool onboarded = false;
  LibraryCache library = const LibraryCache([], [], null);

  @override
  Future<StoreSnapshot> load() async => StoreSnapshot(docs, settings, stats, onboarded);
  @override
  Future<void> saveDocs(List<Doc> d) async => docs = d.map((x) => Doc.fromJson(x.toJson())).toList();
  @override
  Future<void> saveSettings(Settings s) async => settings = s;
  @override
  Future<void> saveStats(Stats s) async => stats = s;
  @override
  Future<void> saveOnboarded(bool v) async => onboarded = v;
  @override
  Future<LibraryCache> loadLibrary() async => library;
  @override
  Future<void> saveLibrary(LibraryCache c) async => library = c;
}
