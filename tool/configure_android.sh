#!/usr/bin/env bash
#
# Patches the Flutter-generated android/ folder with the settings this app needs.
#
# The android/ directory is not committed (see TASKS.md Task 10): it is produced
# by `flutter create --platforms=android` in CI and then adjusted here, so the
# template stays fresh and the repo stays free of Gradle wrapper binaries.
set -euo pipefail

MANIFEST="android/app/src/main/AndroidManifest.xml"

if [[ ! -f "$MANIFEST" ]]; then
  echo "error: $MANIFEST not found — run 'flutter create --platforms=android .' first" >&2
  exit 1
fi

# 1. Launcher label.
sed -i 's/android:label="[^"]*"/android:label="Pomodoro"/' "$MANIFEST"

# 2. Permissions used from Task 8 (notifications) onwards.
#    POST_NOTIFICATIONS  — required on Android 13+
#    VIBRATE             — haptic feedback when a phase ends
#    RECEIVE_BOOT_COMPLETED — lets scheduled notifications survive a reboot
if ! grep -q 'android.permission.POST_NOTIFICATIONS' "$MANIFEST"; then
  sed -i 's|^\(\s*\)<application|\1<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>\n\1<uses-permission android:name="android.permission.VIBRATE"/>\n\1<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>\n\n\1<application|' "$MANIFEST"
fi

echo "configured $MANIFEST:"
grep -E 'android:label|uses-permission' "$MANIFEST" || true
