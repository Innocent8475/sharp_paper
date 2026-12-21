# Contributing to Sharp Paper

Thanks for helping. Keep it sharp and simple.

## Setup

```bash
git clone https://github.com/Innocent8475/sharp-paper.git
cd sharp-paper
bash tool/setup.sh      # platform folders, packages, icon, splash, app name
flutter run
```

## Before you open a pull request

```bash
flutter analyze
flutter test
```

Both must pass.

## Guidelines

- One change per pull request, with a clear description.
- Follow the design language: hard 2px borders, hard offset shadows, small radius, Iconsax Plus **broken** icons only.
- No syntax highlighting or code-editor chrome in the editor. Writing comes first.
- Persistence goes through `AppStore`; file access through `FileIO`. Keep UI code free of `dart:io`.
- Add or update a test when you change behaviour in `lib/state`, `lib/models` or `lib/markdown`.
- Update `CHANGELOG.md`.

## Reporting bugs

Open an issue with your device, Android version, and the steps to reproduce.
