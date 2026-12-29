# TodoApp (Taskflow)

Full-stack Todo application built with **Serverpod 4.2.0** and **Flutter** targeting **Android, Web, and iOS**, with **authentication** (`serverpod_auth_idp` email OTP + JWT) and **caching** (`session.caches.global` backed by Redis with automatic in-memory fallback).

## Project Structure

- `todo_app_server/` — Serverpod backend (`TodoEndpoint`, PostgreSQL migrations, Redis caching, auth, and built Flutter web host)
- `todo_app_client/` — Generated Serverpod Dart client
- `todo_app_flutter/` — Responsive Material 3 Flutter app for Android, Web, and iOS

## Quick Start

### 1. Start PostgreSQL & Redis (Docker)
```powershell
cd todo_app_server
docker compose up -d postgres redis
```

### 2. Build & Run the Server (with native Argon2 assets)
On Windows, build the server with `dart build cli` so native libraries (`serverpod_argon2.dll`, `relic_native.dll`, `sqlite3.dll`) are bundled beside the executable:
```powershell
cd todo_app_server
dart build cli -t bin/main.dart -o build\server
.\build\server\bundle\bin\main.exe --apply-migrations
```

Endpoints:
- Web app: http://localhost:8082
- API server: http://localhost:8080
- Insights: http://localhost:8081

*(In local development, email OTP verification codes are printed in the server console.)*

### 3. Run Flutter Targets
- **Web** (rebuild bundle served by Serverpod):
  ```powershell
  cd todo_app_flutter
  flutter build web --base-href /
  ```
- **Android emulator**:
  ```powershell
  cd todo_app_flutter
  flutter run --dart-define=SERVER_URL=http://10.0.2.2:8080/
  ```
- **iOS simulator (macOS/Xcode)**:
  ```powershell
  cd todo_app_flutter
  flutter run --dart-define=SERVER_URL=http://localhost:8080/
  ```
- **Physical device**: pass `--dart-define=SERVER_URL=http://<your-lan-ip>:8080/`

### 4. Tests & Analysis
```powershell
cd todo_app_server
dart analyze
dart test

cd ..\todo_app_flutter
flutter analyze
flutter test
```
