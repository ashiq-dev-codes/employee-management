# Running the app

How to run the app on each kind of device, from VS Code or the terminal, and what to do when it can't reach the API.

## Contents

1. [Before you start](#before-you-start)
2. [From VS Code](#from-vs-code)
3. [From the terminal](#from-the-terminal)
4. [Each device](#each-device)
5. [Debug helpers](#debug-helpers)
6. [Troubleshooting](#troubleshooting)

## Before you start

| You need | For |
| --- | --- |
| Flutter stable 3.50+ | Everything (`flutter doctor` should be green for your device) |
| Chrome | The web build |
| Xcode | macOS and the iOS simulator |
| Android Studio (SDK + emulator) | Android |
| PHP 8.3+ and Composer | The API the app talks to (see [../../backend/README.md](../../backend/README.md)) |

The API must be running before you open the app. The app shows a clear "can't reach the server" screen with **Retry** if it isn't.

## From VS Code

Open the **project folder** (`employee-management/`, not `frontend/`) with the Flutter extension installed. Then **Run and Debug** (⇧⌘D), pick a configuration, press ▶. The device is the one in VS Code's status bar.

| Configuration | What it does |
| --- | --- |
| **full stack (backend + frontend)** | Starts the API and the app together. **Start here.** Stopping one stops both |
| frontend | The app only (debug mode, hot reload) |
| frontend (profile mode) | The app with release-like speed, for checking smoothness |
| frontend (release mode) | The app as users get it |
| frontend (network inspector) | Debug mode plus a floating panel showing every API request and response |
| frontend tests | Flutter unit and widget tests |
| backend | The API on port 8000 |
| backend (first-time setup) | Once after cloning: packages, `.env`, database, demo data |
| backend (reset demo data) | Fresh demo data with dates relative to today |
| backend (database shell) | A SQL prompt on the database ([guide](../../backend/docs/database.md)) |
| backend tests | Backend unit and API tests |
| automated tests (full app) | The whole app on macOS against a throwaway API |
| all tests | Every test layer of both apps |

These live in `.vscode/launch.json` (and `.vscode/tasks.json`) in the project root, which is committed, so everyone gets the same buttons.

**Why they work on every device:** every frontend configuration first runs a small task, **adb reverse API port**. If an Android phone or emulator is connected over USB, it makes that device's `127.0.0.1:8000` reach your computer. If none is connected, it does nothing. So the same configuration works in Chrome, on macOS, in the iOS simulator, on the Android emulator and on a real Android phone.

## From the terminal

```bash
cd frontend
flutter pub get
flutter devices                      # what you can run on
flutter run -d chrome                # or -d macos, or a device id from the list
```

To point the app at another API address:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://192.168.1.20:8000/api
```

## Each device

| Device | How | API address the app uses |
| --- | --- | --- |
| **Chrome** | `flutter run -d chrome` | `http://127.0.0.1:8000/api` (default) |
| **macOS** | `flutter run -d macos` | `http://127.0.0.1:8000/api` (default) |
| **iOS simulator** | `open -a Simulator`, then `flutter run` | `http://127.0.0.1:8000/api` (default): the simulator shares your Mac's network |
| **Android emulator** | Start one in Android Studio, then `flutter run` | `http://10.0.2.2:8000/api` (default): the emulator's name for your computer |
| **Real Android phone (USB)** | See below | `http://127.0.0.1:8000/api` through `adb reverse` |
| **Real iPhone** | Same Wi-Fi as your Mac; start the API with `php artisan serve --host=0.0.0.0` | `--dart-define=API_BASE_URL=http://<your Mac's IP>:8000/api` |

**A real Android phone over USB** (no Wi-Fi setup needed):

```bash
adb reverse tcp:8000 tcp:8000
```

```bash
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
```

`adb reverse` makes the phone's `127.0.0.1:8000` reach your computer through the cable. The VS Code configurations do both steps for you.

## Debug helpers

- **Login is pre-filled** with the demo admin in debug builds, so signing in is one tap. Release builds don't include it.
- **Network inspector:** the **frontend (network inspector)** configuration, or `--dart-define=DEVTOOLS=true`, shows a floating button listing every API call with its request, response and timing.
- **Network log:** every request and response is also printed in the debug console in debug builds.
- **Try the error screens:** stop the API, then tap **Refresh** (or restart the app). Start it again and tap **Retry**.

## Troubleshooting

| Problem | Why | Fix |
| --- | --- | --- |
| "Check your internet connection and that the server is running" | The API isn't running, or the app is using the wrong address | Start it (`composer dev` in `backend/`); check the address in the table above |
| Times out on a **real Android phone** | `10.0.2.2` only exists inside the emulator | `adb reverse tcp:8000 tcp:8000` and `API_BASE_URL=http://127.0.0.1:8000/api` (or use a VS Code configuration) |
| Times out on a **real iPhone** | `127.0.0.1` is the phone itself | Serve with `--host=0.0.0.0` and use your Mac's IP in `API_BASE_URL`; both on the same Wi-Fi |
| "Your session has expired" | The token expired (7 days), was revoked, or the database was reset | Sign in again |
| "Too many attempts" on login | 5 sign-in tries a minute | Wait a minute |
| Highlights look a day off | The demo dates are relative to the day the database was seeded | Run **backend (reset demo data)** |
| Chrome shows a CORS error | Only if the API runs somewhere other than this computer | The local API allows any origin; on a server, see "Before production" in the [main README](../../README.md#before-production) |
| macOS asks for the Keychain password | The sign-in token is stored in the login keychain | Choose **Always Allow** |
