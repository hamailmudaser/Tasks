# Task Manager Backend (Dart + Shelf + Hive)

A minimal backend implementing user auth and task CRUD with offline sync support.

## Run locally

```bash
cd backend
dart pub get
DATA_DIR=.data PORT=8080 dart run bin/server.dart
```

## Data storage
- Hive boxes:
  - `users` (id, email, passwordHash)
  - `tokens` (token -> { userId, createdAt })
  - `tasks` (id, userId, title, description, completed, updatedAt, deleted)

## Auth
- Register: `POST /auth/register` { email, password }
- Login: `POST /auth/login` { email, password }
  - Returns: `{ token, user }`
- Use header: `Authorization: Bearer <token>`

## Tasks
- List: `GET /tasks`
- Create: `POST /tasks` { title, description?, completed? }
- Update: `PUT /tasks/:id` { title?, description?, completed? }
- Delete: `DELETE /tasks/:id` (soft delete)

## Sync
- `POST /sync`
Request:
```json
{
  "since": 0,
  "changes": [
    {
      "id": "task-id-optional",
      "userId": "<userId>",
      "title": "Title",
      "description": "...",
      "completed": false,
      "updatedAt": 1739999999999,
      "deleted": false
    }
  ]
}
```
Response:
```json
{
  "since": 1740000000000,
  "changes": [ { ... server changes since input 'since' ... } ]
}
```

## Notes
- Last-writer-wins based on `updatedAt` epoch ms.
- This is a demo backend: do not use in production without improvements (password salt, token expiry, validation, etc.).
