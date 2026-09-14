#!/usr/bin/env bash
# Applies EnaLisis-specific customizations to the Android project that
# `flutter create --platforms=android .` scaffolds in CI. Run this AFTER
# `flutter create` and BEFORE `flutter build apk`.
#
# We deliberately do NOT hand-maintain android/ in the repo: letting
# `flutter create` regenerate it on every CI run guarantees the Gradle
# wrapper, AGP and Kotlin versions always match whatever Flutter SDK
# version the workflow installs, instead of rotting out of sync.
set -euo pipefail

MANIFEST="android/app/src/main/AndroidManifest.xml"

if [ ! -f "$MANIFEST" ]; then
  echo "error: $MANIFEST not found — run 'flutter create --platforms=android .' first." >&2
  exit 1
fi

# 1. App display name (shown under the launcher icon on the home screen).
sed -i 's/android:label="[^"]*"/android:label="D.P Sharma & Co."/' "$MANIFEST"

# 2. Ensure INTERNET permission is present — required to reach
#    api.india.delta.exchange and api.ipify.org. Flutter's default
#    template already includes this, but we check defensively in case a
#    future template changes it.
if ! grep -q 'android.permission.INTERNET' "$MANIFEST"; then
  sed -i '0,/<manifest[^>]*>/s//&\n    <uses-permission android:name="android.permission.INTERNET" \/>/' "$MANIFEST"
fi

echo "AndroidManifest.xml customized:"
grep -E 'android:label|INTERNET' "$MANIFEST" || true
