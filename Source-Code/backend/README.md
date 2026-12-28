# WorryWindow Backend API

Lightweight, zero-dependency Dart REST API for **WorryWindow**. Persists worries, action steps, and Worry Window session records to `data/worry_window_db.json` with atomic writes and full CORS support.

## Run Locally

```powershell
cd c:\Projects\project-1\Common-Template\Source-Code\backend
dart run bin/server.dart
```

Default URL: `http://127.0.0.1:8081`

To reach it from a physical Android phone on the same Wi-Fi, bind to `0.0.0.0`:

```powershell
$env:HOST="0.0.0.0"; $env:PORT="8081"; dart run bin/server.dart
```

For the Android Emulator, use `http://10.0.2.2:8081` in the app's **Settings → Backend Sync**.

## API Endpoints

| Method | Route | Description |
|---|---|---|
| `GET` | `/api/health` | Health check, uptime, and record counts |
| `GET` | `/api/worries` | List all worries |
| `POST` | `/api/worries` | Create a worry |
| `PUT` | `/api/worries/:id` | Update a worry |
| `DELETE` | `/api/worries/:id` | Delete a worry and its action steps |
| `GET` | `/api/actions` | List action steps |
| `POST` | `/api/actions` | Create an action step |
| `PATCH` | `/api/actions/:id/toggle` | Toggle completion |
| `DELETE` | `/api/actions/:id` | Delete an action step |
| `GET` | `/api/sessions` | List Worry Window sessions |
| `POST` | `/api/sessions` | Save a Worry Window session |
| `GET` | `/api/insights` | Aggregated stats & category breakdown |
| `POST` | `/api/ai/reframe` | CBT-style reframing & action suggestions |
| `POST` | `/api/sync` | Bidirectional merge sync for mobile/web clients |
| `DELETE` | `/api/data` | Clear all server data |
