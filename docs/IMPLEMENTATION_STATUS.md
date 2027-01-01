# KYRON AI implementation status

## Stage 1 — Foundation and visual shell
- [x] Flutter app shell, responsive navigation and Obsidian Violet design
- [x] 34-section navigation map
- [x] Shared motion tokens, animated orb and reduced-motion support

## Stage 2 — Chat and local persistence
- [x] Chat interface and local message history
- [x] Restore, copy and clear history
- [x] No fabricated AI responses
- [x] History serialization and restore tests

## Stage 3 — Optional onboarding and offline tools
- [x] First-launch API introduction
- [x] Skip API setup and continue into offline app
- [x] API setup can be opened later from navigation
- [x] Local task manager with persistence
- [x] Local notes with persistence
- [x] Two-number calculator with basic arithmetic
- [x] Task JSON round-trip test

## Stage 4 — Device voice
- [x] Speech-to-text integration using device speech engine
- [x] Request on-device/offline recognition mode
- [x] Dynamic speech locale list from the device
- [x] Text-to-speech integration
- [x] Dynamic TTS language and voice list
- [x] Rate, pitch and volume controls
- [x] User-initiated stop/listen controls
- [x] Fixed local voice commands in Uzbek, Russian and English
- [x] Generate Android scaffold in CI and add microphone permission manifest
- [ ] Validate offline language packs on the target Android phone
- [ ] Verify TTS voices and actual locale coverage on device
- [ ] Add scheduled reminder notifications
- [ ] Add user-approved launch of installed Android apps

## Stage 5 — Cloud provider integrations
- [x] Provider-independent architecture documented
- [ ] Eligible provider adapters and model discovery
- [ ] Secure credential storage
- [ ] Connection testing, streaming, cancellation and quota controls
- [ ] Provider eligibility, terms and privacy review before enabling integrations

## Verification
GitHub Actions is running the current analyzer, widget tests and release APK build; its result must be checked before calling the build verified. No physical Android device validation has been performed. The Android scaffold is generated in CI from the Flutter SDK; the committed Kotlin integration sources are copied into that scaffold during the build.

## Truthful current status
KYRON has a Flutter UI shell, animated core, local chat history, optional first-run onboarding, offline tasks/notes/calculator, and a Voice Studio that calls the device speech and TTS engines. Offline speech depends on the device having the relevant offline language pack. The app does not yet have an offline generative AI model, real cloud AI provider connections, scheduled notification delivery, arbitrary Android app launching or a signed APK. Local preferences are not secure secret storage.

## Stage 6 — Live interaction shell
- [x] In-app floating Live Island available across KYRON sections
- [x] Animated expand/collapse and quick links to Voice, Chat and Live Monitor
- [x] Live Monitor screen with explicit inactive screen-session state
- [x] Tests for Live Island expansion and honest screen-capture status
- [x] Native Android MediaProjection permission flow and Kotlin foreground service source added
- [x] Explicit STOP action in the persistent capture notification
- [x] Temporary latest-frame JPEG capture and Flutter MethodChannel bridge
- [x] Live Monitor start/stop controls and periodic frame preview
- [x] Optional system-wide draggable Live Island overlay with user-granted overlay permission
- [x] Android validated-internet status channel and app-wide connectivity indicator
- [x] On-demand on-device Latin-script OCR for the latest captured screen frame
- [x] Live Island focus timer (25-minute start/pause/reset) and validated-network status
- [ ] AI vision interpretation and user-approved accessibility actions
- [ ] Device-side validation of capture, overlay permission, battery use and Android-version behavior

## Live interaction limitations
KYRON now contains native Android source for a user-consented MediaProjection session, an ongoing notification with STOP, an on-demand latest-frame channel, and an optional draggable overlay capsule. The Android scaffold is generated in CI and the Kotlin sources are copied into it. These changes are not yet confirmed by a successful CI run or physical-device test. The screen preview is local-only; frames are not uploaded. Network status now uses Android's validated-network capability (not just Wi-Fi/cellular presence) and refreshes after app resume plus periodic checks. On-demand Latin-script OCR is now implemented using bundled on-device ML Kit; it is only triggered by the user and the extracted text remains in the Live Monitor screen state. Russian/Cyrillic recognition is not provided by the selected Latin model. AI visual reasoning and accessibility-based tap/type actions are not implemented yet. The Live Island also includes a local 25-minute focus timer and displays the validated network transport. OpenAI Skydive is a ChatGPT desktop feature, not an Android SDK, so KYRON implements an independent Android-compatible approach.
