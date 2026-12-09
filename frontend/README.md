# Employee Management — Flutter app

Shows every employee from the API and highlights the long-service ones in green. Phone, tablet and desktop; light and dark mode.

```bash
flutter pub get
flutter run -d chrome        # or macos, an iOS simulator, an Android emulator
flutter analyze && flutter test
```

Start the API first (`cd ../backend && composer setup && composer dev`). Override the API address with `--dart-define=API_BASE_URL=http://<host>:8000/api`.

- How to run everything and the decisions: [../README.md](../README.md)
- Structure and conventions: [AGENTS.md](AGENTS.md)
- The contract: [../docs/spec.md](../docs/spec.md)
