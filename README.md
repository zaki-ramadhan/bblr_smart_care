# BBLR Smart Care

Mobile app for daily weight monitoring of low birth weight (BBLR) babies. Built with Flutter and Firebase.

## Features

- **Dashboard** — latest weight, daily gain, and target summary
- **Weight Input** — log daily weight with date, time, and optional note
- **Growth Chart** — 7/30/90-day trend visualization
- **Reminder** — scheduled daily weigh-in notification
- **Alerts** — rule-based alerts with severity levels
- **Notifications** — in-app notification inbox

## Tech Stack

| Layer | Choice |
|---|---|
| Framework | Flutter |
| Backend | Firebase Firestore |
| Charts | fl_chart |
| Notifications | flutter_local_notifications + firebase_messaging |
| Font | Inter (google_fonts) |

## Getting Started

### Prerequisites

- Flutter SDK ≥ 3.x
- Firebase project with Firestore enabled
- `flutterfire_cli` installed

### Setup

```bash
# Install dependencies
flutter pub get

# Configure Firebase (generates lib/firebase_options.dart)
flutterfire configure --project=<your-firebase-project-id>

# Run the app
flutter run
```

On first launch, the app automatically seeds Firestore with sample data if the database is empty.

## Project Structure

```
lib/
├── application/        # AppController (state) + AppScope (provider)
├── bootstrap/          # App initialization, Firebase setup, seeder
├── core/               # Theme, navigation, shared widgets
├── data/
│   ├── models/         # BabyProfile, WeightEntry, AlertItem, etc.
│   └── repositories/   # CareRepository (Firebase + Dummy)
├── features/
│   ├── auth/           # Login & register pages
│   ├── home/           # Dashboard
│   ├── weight/         # Weight input form
│   ├── growth/         # Growth chart
│   ├── reminders/      # Reminder settings
│   ├── alerts/         # Alert list
│   └── notifications/  # Notification inbox
└── main.dart
```

## Sensitive Files (do not commit)

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`
- `android/key.properties`, `*.jks`, `*.keystore`
