# Video Walkthrough Script

Use this script to record a short demo video.

## 1. Intro (10s)
- Say: “This is a Flutter Task Manager with a Dart Shelf + Hive backend.”
- Describe: Login, CRUD tasks, offline storage, and sync.

## 2. Start backend (10s)
```bash
cd backend
dart pub get
DATA_DIR=.data PORT=8080 dart run bin/server.dart
```
- Show terminal logs: “Server listening on port 8080”.

## 3. Register a demo user (10s)
```bash
curl -X POST http://localhost:8080/auth/register \
  -H 'Content-Type: application/json' \
  -d '{"email":"demo@example.com","password":"password"}'
```
- Mention: You can skip if already registered.

## 4. Run Flutter app (15-30s)
```bash
cd task6_login
flutter pub get
flutter run -d chrome
```
- On login screen, enter `demo@example.com` / `password`.
- Submit and reach the Tasks screen.

## 5. Create and edit tasks (30-45s)
- Tap +, add a task title and optional description.
- Edit a task by tapping it; change text and save.
- Toggle complete via checkbox.
- Delete a task with the trash icon.

## 6. Offline and sync (20-30s)
- Stop the backend (or turn off internet), add a couple of tasks.
- Start the backend again, press the Sync button.
- Show that tasks persist and sync with server.

## 7. Theming (5-10s)
- Toggle system dark mode to see the app theme adapt.

## 8. Wrap up (5-10s)
- Summarize features and point to README files for setup and endpoints.
