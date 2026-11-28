# punch-script

Local Android emulator setup for macOS (Apple Silicon) and a place to keep the apps to install on it.

## Requirements
- macOS on Apple Silicon, with [Homebrew](https://brew.sh)
- About 10 GB of free disk space for the SDK and system image

## Usage
```bash
./scripts/setup-android-macos.sh   # one-time: JDK 17, SDK, emulator, arm64 system image, AVD "punch"
./scripts/start-emulator.sh        # boot it (HEADLESS=1 for no window)
./scripts/install-apps.sh          # install everything in ./apks
```

Environment overrides: `API` (default 35), `AVD_NAME` (punch), `DEVICE` (pixel_7),
`IMAGE_TAG` (`google_apis_playstore`; use `google_apis` for a rootable image without the Play Store), `ANDROID_HOME`.

## Apps
Drop `.apk` files into `apks/`. Put split APKs for one app together in their own subfolder.
APK files are git-ignored.
