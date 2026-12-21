<p align="center">
  <img src="assets/brand/logo.png" width="120" alt="Sharp Paper logo">
</p>

<h1 align="center">Sharp Paper</h1>

<p align="center">
  A sharp, fast Markdown reader and writer for Android.<br>
  Open any <code>.md</code> file, read it beautifully, edit it when you want, export it anywhere.
</p>

<p align="center">
  <a href="https://github.com/Innocent8475/sharp-paper/releases/latest"><b>Download the latest APK</b></a>
  &nbsp;·&nbsp;
  <a href="CHANGELOG.md">Changelog</a>
  &nbsp;·&nbsp;
  <a href="CONTRIBUTING.md">Contributing</a>
</p>

---

## Get the app

1. Go to **[Releases](https://github.com/Innocent8475/sharp-paper/releases/latest)**.
2. Download `app-release.apk` (or the `arm64-v8a` build for most modern phones).
3. Open it on your phone and allow "Install unknown apps" if Android asks.

Updates: download the newer APK from Releases and install over the old one. Your documents are kept.

## What it does

- **Reader first.** Documents open as a clean rendered page. Tap **Edit** to write, tap the eye to read again.
- **Finds your Markdown.** The **Files** tab lists every `.md` file on your phone. Open one and your edits save straight back to the file.
- **A writing surface, not a code editor.** Plain text, big type, undo/redo and a one-tap formatting bar. No syntax colours.
- **Rendered properly.** Headings, lists, task lists (tap a checkbox to tick it), tables, quotes, code blocks, links, images.
- **Outline.** Jump to any heading in long documents.
- **Export.** PDF, HTML, Markdown or a PNG snapshot, through your phone's share sheet.
- **Organise.** Pin, rename, duplicate, search. Light, dark or system theme. Three text sizes.
- **Private.** Everything stays on your device. No account, no ads, no tracking, no network calls.

## Permissions

| Permission | Why |
| --- | --- |
| All files access (Android) | Only to list and open `.md` files in the **Files** tab. Optional: you can use **Open Files** instead. |

## Build from source

You need [Flutter](https://docs.flutter.dev/get-started/install) (stable) and Python 3.

```bash
git clone https://github.com/Innocent8475/sharp-paper.git
cd sharp-paper
bash tool/setup.sh     # creates platform folders, installs packages, app icon, splash, app name
flutter run
flutter build apk --release
```

`tool/setup.sh` is safe to re-run. In CI, use it instead of a bare `flutter create` step.

## Project layout

```
assets/brand/    app icon, splash and logo
assets/fonts/    Plus Jakarta Sans, JetBrains Mono (OFL)
lib/models/      Doc, Settings, LibraryFile
lib/services/    storage, file I/O, device scan, export, pickers
lib/state/       AppState, LibraryController (provider)
lib/markdown/    renderer, HTML builder, formatting actions
lib/widgets/     shared UI (sharp boxes, buttons, dialogs, nav)
lib/screens/     welcome, home, files, document (read/edit), export, settings, stats
tool/            setup + platform patch scripts
test/            unit tests
```

## Roadmap

- Open `.md` files from other apps ("Open with Sharp Paper")
- Find in document
- Folder bookmarks and favourites
- Table of contents in exports
- Localisation

Ideas and pull requests are welcome.

## Credits

Icons: [Iconsax Plus](https://pub.dev/packages/iconsax_plus). Fonts: Plus Jakarta Sans and JetBrains Mono (SIL Open Font License). Markdown parsing: [`markdown`](https://pub.dev/packages/markdown).

## License

[MIT](LICENSE) © Innocent
