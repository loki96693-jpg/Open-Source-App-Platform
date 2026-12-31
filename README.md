# Open Source App Platform

Starter monorepo: FastAPI + PostgreSQL backend, React website, Flutter Android/Windows client.

## Features
- Health endpoint and task CRUD API
- SQLite for local development; PostgreSQL through DATABASE_URL
- React web dashboard
- Flutter Android + Windows starter client
- Pytest backend tests and GitHub Actions CI/build workflows

## Local backend
cd backend
pip install -r requirements.txt
uvicorn app.main:app --reload

## Local web
cd web
npm install
npm run dev

## Flutter
cd mobile
flutter create . --platforms=android,windows
flutter pub get
flutter build apk --release

See GitHub Actions for cloud builds. This is a starter project, not a production-secure deployment; add authentication, migrations, backups and monitoring before production.
