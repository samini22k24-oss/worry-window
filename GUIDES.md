# WorryWindow — Complete Guides

This document covers how to **use**, **run**, **build**, **install**, **sync**, and **verify** every part of the WorryWindow repository.

Back to overview: [README.md](README.md) · Repository: https://github.com/samini22k24-oss/worry-window

---

## 1. How to Use the App (User Guide)

1. **First-Time Setup**
   - On the Welcome screen (*"Your worries can wait."*), tap **Get Started**.
   - *(Optional)* Enter your display name.
   - Pick your daily **15-minute Worry Window** time (default `7:00 PM`).
   - Enable gentle reminders (on Android) and tap **Enter WorryWindow**.
   - *(Tip: Want to preview charts right away? Go to **Settings → Load Sample Data**.)*
2. **Park a Worry During the Day**
   - Tap **Park Worry** on **Home** or **Worries**.
   - Type the worry, choose a category (*Studies, Career, Family, Relationships, Health, Personal*), set intensity (`1–5`), and toggle whether part of it is controllable.
   - Outside your scheduled window, parked worries stay safely locked behind the anti-checking shield (with a peek counter and a button to take a 1-minute breath instead).
3. **Run Your 15-Minute Worry Window**
   - Open the **Window** tab (or tap **Start Worry Window** on Home).
   - Tap **Start Window** to start the countdown ring.
   - Review **one worry at a time**: tap **Reframe this thought**, then choose **Resolved**, **Action Step**, or **Unresolved**.
   - Use **Pause**, **Resume**, or **End** anytime.
4. **Action Plan**
   - Open **Home → Action Plan** (or **Worries → Actions**) to manage linked tasks, check off completed steps, and read guidance for uncontrollable worries.
5. **AI Care Companion**
   - Open **AI Care**, express what you are feeling (or tap a quick prompt), read the balanced perspective, and tap any suggested practical step to add it straight to your Action Plan.
   - Includes a non-diagnostic disclaimer and crisis helpline notice for severe distress.
6. **Breathe & Relax**
   - Tap the **air icon** on Home (or **Calm & Breathe**) for **Box Breathing**, **4-7-8 Calm Breath**, **Gentle 4-6 Reset**, **5-4-3-2-1 Sensory Grounding**, **Shoulder & Jaw Release**, and **Circle of Control Check**.
7. **Reflect & Check Insights**
   - In **Worries → History** (or the Home reflection banner), answer *"Did this worry actually happen?"* (`Didn't Happen`, `Partially Happened`, or `Happened`).
   - Open **Insights** to view summary counts, the **Imagined vs. Actual Events** donut chart, the **7D / 30D** progress bar chart, and the category breakdown.
8. **Settings & Privacy**
   - Switch **Light / Dark / System** theme.
   - Enable a **4-digit Privacy PIN Lock** (salted SHA-256 hash).
   - Adjust reminder times or tap **Send Test Notification** (Android).
   - Delete individual worries or tap **Delete All Personal Data** anytime.

---

## 2. Run the Flutter Frontend (Web or Android)

Prerequisites: **Flutter SDK `3.50+`** and **Dart SDK `3.14+`**.

```powershell
cd Source-Code
flutter pub get

# Quick web preview
flutter run -d web-server --web-port=8080 --web-hostname=127.0.0.1
# Open: http://127.0.0.1:8080

# Or run on Chrome
flutter run -d chrome --web-port=8080

# Or run on a connected Android phone / emulator
flutter run
```

---

## 3. Run the Verification Checks

```powershell
cd Source-Code
flutter analyze
flutter test
```

Expected results:
- `flutter analyze` → `No issues found!`
- `flutter test` → `All tests passed!` (7 unit & widget tests)

---

## 4. Build & Install the Android Release APK

### Build from source

```powershell
cd Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\worry_window-1.0.0.apk -Force
```

*(Optional App Bundle for Google Play)*:

```powershell
flutter build appbundle --release
```

### Install onto a connected Android device

Enable **Developer Options → USB Debugging** on your phone, connect via USB, then run:

```powershell
adb devices
adb install -r "apk\worry_window-1.0.0.apk"
```

If `adb` is not in your Windows `PATH`, call it directly from the Android SDK folder:

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" devices
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r "apk\worry_window-1.0.0.apk"
```

> **Signing note:** Release builds currently use Flutter's debug signing config for easy testing. Configure your own release keystore before publishing to Google Play.

---

## 5. Run & Connect the Dart REST Backend API

The backend uses zero external dependencies (`dart:io` `HttpServer`) and saves data atomically to `Source-Code/backend/data/worry_window_db.json`.

### Start locally (Web & desktop testing)

```powershell
cd Source-Code\backend
dart run bin/server.dart
# Listening on http://127.0.0.1:8081
```

### Start on your local Wi-Fi (physical Android phone)

```powershell
cd Source-Code\backend
$env:HOST="0.0.0.0"; $env:PORT="8081"; dart run bin/server.dart
```

### Connect inside the WorryWindow app

Open **Settings → Backend Sync (Optional)** and set **Server URL**:

| Client | Server URL |
|---|---|
| Web preview (`localhost:8080`) | `http://127.0.0.1:8081` |
| Android Emulator | `http://10.0.2.2:8081` |
| Physical Android phone (same Wi-Fi) | `http://<YOUR-PC-IP>:8081` |

Tap **Test Server Connection**, then **Sync Now**.

### Quick API test (PowerShell)

```powershell
Invoke-RestMethod "http://127.0.0.1:8081/api/health"
Invoke-RestMethod "http://127.0.0.1:8081/api/insights"
```

Full endpoint list: [Source-Code/backend/README.md](Source-Code/backend/README.md).

---

## 6. Windows Keylogger & Commit Agent (`setup/`)

This repository follows the template layout under `setup/`:

- **Keylogger source & scripts:** `setup/keylogger/Windows/`
  - `klog_main.cpp` — C++ Windows keyboard hook source
  - `build.ps1` — compiles `klog_main.cpp` using MSVC (`cl.exe`) from Visual Studio Build Tools (*Desktop development with C++*)
  - `run.ps1` — launches the logger with working directory set to `setup/keylogger/Windows/`
  - `check.ps1` — reports `BUILT` / `RUNNING` / `LOGGING` status and the newest log file
  - `logs/.gitkeep` — keeps the directory tracked in Git
- **Commit progression agent:** `setup/.agents/skills/commit-progression-changelog-builder/`

```powershell
cd setup\keylogger\Windows
.\build.ps1     # compile (requires MSVC / Visual Studio Build Tools)
.\run.ps1       # start logging locally
.\check.ps1     # inspect status
```

> **Important privacy rule:** Raw `.log` files in `setup/keylogger/Windows/logs/` and the compiled `klog_main.exe` are **intentionally ignored by `.gitignore`** and are **not pushed to GitHub**, because keystroke logs can contain sensitive personal data or credentials.

---

## 7. Security & Production Checklist

- Configure a **production release keystore** in `Source-Code/android/app/build.gradle.kts` before Play Store submission.
- Deploy the backend behind **HTTPS** and remove `android:usesCleartextTraffic="true"` from `Source-Code/android/app/src/main/AndroidManifest.xml`.
- Keep `Source-Code/android/local.properties`, keystores, API keys, and `*.log` files out of version control.
