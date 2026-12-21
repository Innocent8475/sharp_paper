#!/usr/bin/env bash
# One-shot project setup: platform folders, packages, app icon, splash, app name.
# Run from the repository root:  bash tool/setup.sh
set -euo pipefail

flutter create . --project-name sharp_paper --org com.sharppaper --platforms=android,ios,web
flutter pub get
dart run flutter_launcher_icons
dart run flutter_native_splash:create
python3 tool/patch_platforms.py
echo "Sharp Paper is ready. Run: flutter run"
