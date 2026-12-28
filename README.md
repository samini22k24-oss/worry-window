# WorryWindow

> **"Don't worry all day. Give your worries just 15 minutes."**  
> **Core message:** *"Your worries can wait."*

A modern, calming, privacy-first **mental well-being mobile application** built with **Flutter & Dart** and paired with a lightweight **zero-dependency Dart REST API backend**.

---

## Project Details

| Field | Details |
|---|---|
| **Developer** | **Samini D** |
| **App Name** | **WorryWindow** |
| **Package ID** | `com.worrywindow.app.worry_window` (`v1.0.0+1`) |
| **Domain** | Mental Well-being / Personal Health & Self-Care |
| **Platform** | Android (APK) & Web |
| **End Users** | Students, working professionals, and anyone experiencing daily overthinking who prefers a private, offline-first self-care habit |

---

## Project Links

- **GitHub Repository:** https://github.com/samini22k24-oss/worry-window
- **Releases (Download APK):** https://github.com/samini22k24-oss/worry-window/releases
- **Issues / Feedback:** https://github.com/samini22k24-oss/worry-window/issues
- **Step-by-Step User & Developer Guides:** [GUIDES.md](GUIDES.md)
- **Flutter Source Code:** [Source-Code/](Source-Code/)
- **Backend REST API Guide:** [Source-Code/backend/README.md](Source-Code/backend/README.md)
- **APK Build & Install Guide:** [apk/README.md](apk/README.md)
- **Screenshots Folder:** [assets/README.md](assets/README.md)
- **Setup, Commit Agent & Keylogger Guide:** [setup/README.md](setup/README.md)
- **Keylogger Scripts & Usage:** [setup/keylogger/README.md](setup/keylogger/README.md)
- **Progression Changelog:** [CHANGELOG.md](CHANGELOG.md)
- **Template Build Prompt:** [PROMPT.md](PROMPT.md)

### Local Development URLs (when running locally)

- **Web Frontend:** `http://127.0.0.1:8080`
- **Backend Health Check:** `http://127.0.0.1:8081/api/health`
- **Backend Insights API:** `http://127.0.0.1:8081/api/insights`

---

## Repository Folder Structure

```text
worry-window/
├── Source-Code/                    # Flutter mobile/web app + Dart REST backend
│   ├── lib/                        # App screens, models, theme, widgets, services
│   │   ├── data/                   # Local storage, quotes, breathing data, sample data
│   │   ├── models/                 # Worry, ActionStep, ChatMessage, SessionRecord, AppSettings
│   │   ├── screens/                # Welcome, Home, Worries, Window, AI Care, Action Plan, Calm, Insights, Settings
│   │   ├── services/               # WorryController, AI Companion, Security, Notifications, Backend API
│   │   ├── theme/                  # Material 3 soft pastel light & dark themes
│   │   └── widgets/                # Charts, worry cards, PIN lock screen, backgrounds
│   ├── android/                    # Native Kotlin notification receivers & AlarmManager integration
│   ├── web/                        # Web launcher icons & manifest
│   ├── test/                       # Unit & widget tests (7/7 passing)
│   └── backend/                    # Zero-dependency Dart HttpServer REST API
│       ├── bin/server.dart         # API server source
│       ├── data/                   # Atomic JSON database (worry_window_db.json)
│       └── README.md               # API documentation
├── apk/                            # Release APK folder & install instructions
├── assets/                         # App screenshots & documentation assets
│   └── screenshots/
├── setup/                          # Project scaffolding, commit agent & Windows keylogger
│   ├── .agents/skills/             # commit-progression-changelog-builder skill
│   ├── keylogger/                  # Windows session keylogger source & PowerShell scripts
│   │   └── Windows/
│   │       ├── klog_main.cpp       # C++ hook source
│   │       ├── build.ps1           # Compile script
│   │       ├── run.ps1             # Start script
│   │       ├── check.ps1           # Status check script
│   │       └── logs/.gitkeep       # Logs stay local (*.log ignored for privacy)
│   ├── AGENTS.md
│   ├── COMMIT_COMMAND.md
│   └── README.md
├── CHANGELOG.md                    # Commit progression history
├── GUIDES.md                       # Complete user, developer, APK, backend & keylogger guides
├── PROMPT.md                       # Original project build prompt
├── opencode.json                   # Agent configuration
└── README.md                       # You are here
```

