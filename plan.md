# WhosPaying - Project Plan

## 1. Summary

WhosPaying is a fun, standalone mobile app built with Flutter and Dart using MVVM architecture. It settles the awkward moment when a bill arrives by randomly selecting "who pays" using fun, visible characteristics like "the one with the longest hair", "the tallest person", or "the one wearing the brightest color". The app is entirely offline, includes user authentication with secure password hashing, and provides a game-like reveal experience.

## 2. Tech Stack and Packages

| Package | Purpose | Justification |
|---|---|---|
| `flutter` | Framework | Cross-platform UI framework for building mobile apps. |
| `dart` | Language | Primary language for Flutter development with null safety. |
| `provider` | State Management | Lightweight MVVM state management via ChangeNotifier; widely used, well-documented. |
| `shared_preferences` | Local Storage | Stores users, hashed passwords, salts, and session state offline. Simple key-value storage. |
| `crypto` | Cryptography | Hashes passwords with SHA-256 and random salts. Ensures no plain-text passwords stored. |

**Notes:** No external APIs, no backend, no network-loaded fonts/images. Only minimal dependencies as specified.

## 3. MVVM Architecture Explanation

### Overview
We will use the Model-View-ViewModel pattern with Provider + ChangeNotifier.

### Model
Contains pure Dart classes and business/service logic. No Flutter widgets, no BuildContext, no UI.
- **Entities/Models**: `User`, `Person`, `Gender` (enum), `Characteristic`, `GameResult`
- **Repositories/Services**: `AuthRepository` (signup, login, session persistence, password hashing/verification), `CharacteristicRepository` (characteristic pool, selection logic)

### ViewModel
Extends ChangeNotifier, holds screen state, exposes state to Views, calls notifyListeners() on changes. No widgets or BuildContext.
- `AuthViewModel` - manages auth flow (login/signup), validation, error messages
- `GroupSetupViewModel` - manages group setup (people count, genders, names, payer count), validation
- `GameViewModel` - manages reveal flow, produces results, handles spin again/new group

### View
Pure Flutter widgets/screens. Reads state via `Consumer<T>` or `context.watch<T>`. Dispatches actions via `context.read<T>`. No business logic, validation, hashing, or storage.

### Data Flow
1. View captures user input → calls ViewModel method
2. ViewModel performs validation/business logic (may call Repository)
3. ViewModel updates internal state and calls `notifyListeners()`
4. View rebuilds based on new state from ViewModel
5. Repositories handle data persistence/access (shared_preferences, in-memory pools)

## 4. Folder/File Structure

```
whos-paying/
  plan.md
  README.md
  whos_paying/
    assets/
      (no font/images; may be empty or omitted)
    lib/
      main.dart
      app.dart
      core/
        constants.dart        # colors, spacing, text styles, animation durations, app constants
        theme.dart            # ThemeData (bright, game-like theme)
        utils.dart            # helpers
        widgets/
          custom_button.dart
          custom_card.dart
          fade_slide.dart
          loading_indicator.dart
          app_logo.dart
      models/
        characteristic.dart   # Characteristic class, GenderRequirement? 
        game_result.dart      # GameResult model
        gender.dart           # Gender enum
        person.dart           # Person model (name, gender)
        user.dart             # User model
      repositories/
        auth_repository.dart  # auth logic, hashing, session
        characteristic_repository.dart  # pool + selection logic
      viewmodels/
        auth_viewmodel.dart
        game_viewmodel.dart
        group_setup_viewmodel.dart
      views/
        auth/
          auth_screen.dart
        home/
          home_screen.dart
        setup/
          group_setup_screen.dart
        reveal/
          reveal_screen.dart
        results/
          results_screen.dart
    test/
      models/
        person_test.dart
        characteristic_test.dart
      repositories/
        auth_repository_test.dart
        characteristic_repository_test.dart
      viewmodels/
        auth_viewmodel_test.dart
        group_setup_viewmodel_test.dart
        game_viewmodel_test.dart
      widget/
        auth_screen_test.dart
```

## 5. Screens and User Flow

