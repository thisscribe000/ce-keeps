# CE Keeps

Inventory tracker for church technical staff (sound, lighting, media).

## Features

- **Inventory Management** — Track equipment, quantities, locations, and availability
- **Check In/Out** — Manage who has what and where items are
- **Shows & Programs** — Create show lists with equipment needs
- **AI Show Builder** — Get intelligent equipment suggestions based on past events (requires Gemini API key)
- **Tips & Notes** — Knowledge base for technical staff

## Setup

```bash
flutter pub get
```

### Gemini AI (Optional)

For AI show builder features, set your Gemini API key when running:

```bash
flutter run --dart-define=GEMINI_API_KEY=your_key_here
```

For Android/iOS builds:

```bash
flutter build ios --dart-define=GEMINI_API_KEY=your_key_here
flutter build apk --dart-define=GEMINI_API_KEY=your_key_here
```

Get a free API key at https://makersuite.google.com/app/apikey

## Run

```bash
flutter run           # iOS/Android
flutter run -d chrome # Web
```

## Stack

- **Framework:** Flutter (iOS, Android, Web)
- **State:** Riverpod
- **Navigation:** GoRouter
- **AI:** Google Generative AI (Gemini)
- **Storage:** Local JSON file
