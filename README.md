# Sharp Paper

A Markdown workspace for Android / iOS. Write, preview, export.

## Requirements
- Flutter stable (latest). Dart >= 3.5.
- Android: nothing special. Edge-to-edge is set in `lib/main.dart`.

## Run it
```bash
flutter create . --project-name sharp_paper --org com.sharppaper --platforms=android,ios,web
flutter pub get
flutter run                # device
flutter run -d chrome      # quick web preview (PDF export is mobile-only)
```
`flutter create .` only adds the platform folders; it keeps `lib/`, `pubspec.yaml` and `assets/`.

## What is real
- Create / open `.md` files from the device, edit with syntax colouring, format toolbar (bold, italic, link, image, more).
- Live rendered preview (own renderer on the `markdown` package). Tap task checkboxes in the preview to toggle them in the source.
- Export: PDF (HTML rendered by the platform web view via `printing`, falls back to the system print dialog / Save as PDF), HTML, Markdown, PNG snapshot. All go through the OS share sheet.
- Documents, settings and stats persist locally (`shared_preferences`). Persistence sits behind `AppStore` in `lib/services/store.dart`.
- Auto Preview: opening a document from the list lands on the preview; back goes to the editor.
- Export Options: on = confirmation dialog first; off = export immediately.
- Line Numbers: gutter in the editor.
- Edge-to-edge with insets; Android fallback minimums in `lib/utils/insets.dart`.

## What is mocked / assumed
- Three starter documents (Project Notes, Design Ideas, API Docs) on first launch.
- "98% Happy Users" on the stats screen is a static placeholder.
- Files tab = same list, sorted A-Z, with an "open file from device" button.
- Illustrations (document art, stairs) are drawn in code, approximating the mockup.
- Editor top-right icon is `eye` (switches to preview); the mockup glyph has no exact Iconsax Plus match.

## Structure
```
assets/fonts/   Plus Jakarta Sans + JetBrains Mono (variable, OFL)
lib/theme/      tokens, type, theme
lib/models/     Doc, Settings, Stats
lib/services/   store, export, file picker, seed
lib/state/      AppState (ChangeNotifier via provider)
lib/markdown/   renderer, html builder, editor highlighter, actions
lib/widgets/    shared sharp UI pieces, export flow, dialogs
lib/screens/    welcome, editor, preview, export, projects, settings, stats, shell
```
