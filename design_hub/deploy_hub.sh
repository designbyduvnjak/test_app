#!/bin/sh
# Publishes the Raptor design hub to Firebase Hosting with the latest git history.
# Usage (from anywhere): ./design_hub/deploy_hub.sh
# First time only: npm install -g firebase-tools, firebase login, firebase use --add
set -e
cd "$(dirname "$0")"
command -v flutter >/dev/null 2>&1 || PATH="$HOME/flutter/bin:$PATH"
command -v firebase >/dev/null 2>&1 || { echo "Firebase CLI missing: npm install -g firebase-tools"; exit 1; }
[ -f .firebaserc ] || { echo "No Firebase project chosen yet: run 'firebase use --add' in design_hub/"; exit 1; }
flutter test
dart run tool/generate_history.dart
flutter build web --release
firebase deploy --only hosting
