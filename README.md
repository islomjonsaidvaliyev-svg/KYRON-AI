# KYRON-AI

A cloud-first, Android-focused personal AI Agent OS.

> **Current status:** Stage 2 visual application shell. This is not yet a production AI assistant.

## Product direction
- Android-first Flutter application.
- Cloud-only AI inference; no local model runtime.
- Uzbek-first interface with Uzbek Cyrillic, English, Russian and Turkish.
- Multi-provider adapter architecture and Chief Agent orchestration.
- Explicit approval before consequential or external actions.
- Encrypted on-device credential storage planned; do not enter real API keys in the current prototype.
- Free/open-source-first. Provider free quotas may be limited; unlimited free cloud inference is not guaranteed.

## Included now
- Responsive app shell with mobile drawer and wider-screen navigation rail.
- 34-section navigation map.
- Obsidian Violet theme and reusable glass-style components.
- Animated custom AI Core orb.
- Dashboard, chat composer shell, API onboarding prototype and module shells.
- Flutter Animate motion effects.

## Not yet implemented
Real provider authentication, cloud chat, agents, database persistence, voice, image/video/audio generation, workflow execution, Telegram, Android device control and APK release remain future stages. The API screen is a prototype and explicitly warns against entering secrets.

## Technology
- Flutter / Dart — Android application
- flutter_animate — UI motion
- Python / FastAPI — optional future cloud orchestration
- SQLite — future on-device metadata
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
Never commit API keys, tokens, passwords or signing credentials. Require approval for external effects. Treat imported skills and external content as untrusted. Do not enable paid billing automatically.

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md), [docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md) and [docs/IMPLEMENTATION_STATUS.md](docs/IMPLEMENTATION_STATUS.md).