### Screens
1. **Welcome/Auth** (`auth_screen.dart`) - Login + Sign up tabs
2. **Home** (`home_screen.dart`) - Shows "Hi, <username>!" and "Start New Game" / "Logout"
3. **Group Setup** (`group_setup_screen.dart`) - Enter number of people, gender for each (Male/Female/Other), optional name, number of payers
4. **Reveal** (`reveal_screen.dart`) - Game-style reveal showing each selected characteristic one by one (spinning/flip animation) with "Reveal next" button
5. **Results** (`results_screen.dart`) - Final summary of all selected payers/characteristics. Shows fallback: "If two people match, settle it with rock-paper-scissors!" Also "Spin again" and "New group"

### User Flow
1. Launch app → if session exists, go to Home; else go to Auth
2. Auth: Sign up (unique username, password min 6, confirm password) or Login
3. Home: Tap "Start New Game" → Group Setup
4. Group Setup: Set people count (>=2), set gender + optional name for each, set payer count (1 <= payers <= people). Validate → proceed to Reveal/Game
5. Reveal: App generates N unique characteristics (gender-aware, valid for group). Show first, tap "Reveal next" until all revealed
6. Results: Show all characteristics, fallback line, "Spin again" (same group, new random characteristics) or "New group" (back to setup)
7. Logout from Home

## 6. Data Model

### `Gender` enum
```dart
enum Gender { male, female, other }
```

### `Person`
```dart
class Person {
  final String? name;
  final Gender gender;
  Person({this.name, required this.gender});
}
```

### `Characteristic`
```dart
enum GenderRequirement { any, maleOnly, femaleOnly, otherOnly, hasMale, hasFemale } // or simple
// Simpler: track applicability - we can filter by group composition
class Characteristic {
  final String text; // e.g. "the tallest person", "the guy with a beard"
  final bool requiresMale;
  final bool requiresFemale;
  // For gender-specific phrasing, we can choose appropriate text based on gender context
  // Or have variants; easier to have neutral or conditional
  const Characteristic({required this.text, this.requiresMale = false, this.requiresFemale = false});
}
```

But need gender-aware selection. When selecting for a group, we only pick characteristics that are applicable. Also for gender-specific wording like "guy"/"lady", we must only use them if that gender exists. We'll design the pool to include neutral forms and gender-specific forms appropriately.

### `GameResult`
```dart
class GameResult {
  final List<String> characteristics; // the final text shown for each payer
  const GameResult({required this.characteristics});
}
```

### `User`
```dart
class User {
  final String username;
  final String passwordHash;
  final String salt;
  const User({required this.username, required this.passwordHash, required this.salt});
}
```

## 7. How "Who Pays" Selection Logic Works

1. **Input**: `List<Person>` group, `int numPayers`
2. **Validate**: group.length >= 2, numPayers >= 1, numPayers <= group.length
3. **Analyze group composition**: 
- hasMale = group contains any Person with Gender.male
- hasFemale = group contains any Person with Gender.female  
- hasOther = group contains any Person with Gender.other
4. **Build candidate pool**: From full pool, filter candidates such that:
- If characteristic is clearly gendered to males only (e.g. "the guy with a beard"), require hasMale true
- If characteristic is clearly gendered to females only (e.g. "the lady with braids"), require hasFemale true
- If it requires "has beard" conceptually male - only include if males present
- Characteristics that apply to anyone (tallest, shortest, longest hair, arrived first/last, lowest battery, birthday closest to today conceptually, wearing glasses regardless of gender) - include if relevant
- Never include gender-specific ones for genders not present

