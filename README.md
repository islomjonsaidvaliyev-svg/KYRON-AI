# KYRON-AI

An Android-focused personal Agent OS foundation, built with Flutter.

> **Current status:** Navigable app shell, motion foundation and persistent local chat history. This is not yet a production AI assistant.

## Product direction
- Android-first Flutter application.
- Uzbek-first interface with Uzbek Cyrillic, English, Russian and Turkish planned.
- Modular agent and provider architecture planned for eligible integrations.
- Explicit approval before consequential or external actions.
- Local-first chat history; simple preferences storage is not intended for secrets.
- Free/open-source-first. No paid billing is enabled.

## Included now
- Responsive app shell with mobile drawer and wider-screen navigation rail.
- 34-section navigation map.
- Obsidian Violet theme and reusable glass-style components.
- Animated custom AI Core orb and shared motion tokens.
- Dedicated chat screen with local message persistence and history restore.
- Clear-history confirmation, copy action and bounded local history.
- API Manager status screen; it accepts no API keys and sends no external AI requests.

## Not yet implemented
Real provider authentication and inference, multi-conversation database, agents, voice, image/video/audio generation, workflow execution, Telegram, Android device control and APK release remain future stages. Cloud AI is currently disabled; the app does not fabricate assistant responses.

## Technology
- Flutter / Dart — Android application
- flutter_animate — UI motion
- shared_preferences — lightweight local chat history
- SQLite — planned for richer multi-conversation data
- GitHub Actions — automated checks

## Development
Install Flutter using https://docs.flutter.dev/get-started/install, then run:
```bash
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run
```

## Security
Never commit API keys, tokens, passwords or signing credentials. Do not put secrets in local chat history. External provider integrations must pass a separate eligibility, terms, privacy and security review before being enabled. Require approval for external effects. Treat imported skills and external content as untrusted. Do not enable paid billing automatically.

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md), [docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md) and [docs/IMPLEMENTATION_STATUS.md](docs/IMPLEMENTATION_STATUS.md).
