WorryWindow
===========

> Don't worry all day. Give your worries just 15 minutes.
> Your worries can wait.

A modern, calming, privacy-first mental well-being mobile application built with Flutter and Dart, paired with a lightweight, zero-dependency Dart REST API backend.

Project Overview
----------------

| Field | Details |
| --- | --- |
| Developer | Samini D |
| Application Name | WorryWindow |
| Package ID | `com.worrywindow.app.worry_window` |
| Version | `1.0.0+1` |
| Domain | Mental Well-being / Personal Health & Self-Care |
| Platform | Android (APK) & Web |
| Target Users | Students, working professionals, and anyone experiencing daily overthinking |

Project Links
-------------

- GitHub Repository: [samini22k24-oss/worry-window](https://github.com/samini22k24-oss/worry-window)
- Download APK (Releases): [worry-window/releases](https://github.com/samini22k24-oss/worry-window/releases)
- Issues & Feedback: [worry-window/issues](https://github.com/samini22k24-oss/worry-window/issues)
- User & Developer Guides: [GUIDES.md](GUIDES.md)
- Flutter Source Code: [Source-Code/](Source-Code/)
- Backend REST API Guide: [Source-Code/backend/README.md](Source-Code/backend/README.md)
- APK Build & Installation: [apk/README.md](apk/README.md)
- Screenshots & Assets: [assets/README.md](assets/README.md)
- Setup & Commit Agent Guide: [setup/README.md](setup/README.md)
- Keylogger Source & Scripts: [setup/keylogger/](setup/keylogger/)
- Keylogger Documentation: [setup/keylogger/README.md](setup/keylogger/README.md)
- Changelog: [CHANGELOG.md](CHANGELOG.md)
- Original Build Prompt: [PROMPT.md](PROMPT.md)

Local Development URLs

| Service | URL |
| --- | --- |
| Web Frontend | http://127.0.0.1:8080 |
| Backend Health Check | http://127.0.0.1:8081/api/health |
| Backend Insights API | http://127.0.0.1:8081/api/insights |

Repository Structure
--------------------

```text
worry-window/
├── Source-Code/                    (Flutter mobile/web app and Dart REST backend)
│   ├── lib/
│   │   ├── data/                   (Local storage, quotes, breathing and sample data)
│   │   ├── models/                 (Worry, ActionStep, ChatMessage, SessionRecord, AppSettings)
│   │   ├── screens/                (App screens and sheets)
│   │   ├── services/               (WorryController, AI Companion, Security, Notifications, API)
│   │   ├── theme/                  (Material 3 soft pastel light & dark themes)
│   │   └── widgets/                (Charts, worry cards, PIN lock screen, backgrounds)
│   ├── android/                    (Native Kotlin AlarmManager & notification receivers)
│   ├── web/                        (Web icons and manifest)
│   ├── test/                       (Unit and widget tests)
│   └── backend/
│       ├── bin/server.dart         (Zero-dependency Dart REST API server)
│       ├── data/                   (Atomic JSON database: worry_window_db.json)
│       └── README.md               (Backend API endpoint documentation)
├── apk/                            (Release APK folder and install guide)
├── assets/
│   └── screenshots/                (Documentation screenshots)
├── setup/
│   ├── .agents/skills/             (Commit progression changelog builder skill)
│   ├── keylogger/
│   │   └── Windows/                (C++ hook source, build/run/check scripts, logs/.gitkeep)
│   ├── AGENTS.md
│   ├── COMMIT_COMMAND.md
│   └── README.md
├── CHANGELOG.md
├── GUIDES.md
├── PROMPT.md
├── opencode.json
└── README.md
```

> Privacy Note: Compiled binaries (including `klog_main.exe`), raw keystroke logs (`*.log`), and local Android configuration files (`android/local.properties`) are excluded via `.gitignore` to protect personal data and credentials. The keylogger source code and scripts are included under [setup/keylogger/Windows/](setup/keylogger/Windows/).

Key Features
------------

1. Welcome & Onboarding
   - Calming pastel introduction with the message "Your worries can wait."
   - Optional display name setup.
   - Daily 15-minute Worry Window scheduling and reminder toggle.

2. Home Dashboard
   - Today's worry count, parked count, and resolved count.
   - Live countdown until the next Worry Window (or open status).
   - Daily streak counter and action progress bar.
   - Quick-action shortcuts and rotating daily calm quotes.

3. Worry Management
   - Add, edit, and delete worries privately.
   - Six categories: Studies, Career, Family, Relationships, Health, and Personal.
   - Worry intensity slider (1–5) and controllable toggle.

4. Worry Parking & Time Lock
   - Anti-checking lock shield hides parked worries outside your scheduled window.
   - Daily peek counter encourages postponing unnecessary checks.
   - One-tap shortcut to a quick breathing exercise instead of peeking.

5. Daily 15-Minute Worry Window
   - Animated countdown ring with Start, Pause, Resume, and End controls.
   - Focused one-worry-at-a-time review flow.
   - Session completion summary with reviewed, resolved, and action counts.

6. AI Care Companion
   - Judgment-free conversational interface.
   - CBT-inspired thinking pattern detection (catastrophizing, all-or-nothing, mind reading, fortune telling).
   - Balanced thought reframing and one-tap practical action steps.
   - Non-diagnostic disclaimer and crisis-safety helpline notice.

7. Action Planning
   - Linked task checklists with completion checkboxes.
   - Progress bar tracking completed steps.
   - Practical grounding guidance for worries outside your control.

8. Worry History & Reality Reflection
   - Date-grouped worry history with search, category, and status filters.
   - Reflection flow asking whether each worry actually happened:
     - Didn't Happen
     - Partially Happened
     - Happened

9. Insights & Progress Dashboard
   - Total, resolved, didn't-happen, and completed action step counts.
   - Imagined vs. Actual Events donut chart.
   - 7-day and 30-day trend bar charts.
   - Category-wise progress breakdown.

10. Breathing & Relaxation Tools
    - Box Breathing (4-4-4-4), 4-7-8 Calm Breath, and Gentle 4-6 Reset.
    - 5-4-3-2-1 Sensory Grounding checklist.
    - Shoulder & Jaw Release and Circle of Control exercises.

11. Privacy, Reminders & Sync
    - Offline-first local storage that persists across app restarts.
    - Optional 4-digit PIN lock stored as a salted SHA-256 hash.
    - Native Android daily reminders via AlarmManager and BootReceiver.
    - Delete individual worries or wipe all personal data.
    - Optional manual backend synchronization.

Technologies Used
-----------------

| Layer | Technologies |
| --- | --- |
| Frontend & Mobile | Flutter 3.50.4, Dart 3.14.4, Material 3 (`material_ui`) |
| Native Android | Kotlin MethodChannel, AlarmManager, NotificationManager, BootReceiver |
| Local Storage | `shared_preferences` (versioned JSON persistence) |
| Security | `crypto` (salted SHA-256 PIN hashing) |
| Utilities | `uuid`, `intl`, `http` |
| UI & Animations | `CustomPainter`, `AnimatedScale`, `AnimationController` |
| Backend | Zero-dependency Dart `HttpServer` (`dart:io`), CORS-enabled REST API |
| Backend Database | Atomic JSON file persistence (`worry_window_db.json`) |
| Testing & Build | `flutter analyze`, `flutter test`, `flutter build apk --release` |

Application Outcomes
--------------------

1. Reduces daytime overthinking by confining worry review to a dedicated 15-minute window.
2. Helps users measure how many feared situations never actually happen.
3. Converts controllable worries into small, practical action steps.
4. Supports calmer emotional awareness, reflection, and self-care habits.
5. Provides a privacy-first, offline-friendly experience with optional sync.
6. Delivers a tested Android release APK, live web app, and local Dart REST API backend.

Application Flowchart
---------------------

```text
A. Open Application
       |
       v
B. Welcome & Onboarding
   Set Daily 15-Minute Window
       |
       v
C. Home Dashboard
   Optional PIN Lock
       |
       |-------------------------------|
       |               |               |
       v               v               v
D. Park a Worry   E. AI Care       F. Breathe &
   & Time Lock       Companion        Relax
       |
       v
G. Daily 15-Minute Worry Window
       |
       v
H. Review One Worry
       |
       |-------------------------------|
       |               |               |
       v               v               v
    Resolve        Action Steps    Unresolved
       |               |               |
       |---------------|---------------|
                       |
                       v
              I. Worry History
                 & Reality Check
                       |
                       v
              J. Insights & Progress
```

Quick Start
-----------

Step 1: Clone the Repository

```powershell
git clone https://github.com/samini22k24-oss/worry-window.git
cd worry-window
```

Step 2: Run the Flutter Web Application

```powershell
cd Source-Code
flutter pub get
flutter run -d web-server --web-port=8080 --web-hostname=127.0.0.1
```

Step 3: Start the Backend API

Open a second terminal:

```powershell
cd Source-Code/backend
dart run bin/server.dart
```

Step 4: Access the Application

- Web Frontend: http://127.0.0.1:8080
- Backend Health Check: http://127.0.0.1:8081/api/health
- Backend Insights API: http://127.0.0.1:8081/api/insights

For detailed instructions on APK installation, all app features, physical phone Wi-Fi sync, testing, and keylogger scripts, see [GUIDES.md](GUIDES.md).

Testing & Build Status
----------------------

| Verification | Result |
| --- | --- |
| Flutter Analyze | 0 issues |
| Flutter Unit & Widget Tests | 7/7 passing |
| Android Release APK | Built cleanly (`52.2 MB`) |
| Web Application | Supported |
| Dart REST API | Verified locally |

---

WorryWindow — Your worries can wait.
A small 15-minute habit for a calmer day.
