#!/usr/bin/env bash
# Applies D.P. Sharma & Co. branding to the Android project scaffolded by
# `flutter create --platforms=android .` in CI.
set -euo pipefail

MANIFEST="android/app/src/main/AndroidManifest.xml"

if [ ! -f "$MANIFEST" ]; then
  echo "error: $MANIFEST not found — run 'flutter create --platforms=android .' first." >&2
  exit 1
fi

# 1. App display name (shown under the launcher icon on the home screen).
#    NOTE: '&' must be escaped as '\&' inside sed's replacement text.
sed -i 's/android:label="[^"]*"/android:label="D.P. Sharma \& Co."/' "$MANIFEST"

# 2. Ensure INTERNET permission is present.
if ! grep -q 'android.permission.INTERNET' "$MANIFEST"; then
  sed -i '0,/<manifest[^>]*>/s//&\n    <uses-permission android:name="android.permission.INTERNET" \/>/' "$MANIFEST"
fi

echo "AndroidManifest.xml customized:"
grep -E 'android:label|INTERNET' "$MANIFEST" || true
