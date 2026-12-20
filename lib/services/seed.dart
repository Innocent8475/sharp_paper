import '../models/doc.dart';

/// Starter documents shown on first launch (mirrors the reference screens).
List<Doc> seedDocs() {
  final now = DateTime.now();
  return [
    Doc(
      id: 'seed-notes',
      title: 'Project Notes',
      accent: 0,
      autoTitle: true,
      createdAt: now.subtract(const Duration(days: 3)),
      updatedAt: now.subtract(const Duration(minutes: 2)),
      content: '''# Project Notes

## Your Ideas, Faster

Write in Markdown and see it come to life.

- [x] Build the UI
- [ ] Add export options

```js
console.log("Hello!");
```
''',
    ),
    Doc(
      id: 'seed-design',
      title: 'Design Ideas',
      accent: 1,
      autoTitle: true,
      createdAt: now.subtract(const Duration(days: 6)),
      updatedAt: now.subtract(const Duration(hours: 1)),
      content: '''# Design Ideas

## Principles

- Sharp edges, bold borders
- One accent colour per surface
- Typography first

> Good design is as little design as possible.

## Palette

| Name | Hex |
| --- | --- |
| Orange | #F26B22 |
| Teal | #1B9C90 |
| Navy | #111A2E |
''',
    ),
    Doc(
      id: 'seed-api',
      title: 'API Docs',
      accent: 2,
      autoTitle: true,
      createdAt: now.subtract(const Duration(days: 9)),
      updatedAt: now.subtract(const Duration(days: 2)),
      content: '''# API Docs

## GET /documents

Returns the list of documents.

```json
{
  "documents": [
    { "id": 1, "title": "Project Notes" }
  ]
}
```

1. Authenticate
2. Call the endpoint
3. Render the result
''',
    ),
  ];
}