> **Privacy note on ignored files:** Compiled binaries (`setup/keylogger/Windows/klog_main.exe`, build outputs), raw keystroke logs (`setup/keylogger/Windows/logs/*.log`), and `Source-Code/android/local.properties` stay **local only** via `.gitignore` to protect personal data and credentials. The keylogger **source code and scripts** are included in `setup/keylogger/Windows/`.

---

## Key Features

- **Welcome & Onboarding:** Soft pastel intro with *"Your worries can wait."* and daily 15-minute window setup
- **Home Dashboard:** Today's worry count, parked count, resolved count, countdown timer, daily streak, progress bar, and rotating daily calm quote
- **Worry Management:** Add, edit, delete worries across 6 categories (*Studies, Career, Family, Relationships, Health, Personal*), intensity slider (`1–5`), and controllable toggle
- **Worry Parking & Time-Lock:** Anti-checking lock shield keeps parked worries tucked away outside your scheduled 15-minute window with a daily peek counter
- **Daily 15-Minute Worry Window Timer:** Animated countdown ring, one worry at a time, Start / Pause / Resume / End controls, and session completion summary
- **AI Care Companion:** Judgment-free chat, CBT-inspired thinking pattern detection, balanced thought reframing, 1-tap practical action steps, and crisis-safety helpline notice
- **Action Planning:** Linked task checklists with completion checkboxes, progress bar, and guidance for uncontrollable worries
- **Worry History & Reality Reflection:** Date-grouped history with search/filters and reflection outcomes (*Didn't Happen*, *Partially Happened*, *Happened*)
- **Insights & Progress Dashboard:** Total/resolved/outcome stats, donut chart (*Imagined vs. Actual Events*), 7D/30D trend bar chart, and category breakdown
- **Breathing & Relaxation Tools:** Box Breathing (4-4-4-4), 4-7-8 Calm Breath, Gentle 4-6 Reset, 5-4-3-2-1 sensory grounding, Shoulder & Jaw Release, and Circle of Control check
- **Privacy, Reminders & Sync:** Offline-first local storage, salted SHA-256 4-digit PIN lock, native Android reminders (`AlarmManager` + `BootReceiver`), single/all data deletion, and optional backend sync

---

## Technologies Used

| Layer | Technology |
|---|---|
| **Frontend / Mobile App** | Flutter `3.50.4`, Dart `3.14.4`, Material 3 (`material_ui`) |
| **Native Android** | Kotlin `MethodChannel`, `AlarmManager`, `NotificationManager`, `BootReceiver` |
| **Local Storage & Security** | `shared_preferences` (versioned JSON), `crypto` (salted SHA-256 PIN), `uuid`, `intl`, `http` |
| **UI & Charts** | Flutter `CustomPainter`, `AnimatedScale`, `AnimationController` |
| **Backend API** | Zero-dependency Dart `HttpServer` (`dart:io`), CORS-enabled REST API, atomic JSON persistence |
| **Testing & Build** | `flutter analyze` (0 issues), `flutter test` (7/7 passing), `flutter build apk --release` |

---

## Outcomes

- Reduces daytime overthinking by confining worry review to 15 minutes daily
- Helps users see objectively how many feared worries never actually happen
- Converts controllable worries into small, practical action steps
- Delivers a working Android release APK, live web app, and local Dart REST API backend

---

## App Flowchart

```text
A. Open App
   ↓
B. Welcome ("Your worries can wait.") & Set 15-Min Time
   ↓
C. Home Dashboard (Optional PIN Lock)
   ├──→ D. Park a Worry (Locked until window)
   ├──→ E. AI Care Companion (Chat & Reframe)
   ├──→ F. Breathe & Relax
   └──→ G. 15-Minute Worry Window Timer
           ↓
        H. Review One Worry → Resolve / Action Steps / Unresolved
           ↓
        I. History & Reality Check (Happened / Didn't / Partially)
           ↓
        J. Insights & Progress Charts
```

---

## Quick Start

```powershell
# 1. Clone the repository
git clone https://github.com/samini22k24-oss/worry-window.git
cd worry-window

# 2. Run the Flutter app (Web preview)
cd Source-Code
flutter pub get
flutter run -d web-server --web-port=8080 --web-hostname=127.0.0.1

# 3. Run the Backend API (in a second terminal)
cd Source-Code\backend
dart run bin/server.dart
```

For detailed instructions on **installing the APK**, **using every feature**, **connecting a physical phone to the backend**, **running tests**, and **using the keylogger scripts**, see **[GUIDES.md](GUIDES.md)**.