5. **Ensure pool not empty**: Always include universal/superlative characteristics as fallbacks
6. **Select N different characteristics**: Randomly pick `numPayers` distinct characteristics from valid candidates. If candidates < numPayers (shouldn't happen with good pool), fill with universal fallbacks
7. **Avoid duplicates/contradictions**: Use Set of selected characteristic texts or track by identity
8. **Return**: List of N characteristic strings, one per payer

**Implementation**: Pure Dart class `CharacteristicRepository` with methods `getCandidatePool(GroupComposition)` and `selectPayers(group, numPayers, random)` - can inject Random for testability.

## 8. Design System

### Colors (Bright, Game-like)
- Background gradient: hot pink (#FF006E), electric purple (#8338EC), sunny yellow accent areas
- Primary: electric purple (#6C2BD9)
- Secondary: hot pink (#FF2D7A)
- Accent: sunny yellow (#FFD23F), bright cyan (#00F0FF), lime green (#7FFF00)
- Card: white with semi-transparent or solid white background, thick border (3-4px)
- Text: high contrast - dark (#1A1A1A) on light, white on dark
- Success/Error: bright green/red as appropriate

### Typography
- Use system fonts (no google_fonts). Default Flutter typography
- Headings: bold, larger
- Body: regular

### Spacing & Border Radius
- Border radius: 16-24px for buttons/cards
- Padding: 16-24px
- Gaps: 12-16px
- Thick borders: 3-4px for game-like feel

### Animations
- Duration: 200-400ms for interactions, 600-1000ms for reveal
- Use AnimationController, AnimatedContainer, AnimatedBuilder, SlideTransition, RotationTransition
- Card flip or slot-machine style for reveal
- Small confetti burst using CustomPainter on results
- Subtle bounce/scale on button press
- Respect `MediaQuery.of(context).disableAnimations` (system reduce-motion)

## 9. Build Order (Numbered with Checkboxes)

- [x] **1. Initialize project structure** - Set up folders (core, models, repositories, viewmodels, views). Add dependencies to pubspec.yaml (provider, shared_preferences, crypto)
- [x] **2. Write core files** - constants.dart, theme.dart, reusable widgets (custom_button, custom_card, app_logo, fade_slide)
- [x] **3. Create models** - Gender enum, Person, Characteristic, GameResult, User
- [x] **4. Create Characteristic pool & selection logic** - characteristic_repository.dart with full pool and selection logic (gender-aware, no duplicates)
- [x] **5. Create AuthRepository** - password hashing (SHA-256 + salt), signup/login, session persistence with shared_preferences
- [x] **6. Create ViewModels** - AuthViewModel, GroupSetupViewModel, GameViewModel with ChangeNotifier
- [x] **7. Wire up providers** - Update main.dart/app.dart with MultiProvider
- [x] **8. Build Auth screens** - AuthScreen with login/signup tabs, validation, error messages
- [x] **9. Build Home screen** - Shows username, Start New Game, Logout
- [x] **10. Build Group Setup screen** - People count, per-person gender selector, optional name, payer count with validation
- [x] **11. Build Reveal screen** - Game-style reveal (animation) showing characteristics one-by-one
- [x] **12. Build Results screen** - Summary, fallback text, Spin again, New group, confetti animation
- [x] **13. Add navigation** - Routes between screens, session check on startup
- [x] **14. Polish UI/animations** - Game-like styling, respect reduce-motion, responsive
- [x] **15. Write README.md** - How to run, MVVM structure, feature list
- [x] **16. Write tests** - Unit tests (models, repos, viewmodels), widget test (auth screen)
- [x] **17. Analyze & fix** - Run flutter analyze, fix all issues
- [x] **18. Run tests** - Run flutter test, fix all issues
- [x] **19. Verify all checklist items** - Manual verification against testing checklist
- [x] **20. Final summary** - Document what was built

## 10. Testing Checklist

### Authentication
- [x] Sign up with valid username/password/confirm
- [x] Duplicate username rejected (case-insensitive)
- [x] Password min 6 chars enforced
- [x] Confirm password must match
- [x] Login succeeds with correct credentials
- [x] Login fails with wrong password/username
- [x] Logout works
- [x] Session persists after app restart
- [x] Username shown on home screen

### Validation (Group Setup)
- [x] Cannot proceed with < 2 people
- [x] Payers >= 1 required
- [x] Payers <= number of people
- [x] Shows appropriate validation errors

### Selection Logic
- [x] Produces exactly N characteristics (one per payer)
- [x] All characteristics are unique
- [x] Gender-aware: all-female group never gets male-specific ("guy with beard")
- [x] Gender-aware: all-male group never gets female-specific ("lady with braids")
- [x] Works with mixed groups (uses appropriate gendered/neutral)
- [x] Always produces results (pool has universal fallbacks)
- [x] Fallback text appears on results screen

### Flow & UI
- [x] Spin again gives new random characteristics (same group)
- [x] New group returns to setup
- [x] Reveal shows one-by-one with "Reveal next"
- [x] Animations work (card flip/slot machine)
- [x] Confetti appears on results
- [x] Respects reduce-motion setting
- [x] Responsive on small phone screens
- [x] Works offline with no internet
- [x] No network fonts/images used
