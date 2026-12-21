import '../models/doc.dart';

/// First-launch guide document.
List<Doc> seedDocs() {
  final now = DateTime.now();
  return [
    Doc(
      id: 'seed-guide',
      title: 'Getting Started',
      accent: 0,
      createdAt: now,
      updatedAt: now,
      content: '''# Getting Started

## Read first, edit when you want

Documents open as a clean, rendered page. Tap **Edit** to write, then tap the eye to go back to reading.

## What you can do

- [x] Open any Markdown file from your device
- [x] Browse every `.md` file on your phone in the **Files** tab
- [ ] Tap a checkbox in the reader to tick it off
- [ ] Export to PDF, HTML, Markdown or an image

## Formatting

Use **bold**, *italic*, ~~strikethrough~~ and [links](https://github.com/Innocent8475/sharp-paper).

> Good design is as little design as possible.

| Shortcut | Result |
| --- | --- |
| `# Title` | Big heading |
| `- item` | Bullet |
| `- [ ] task` | Checkbox |

```
Code blocks stay plain and readable.
```
''',
    ),
  ];
}
