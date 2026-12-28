PROJECT SUMMARY — WORRYWINDOW

1. Name of Developer:
    SAMINI D
2. App Name:
   WorryWindow
   Tagline: "Don't worry all day. Give your worries just 15 minutes."
   Package ID: com.worrywindow.app.worry_window (v1.0.0)


3. Domain:
   Mental Well-being / Personal Health & Self-Care

4. Features:
   - Welcome Screen ("Your worries can wait.") & daily 15-min window setup
   - Home Dashboard (today's worry count, countdown, streak, daily quote)
   - Worry Management (add, edit, delete, 6 categories, intensity, control toggle)
   - Worry Parking & Anti-Checking Lock Shield outside scheduled time
   - Daily 15-Minute Worry Window Timer (one worry at a time, Start/Pause/Resume/End)
   - AI Care Companion (empathetic chat, thought reframing, practical steps, safety disclaimer)
   - Action Planning (linked task checklists, completion tracking, uncontrollable tips)
   - Worry History & Reality Reflection (Happened / Didn't Happen / Partially Happened)
   - Insights Dashboard (donut chart, 7D/30D trend chart, category breakdown)
   - Breathing & Relaxation Tools (Box, 4-7-8, 4-6 breathing, 5-4-3-2-1 grounding)
   - Privacy, Reminders & Sync (local storage, 4-digit PIN lock, Android reminders, optional backend sync)

5. Technologies Used:
   - Frontend: Flutter 3.50.4, Dart 3.14.4, Material 3 (material_ui)
   - Native Android: Kotlin MethodChannel, AlarmManager, NotificationManager, BootReceiver
   - Storage & Security: shared_preferences (JSON), crypto (salted SHA-256 PIN), uuid, intl, http
   - UI & Charts: Flutter CustomPainter & animations
   - Backend API: Zero-dependency Dart HttpServer REST API with JSON file persistence
   - Testing & Build: flutter analyze, flutter test, flutter build apk --release

6. Outcomes:
   - Reduces daytime overthinking by confining worry to 15 minutes daily
   - Shows users how many feared worries never actually happen
   - Turns controllable worries into small, practical action steps
   - Delivers a working Android APK, live web app, and local REST API backend

7. Who Is the End User:
   - Students managing exams and academic stress
   - Working professionals handling deadlines and career pressure
   - Anyone experiencing daily overthinking who wants a private, offline-first self-care app

8. App Flowchart (Short, Lettered):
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