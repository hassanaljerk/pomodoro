#!/usr/bin/env bash
#
# Generates the release keystore for this app and prints exactly which GitHub
# secrets to create.
#
# Requires `keytool` (JDK 17+):  pkg install openjdk-17  |  or use Android Studio.
#
# The keystore and its password are the app's identity: with them you can publish
# updates, without them you can never update this applicationId again. Back both
# up somewhere safe and offline. Never commit the .jks file.
set -euo pipefail

OUT="${1:-upload-keystore.jks}"
ALIAS="${KEY_ALIAS:-upload}"
VALIDITY_DAYS="${KEY_VALIDITY_DAYS:-10000}"
DNAME="${KEY_DNAME:-CN=Pomodoro, OU=Mobile, O=Pomodoro, L=Mobile, ST=Mobile, C=US}"

if ! command -v keytool >/dev/null 2>&1; then
  echo "error: keytool not found. Install a JDK 17 first:" >&2
  echo "  Termux:  pkg install openjdk-17" >&2
  echo "  Other:   use the JDK bundled with Android Studio" >&2
  exit 1
fi

if [[ -e "$OUT" ]]; then
  echo "error: $OUT already exists — refusing to overwrite a signing key." >&2
  echo "Move or rename it first if you really want a new one." >&2
  exit 1
fi

read -rsp "Keystore password (min 6 chars): " STORE_PASS; echo
read -rsp "Confirm password: " STORE_PASS2; echo

if [[ "$STORE_PASS" != "$STORE_PASS2" ]]; then
  echo "error: passwords do not match" >&2
  exit 1
fi
if [[ ${#STORE_PASS} -lt 6 ]]; then
  echo "error: password must be at least 6 characters" >&2
  exit 1
fi

# PKCS12 is the modern default; Android Gradle handles it natively.
keytool -genkeypair -v \
  -keystore "$OUT" \
  -alias "$ALIAS" \
  -keyalg RSA \
  -keysize 2048 \
  -validity "$VALIDITY_DAYS" \
  -storetype PKCS12 \
  -storepass "$STORE_PASS" \
  -keypass "$STORE_PASS" \
  -dname "$DNAME"

chmod 600 "$OUT"

echo
echo "──────────────────────────────────────────────────────────────"
echo "Keystore : $OUT"
echo "Alias    : $ALIAS"
echo
echo "Create these four repository secrets"
echo "(Settings → Secrets and variables → Actions → New repository secret):"
echo
echo "  ANDROID_KEYSTORE_BASE64    base64 of $OUT"
echo "  ANDROID_KEYSTORE_PASSWORD  the password you just entered"
echo "  ANDROID_KEY_ALIAS          $ALIAS"
echo "  ANDROID_KEY_PASSWORD       the same password (or the key password)"
echo
echo "Base64 command:"
echo "  GNU/Linux, Termux :  base64 -w 0 $OUT"
echo "  macOS             :  base64 -i $OUT"
echo
echo "With the GitHub CLI:"
echo "  base64 -w 0 $OUT | gh secret set ANDROID_KEYSTORE_BASE64"
echo "  gh secret set ANDROID_KEYSTORE_PASSWORD --body \"\$STORE_PASS\""
echo "  gh secret set ANDROID_KEY_ALIAS --body \"$ALIAS\""
echo "  gh secret set ANDROID_KEY_PASSWORD --body \"\$STORE_PASS\""
echo
echo "Then cut a release:  git tag v0.1.1 && git push origin v0.1.1"
echo "The APK is signed and its certificate is printed in the workflow log."
echo "──────────────────────────────────────────────────────────────"
