# KYRON-AI

A cloud-first, Android-focused personal AI agent workspace.

> **Status:** Foundation stage — architecture and application shell are being established.

## Product direction

- Android-first Flutter application.
- Cloud-only AI inference; no local model runtime or offline inference.
- Multi-provider API adapter architecture.
- Uzbek-first interface with Uzbek Cyrillic, English, Russian, and Turkish support.
- Multi-agent orchestration with a Chief Agent.
- Explicit approval before consequential actions such as sending, publishing, deleting, deploying, or spending.
- Encrypted on-device storage for provider credentials.
- Free/open-source-first implementation. Provider free quotas may be limited; unlimited free cloud inference is not guaranteed.

## Planned capabilities

Home dashboard, AI Chat, Voice Studio, Agents Center, Agent City, Tools Center, Skills Library, Workflow Automation, Memory Center, Projects, Code Studio, Image Studio, Video Studio, Audio Studio, File Manager, Browser, Device Control, Telegram Center, API Manager, Database Manager, Analytics, Notifications, Settings, Security Center, AI Model Hub, Prompt Studio, Knowledge Base, Task Manager, App Integrations, Live Monitor, Backup & Restore, Extensions Market, Activity Logs, and Help Center.

## Technology direction

- Flutter / Dart — Android application
- Python / FastAPI — optional cloud orchestration service
- SQLite — on-device structured metadata
- GitHub Actions — automated Android build checks

The backend is not yet deployed. API keys must never be committed to this repository.

## Development

Install Flutter using the official instructions: https://docs.flutter.dev/get-started/install

Then run:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Security principles

1. Never commit API keys, tokens, passwords, or signing credentials.
2. Keep secrets in encrypted device storage.
3. Require user confirmation for consequential operations.
4. Treat imported skills, tools, and external content as untrusted until reviewed.
5. Keep an auditable activity log.

## Project stages

- [x] Create public repository and project foundation.
- [ ] Build the Flutter application shell and design system.
- [ ] Implement secure API onboarding and provider adapters.
- [ ] Implement chat, agent orchestration, and memory.
- [ ] Add voice, creative studios, tools, and workflows.
- [ ] Add permission-gated Android integrations.
- [ ] Run tests and produce a signed release build.

## License

MIT. See [LICENSE](LICENSE).
