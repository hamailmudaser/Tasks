# Task Manager App (Flutter)

Flutter app with:
- Login via API + SharedPreferences token persistence
- Dashboard listing tasks from backend
- Add/Edit/Delete tasks
- Offline-first storage using Hive with manual Sync
- Theming with Material 3 (light/dark)

## Getting started

1) Ensure backend is running (see `../backend/README.md`). Default base URL: `http://localhost:8080`.

2) Install dependencies and run:
```bash
cd task6_login
flutter pub get
flutter run -d chrome   # or any device
```

3) Register and login:
- Register via API using a tool (or extend UI). Example:
```bash
curl -X POST http://localhost:8080/auth/register \
  -H 'Content-Type: application/json' \
  -d '{"email":"demo@example.com", "password":"password"}'
```
- Login from the app with the same credentials.

## Structure
- `lib/services/api_service.dart`: REST API client (Dio)
- `lib/services/local_store.dart`: Hive local storage and metadata
- `lib/providers/auth_provider.dart`: Auth/session state
- `lib/providers/task_provider.dart`: Task state + sync
- `lib/models/task.dart`: Task model
- `lib/screens/login_screen.dart`: Login UI
- `lib/screens/home_screen.dart`: Tasks dashboard
- `lib/theme/app_theme.dart`: Theming

## Offline + Sync
- Tasks are stored locally in Hive immediately.
- Manual Sync button sends local changes (since last sync) and pulls server updates.
- Conflict resolution: Last-writer-wins by `updatedAt` timestamp.

## Changing backend URL
- Default is `http://localhost:8080`. To change, update `LocalStore.setBaseUrl()` call or add a UI for settings.

## Endpoints used
See `../backend/README.md` for complete list and payloads.
