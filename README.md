# Hacker News

This is a Flutter app for browsing Hacker News and reading stories, comments, and post details.

## How the app is organized

The code is split into a few small areas:

- `lib/main.dart` starts the app and sets the app theme.
- `lib/providers/app_state.dart` stores the main app state, like login status and top stories.
- `lib/services/` contains the network and authentication code.
- `lib/screens/` contains full-screen pages like the home page, login page, and submit page.
- `lib/widgets/` contains smaller reusable pieces used inside screens.
- `lib/models/` contains simple data classes, like `Item`.

## Data flow

1. The app starts in `main.dart`.
2. `AppState` loads the login state and top stories.
3. `HomeScreen` reads values from `AppState`.
4. `ItemTile` loads each story and shows a single row in the list.
5. The service classes talk to the Hacker News API and website.

## What to read first

If you are new to Flutter, a good reading order is:

1. `lib/main.dart`
2. `lib/providers/app_state.dart`
3. `lib/screens/home_screen.dart`
4. `lib/widgets/item_tile.dart`
5. `lib/services/api_service.dart`

## Running the app

Use the normal Flutter commands for this project:

- `flutter pub get`
- `flutter run`
- `flutter analyze`

## Notes

The project is intentionally small, so most files map to one responsibility. That makes it easier to trace where a piece of UI data comes from and where it is updated.
