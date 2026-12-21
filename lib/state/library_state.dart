import 'package:flutter/widgets.dart';

import '../models/library_file.dart';
import '../services/library_service.dart';
import '../services/store.dart';

enum LibStatus { idle, needsAccess, needsFolder, scanning, ready, unsupported }

enum LibSort { modified, name, size }

/// Markdown files found on the device ("Files" tab).
class LibraryController extends ChangeNotifier with WidgetsBindingObserver {
  LibraryController(this._store);

  final AppStore _store;

  List<LibraryFile> files = [];
  List<String> extraRoots = [];
  LibStatus status = LibStatus.idle;
  String? error;
  DateTime? scannedAt;
  LibSort sort = LibSort.modified;
  bool _started = false;

  Future<void> init() async {
    final cache = await _store.loadLibrary();
    files = cache.files;
    extraRoots = cache.roots;
    scannedAt = cache.scannedAt;
    if (files.isNotEmpty) status = LibStatus.ready;
    WidgetsBinding.instance.addObserver(this);
  }

  /// Called the first time the Files tab is shown.
  void ensureStarted() {
    if (_started) return;
    _started = true;
    refresh();
  }

  List<LibraryFile> get sorted {
    final l = [...files];
    switch (sort) {
      case LibSort.modified:
        l.sort((a, b) => b.modified.compareTo(a.modified));
      case LibSort.name:
        l.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      case LibSort.size:
        l.sort((a, b) => b.size.compareTo(a.size));
    }
    return l;
  }

  void setSort(LibSort s) {
    sort = s;
    notifyListeners();
  }

  Future<void> refresh() async {
    if (!LibraryService.supported) {
      status = LibStatus.unsupported;
      notifyListeners();
      return;
    }
    if (status == LibStatus.scanning) return;

    if (LibraryService.isAndroid && !await LibraryService.hasAccess()) {
      status = LibStatus.needsAccess;
      notifyListeners();
      return;
    }
    final roots = LibraryService.isAndroid ? LibraryService.defaultRoots() : extraRoots;
    if (roots.isEmpty) {
      status = LibStatus.needsFolder;
      notifyListeners();
      return;
    }

    status = LibStatus.scanning;
    error = null;
    notifyListeners();
    try {
      files = await LibraryService.scan(roots);
      scannedAt = DateTime.now();
      status = LibStatus.ready;
      await _store.saveLibrary(LibraryCache(files, extraRoots, scannedAt));
    } catch (e) {
      error = 'Scan failed. Try again.';
      status = files.isEmpty ? LibStatus.idle : LibStatus.ready;
    }
    notifyListeners();
  }

  Future<void> requestAccess() async {
    final ok = await LibraryService.requestAccess();
    if (ok) {
      refresh();
    } else {
      status = LibStatus.needsAccess;
      notifyListeners();
    }
  }

  Future<void> addFolder(String path) async {
    if (!extraRoots.contains(path)) extraRoots = [...extraRoots, path];
    await refresh();
  }

  Future<void> removeFolder(String path) async {
    extraRoots = extraRoots.where((r) => r != path).toList();
    await refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Returning from the system "All files access" page.
    if (state == AppLifecycleState.resumed && status == LibStatus.needsAccess) {
      LibraryService.hasAccess().then((ok) {
        if (ok) refresh();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
