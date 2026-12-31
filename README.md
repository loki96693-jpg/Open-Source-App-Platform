# Open Source App Platform

A cross-platform starter monorepo for Android, Windows and the web.

## Stack
- **Backend:** Python 3.12, FastAPI, SQLModel
- **Database:** SQLite for local development; PostgreSQL for Docker/cloud
- **Website:** React, TypeScript, Vite
- **Mobile/Desktop:** Flutter (Android and Windows)
- **Automation:** GitHub Actions

## Included features
- Task create, list, update and delete API
- Task summary endpoint
- Task title search, completion filter and pagination
- React task dashboard
- Flutter task client
- Backend tests and CI workflow
- Cloud workflows for Android APK and Windows release builds

## Run backend locally
```bash
cd backend
python -m venv .venv
# Windows: .venv\\Scripts\\activate
# macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

Open http://127.0.0.1:8000/docs for interactive API documentation.

## Run website locally
```bash
cd web
npm install
npm run dev
```

## Run Flutter app locally
```bash
cd mobile
flutter create . --platforms=android,windows
flutter pub get
flutter test
flutter run
```

For an Android emulator, the default API URL is `http://10.0.2.2:8000`. For a physical phone, pass the computer's LAN IP:
```bash
flutter run --dart-define=API_BASE=http://192.168.1.10:8000
```

## Build APK and Windows app with GitHub Actions
1. Open the repository's **Actions** tab.
2. Select **Build Flutter Apps**.
3. Select **Run workflow** and confirm.
4. Download `android-apk` or `windows-release` under Artifacts after the run succeeds.

## Database with Docker
```bash
docker compose up --build
```

The compose file starts PostgreSQL and the API. Change the example database password before using this outside a local development environment.

## API
See [docs/API.md](docs/API.md).

## Production note
This repository is a development starter. Before public production use, add authentication/authorization, managed secrets, database migrations, backups, rate limiting, HTTPS and monitoring.
