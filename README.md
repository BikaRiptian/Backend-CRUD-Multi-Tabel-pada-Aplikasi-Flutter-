# flutter_applicattion_login_9_5

A new Flutter project.

## Added screens (Foodia UI)

I added a set of screens to replicate the provided screenshots (1–7):

- `lib/screens/splash_screen.dart` — Splash screen (screenshot 1)
- `lib/screens/onboarding_screen.dart` — Onboarding pages with PageView (screenshots 2–4)
- `lib/screens/continue_as_screen.dart` — "Continue as" role selection (screenshot 5)
- `lib/screens/login_screen.dart` — Login form (screenshot 6)
- `lib/screens/home_screen.dart` — Home/dashboard layout (screenshot 7)

Notes:
- This project intentionally uses built-in icons and placeholders for illustrations and fonts — no custom assets or Lottie animations are required.
- Routes are set up in `lib/main.dart`. App starts at Splash -> Onboarding -> Continue -> Login -> Home.

How to run:

```powershell
cd "d:\project kuliah\flutter_applicattion_login_9_5"
flutter pub get
flutter run
```

If you want to customize visuals later, add your own image assets and fonts to `pubspec.yaml` and replace the placeholder icons.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Backend (optional)

If you want to run the Node.js backend for testing API integration locally (SQLite is used by default):

1. Copy `.env.example` to `.env` and optionally set `JWT_SECRET`, `ADMIN_EMAIL`, and `ADMIN_PASSWORD` (defaults: `admin@foodia.local` / `admin123`).

```powershell
cd backend
cp .env.example .env
```

2. Install dependencies, initialize the SQLite DB (this also creates a seeded admin account), and start the server:

```powershell
npm install
npm run db:init
npm run dev
```

The API will be available on `http://localhost:3000/api` by default.

Notes on API base URL detection:
- The app auto-detects a suitable API base URL at startup:
	- Android emulator: `http://10.0.2.2:3000/api` (default)
	- iOS simulator / Desktop: `http://127.0.0.1:3000/api`
	- Web: uses `window.location.origin + '/api'` (useful if backend is served from same origin)
- To override the auto-detected value at runtime, call `ApiService.setBaseUrl('http://your.server:3000/api')` before making API calls.
