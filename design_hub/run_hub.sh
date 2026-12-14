#!/bin/sh
# Opens the Raptor design hub in Chrome with the latest git history.
# Usage (from anywhere): ./design_hub/run_hub.sh
set -e
cd "$(dirname "$0")"
command -v flutter >/dev/null 2>&1 || PATH="$HOME/flutter/bin:$PATH"
dart run tool/generate_history.dart
flutter run -d chrome
