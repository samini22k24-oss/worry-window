# apk/

Release APKs are copied here after a build. Generated artifacts — do not edit by hand.

## Current Build

- Expected file name: `worry_window-1.0.0.apk` (package `com.worrywindow.app.worry_window`, `v1.0.0+1`)
- Built APK binaries (`*.apk` / `*.aab`) are large (50+ MB) and are best distributed via **[GitHub Releases](https://github.com/samini22k24-oss/worry-window/releases)** rather than committed directly to Git.

## Build & Copy

```powershell
cd ..\Source-Code
flutter build apk --release
Copy-Item ..\Source-Code\build\app\outputs\flutter-apk\app-release.apk .\worry_window-1.0.0.apk -Force
```

## Install on an Android Phone

```powershell
adb install -r .\worry_window-1.0.0.apk
```

If `adb` is not in your Windows `PATH`, run it directly from the Android SDK:

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r .\worry_window-1.0.0.apk
```

Release builds currently use the Flutter debug signing config. Configure a production keystore before publishing to a store.
