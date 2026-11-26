# WhosPaying

A fun, standalone mobile app built with Flutter and Dart using MVVM architecture. WhosPaying settles the awkward moment when the bill arrives by randomly selecting "who pays" using fun, visible characteristics like "the one with the longest hair", "the tallest person", or "the one wearing the brightest color".

## Features

- **User Authentication**: Sign up and login with username/password. Passwords are hashed with SHA-256 + random salt. Sessions persist across app restarts. Logout available.
- **Group Setup**: Enter number of people, set gender for each person (Male/Female/Other), optional names, and number of payers.
- **Smart Selection**: Gender-aware characteristic selection - never suggests male-specific traits for all-female groups etc. Always ensures unique, valid results.
- **Fun Reveal**: Game-style reveal with animations. Shows characteristics one-by-one with "Reveal next".
- **Results Screen**: Final summary with all selected payers. Includes fallback: "If two people match, settle it with rock-paper-scissors!"
- **Replay Options**: "Spin again" for new random characteristics with same group, or "New group" to start over.
- **Bright Game-Like UI**: Vibrant colors, rounded buttons, card-based layout, animations. Respects system reduce-motion setting.
- **Offline-First**: No internet, no backend, no external APIs. All data stored locally with shared_preferences.
- **Responsive**: Works on small and large phones.

## Tech Stack

- **Framework**: Flutter
- **Language**: Dart (null safety)
- **Architecture**: MVVM (Model-View-ViewModel)
- **State Management**: Provider + ChangeNotifier
- **Local Storage**: shared_preferences
- **Cryptography**: crypto (SHA-256 hashing)

## Project Structure

```
lib/
  main.dart           # App entry point with Provider setup
  app.dart            # Root app widget
  core/               # Theme, constants, reusable widgets
  models/             # Data models (User, Person, Gender, Characteristic, GameResult)
  repositories/       # Data/services (AuthRepository, CharacteristicRepository)
  viewmodels/         # MVVM ViewModels (Auth, GroupSetup, Game)
  views/              # UI screens (Auth, Home, Setup, Reveal, Results)
test/                 # Unit tests and widget tests
```

## Getting Started

### Prerequisites

- Flutter SDK (>=3.0.0)
- Dart SDK (>=3.0.0)
- Android emulator or physical Android device

### Installation & Running

1. Navigate to project directory:
```bash
cd whos-paying/whos_paying
```

2. Get dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

### Testing

Run all tests:
```bash
flutter test
```

Run static analysis:
```bash
flutter analyze
```

## MVVM Flow

1. **View** (Widgets) displays state from ViewModel using Consumer/context.watch
2. **View** sends user actions to ViewModel via context.read
3. **ViewModel** (ChangeNotifier) contains business logic, calls repositories, updates state with notifyListeners()
4. **Model/Repository** handles pure data logic, validation, and persistence

## Key Design Decisions

- **Characteristic Pool**: Large built-in pool with gender-aware filtering. Universal fallbacks (superlatives) ensure results always exist. Avoids sensitive topics.
- **Password Security**: SHA-256 with random salt per user; never stored as plain text.
- **Local-Only**: Uses shared_preferences for users/session - no network dependencies.
- **Minimal Dependencies**: Only provider, shared_preferences, crypto as specified.
