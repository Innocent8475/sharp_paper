import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../markdown/md_html.dart';
import '../models/doc.dart';
import '../utils/format.dart';

enum ExportFormat { pdf, html, markdown, image }

extension ExportFormatX on ExportFormat {
  String get title => switch (this) {
        ExportFormat.pdf => 'PDF',
        ExportFormat.html => 'HTML',
        ExportFormat.markdown => 'Markdown',
        ExportFormat.image => 'Image',
      };

  String get fileNoun => switch (this) {
        ExportFormat.pdf => 'a PDF file',
        ExportFormat.html => 'an HTML file',
        ExportFormat.markdown => 'a Markdown file',
        ExportFormat.image => 'a PNG image',
      };
}

/// Real export pipeline. PDF uses the platform web renderer (same idea as
/// the browser print flow); everything is handed to the OS share sheet so the
/// user can save to Files / Drive or send it anywhere.
class ExportService {
  static Future<void> export(
    Doc doc,
    ExportFormat format, {
    GlobalKey? captureKey,
  }) async {
    final name = slug(doc.title);
    switch (format) {
      case ExportFormat.pdf:
        final html = buildHtml(title: doc.title, markdown: doc.content);
        try {
          // ignore: deprecated_member_use
          final bytes = await Printing.convertHtml(html: html);
          await Printing.sharePdf(bytes: bytes, filename: '$name.pdf');
        } catch (_) {
          // Fallback: system print dialog ("Save as PDF"), like browser print.
          await Printing.layoutPdf(
            name: name,
            // ignore: deprecated_member_use
            onLayout: (f) => Printing.convertHtml(html: html, format: f),
          );
        }
      case ExportFormat.html:
        final html = buildHtml(title: doc.title, markdown: doc.content);
        await _share(utf8.encode(html), '$name.html', 'text/html');
      case ExportFormat.markdown:
        await _share(utf8.encode(doc.content), '$name.md', 'text/markdown');
      case ExportFormat.image:
        final bytes = await _capture(captureKey);
        await _share(bytes, '$name.png', 'image/png');
    }
  }

  static Future<void> _share(List<int> bytes, String filename, String mime) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(Uint8List.fromList(bytes), mimeType: mime, name: filename)],
        fileNameOverrides: [filename],
      ),
    );
  }

  static Future<Uint8List> _capture(GlobalKey? key) async {
    await WidgetsBinding.instance.endOfFrame;
    final ctx = key?.currentContext;
    if (ctx == null) throw StateError('Nothing to capture');
    // ignore: use_build_context_synchronously
    final boundary = ctx.findRenderObject() as RenderRepaintBoundary;
    final ui.Image image = await boundary.toImage(pixelRatio: 2.5);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw StateError('Could not encode image');
    return data.buffer.asUint8List();
  }
}
