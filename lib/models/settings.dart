import 'package:material_ui/material_ui.dart';

class Settings {
  ThemeMode themeMode;

  /// Open existing documents in the reader (rendered) first.
  bool readerFirst;

  /// Ask before exporting.
  bool confirmExport;

  /// 0 = small, 1 = medium, 2 = large.
  int textSize;
  bool spellCheck;

  Settings({
    this.themeMode = ThemeMode.system,
    this.readerFirst = true,
    this.confirmExport = true,
    this.textSize = 1,
    this.spellCheck = false,
  });

  double get scale => const [0.9, 1.0, 1.15][textSize.clamp(0, 2)];

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'readerFirst': readerFirst,
        'confirmExport': confirmExport,
        'textSize': textSize,
        'spellCheck': spellCheck,
      };

  factory Settings.fromJson(Map<String, dynamic> j) => Settings(
        themeMode: ThemeMode.values.firstWhere(
          (m) => m.name == j['themeMode'],
          orElse: () => ThemeMode.system,
        ),
        readerFirst: (j['readerFirst'] as bool?) ?? (j['autoPreview'] as bool?) ?? true,
        confirmExport: (j['confirmExport'] as bool?) ?? (j['exportOptions'] as bool?) ?? true,
        textSize: (j['textSize'] as int?) ?? 1,
        spellCheck: (j['spellCheck'] as bool?) ?? false,
      );
}

class Stats {
  int created;
  int exports;
  Stats({this.created = 0, this.exports = 0});

  Map<String, dynamic> toJson() => {'created': created, 'exports': exports};

  factory Stats.fromJson(Map<String, dynamic> j) => Stats(
        created: (j['created'] as int?) ?? 0,
        exports: (j['exports'] as int?) ?? 0,
      );
}
