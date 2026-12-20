import 'package:material_ui/material_ui.dart';

class Settings {
  ThemeMode themeMode;
  bool autoPreview;
  bool exportOptions;
  bool lineNumbers;

  Settings({
    this.themeMode = ThemeMode.system,
    this.autoPreview = true,
    this.exportOptions = true,
    this.lineNumbers = false,
  });

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'autoPreview': autoPreview,
        'exportOptions': exportOptions,
        'lineNumbers': lineNumbers,
      };

  factory Settings.fromJson(Map<String, dynamic> j) => Settings(
        themeMode: ThemeMode.values.firstWhere(
          (m) => m.name == j['themeMode'],
          orElse: () => ThemeMode.system,
        ),
        autoPreview: (j['autoPreview'] as bool?) ?? true,
        exportOptions: (j['exportOptions'] as bool?) ?? true,
        lineNumbers: (j['lineNumbers'] as bool?) ?? false,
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
