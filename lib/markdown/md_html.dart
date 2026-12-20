import 'dart:convert';

import 'package:markdown/markdown.dart' as md;

/// Builds a complete, self-contained, print-ready HTML document.
/// Used for both "Export to HTML" and PDF generation.
String buildHtml({required String title, required String markdown}) {
  final body = md.markdownToHtml(
    markdown,
    extensionSet: md.ExtensionSet.gitHubWeb,
  );
  final safeTitle = const HtmlEscape().convert(title);
  return '''<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>$safeTitle</title>
<style>
  @page { size: A4; margin: 18mm 16mm; }
  * { box-sizing: border-box; }
  html { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
  body {
    margin: 0 auto; max-width: 760px; padding: 32px 24px 64px;
    background: #FCF4E3; color: #111A2E;
    font-family: "Plus Jakarta Sans", -apple-system, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
    font-size: 17px; line-height: 1.65;
  }
  @media print { body { background: #fff; padding: 0; max-width: none; } }
  h1, h2, h3, h4 { line-height: 1.15; letter-spacing: -0.02em; font-weight: 800; margin: 1.6em 0 .5em; }
  h1 { font-size: 2.3em; margin-top: 0; }
  h2 { font-size: 1.7em; color: #1B9C90; }
  h3 { font-size: 1.3em; }
  p, ul, ol, blockquote, pre, table { margin: 0 0 1em; }
  a { color: #1B9C90; font-weight: 700; }
  img { max-width: 100%; border-radius: 6px; }
  hr { border: 0; border-top: 2px solid #111A2E; margin: 2em 0; }
  code { font-family: "JetBrains Mono", ui-monospace, Menlo, Consolas, monospace; font-size: .88em;
         background: rgba(242,107,34,.13); color: #C2480C; padding: .1em .35em; border-radius: 4px; }
  pre { background: #111A2E; color: #FCF4E3; padding: 16px; border-radius: 8px; overflow-x: auto; page-break-inside: avoid; }
  pre code { background: none; color: inherit; padding: 0; font-size: .9em; }
  blockquote { border-left: 4px solid #F26B22; background: rgba(242,107,34,.09); padding: .6em 1em; color: #5A6074; font-style: italic; }
  blockquote p:last-child { margin-bottom: 0; }
  table { border-collapse: collapse; width: 100%; }
  th, td { border: 1.5px solid #111A2E; padding: 8px 12px; text-align: left; }
  th { background: rgba(17,26,46,.06); font-weight: 800; }
  li > input[type=checkbox] { accent-color: #F26B22; width: 1.05em; height: 1.05em; margin: 0 .55em 0 0; vertical-align: -.12em; }
  li:has(> input[type=checkbox]) { list-style: none; margin-left: -1.3em; }
  tr, img { page-break-inside: avoid; }
</style>
</head>
<body>
$body
</body>
</html>
''';
}
