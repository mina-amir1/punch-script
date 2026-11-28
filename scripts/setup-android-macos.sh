#!/usr/bin/env bash
# Sets up an Android SDK + emulator on macOS (Apple Silicon) and creates an AVD.
# Re-runnable. Override defaults with env vars, e.g. API=34 AVD_NAME=test ./scripts/setup-android-macos.sh
set -euo pipefail

API="${API:-35}"
AVD_NAME="${AVD_NAME:-punch}"
DEVICE="${DEVICE:-pixel_7}"
IMAGE_TAG="${IMAGE_TAG:-google_apis_playstore}"   # or google_apis (rootable, no Play Store)
SDK="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
IMAGE="system-images;android-${API};${IMAGE_TAG};arm64-v8a"

[[ "$(uname -s)" == "Darwin" && "$(uname -m)" == "arm64" ]] || {
  echo "This script is for macOS on Apple Silicon." >&2; exit 1; }
command -v brew >/dev/null || {
  echo "Homebrew is required: https://brew.sh" >&2; exit 1; }

echo "==> Java 17 and Android command-line tools (Homebrew)"
brew list openjdk@17 >/dev/null 2>&1 || brew install openjdk@17
brew list --cask android-commandlinetools >/dev/null 2>&1 || brew install --cask android-commandlinetools
export JAVA_HOME="$(brew --prefix openjdk@17)/libexec/openjdk.jdk/Contents/Home"
export PATH="$JAVA_HOME/bin:$PATH"

mkdir -p "$SDK"
export ANDROID_HOME="$SDK" ANDROID_SDK_ROOT="$SDK"

echo "==> Accepting SDK licenses"
set +o pipefail
yes | sdkmanager --sdk_root="$SDK" --licenses >/dev/null
set -o pipefail

echo "==> Installing SDK packages into $SDK"
sdkmanager --sdk_root="$SDK" \
  "cmdline-tools;latest" "platform-tools" "emulator" \
  "platforms;android-${API}" "$IMAGE"

AVDMANAGER="$SDK/cmdline-tools/latest/bin/avdmanager"
if "$AVDMANAGER" list avd -c | grep -qx "$AVD_NAME"; then
  echo "==> AVD '$AVD_NAME' already exists"
else
  echo "==> Creating AVD '$AVD_NAME' ($IMAGE, $DEVICE)"
  echo no | "$AVDMANAGER" create avd -n "$AVD_NAME" -k "$IMAGE" -d "$DEVICE"
fi

cat <<MSG

Done. Add this to ~/.zshrc so adb/emulator are on PATH:

  export ANDROID_HOME="$SDK"
  export PATH="\$ANDROID_HOME/platform-tools:\$ANDROID_HOME/emulator:\$PATH"

Then start the emulator with: ./scripts/start-emulator.sh
MSG
