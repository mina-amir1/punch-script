# punch-script

A free Android emulator that runs on GitHub Actions. No local install is needed.

## Run it
GitHub → **Actions** → **Android emulator** → **Run workflow**. Options:
- `apk_urls`: direct download links to APKs, separated by spaces (optional)
- `api_level`: Android version, default 34 (Android 14)
- `latitude` / `longitude`: optional GPS position for that run.
- `record_seconds`: screen recording length, default 30, 0 = off

The run boots the emulator and installs every APK in `apks/` plus any `apk_urls`. It launches each new app and runs `scripts/actions.sh` if that file exists.
When the run finishes, download the **android-results** artifact. It holds a screenshot per app, a final screenshot, `run.mp4`, the installed package list and logcat.

## Adding apps
- Commit `.apk` files to `apks/`. GitHub limits files to 100 MB.
- For an app split into several APKs, put its `.apk` files together in one subfolder, e.g. `apks/myapp/`.

## Automation
Create `scripts/actions.sh` with adb commands. For example:
```bash
adb shell input tap 540 1200
adb shell input text "hello"
```

## Live view in your browser
1. One time: Settings → Secrets and variables → Actions → **New repository secret**. Name it `VNC_PASSWORD` and give it a value of up to 8 characters.
2. Actions → **Android live (view in browser)** → Run workflow. Choose how many minutes to keep it open (up to 300).
3. After about 3 minutes, open the run. Its **Summary** shows a `https://….trycloudflare.com/vnc.html` link. Open it and enter your password.
4. Use the emulator with the mouse and keyboard. Cancel the run when you're done.
