# KYRON-AI Architecture

## Layers
1. Presentation — Flutter screens, design tokens, navigation, accessibility and motion.
2. Application — use cases, state coordination, validation and approval flows.
3. Domain — agents, tasks, provider contracts, memory records and permissions.
4. Infrastructure — provider clients, secure credential storage, SQLite and file adapters.
5. Cloud services — optional future orchestration services, subject to provider terms and eligibility.

## Cloud-only inference
Cloud-only inference is a future product capability and is currently disabled. The app makes no external AI requests and does not accept provider API keys. When an integration is considered, first verify the provider's current age eligibility, terms, supported regions, privacy conditions and security requirements. Do not enable a provider if the intended users are not eligible.

## Provider adapter contract
Future provider adapters should expose metadata, capability discovery, connection validation, model discovery where supported, normalized chat requests/responses, typed errors, quota reporting and cancellation. Provider-specific differences stay behind adapters. Never assume every provider supports every modality or a free quota.

## Agent orchestration
The Chief Agent classifies a task, selects eligible specialists, checks declared permissions and combines results. Agents do not gain permission merely because another agent requested an action.

## Approval boundary
Require explicit confirmation before sending, publishing, deleting, overwriting, running consequential device operations, deploying, purchasing or enabling paid billing.

## Credential handling
The current app does not accept or store provider credentials. If a future provider integration is approved, credentials must be stored encrypted on Android using platform-backed secure storage. Never place credentials in source code, logs, analytics, crash reports or Git history. Never treat ordinary chat-history preferences as secret storage.

## Local chat history
The current chat stores a bounded history on-device through SharedPreferencesAsync. This is lightweight application data, not a secure vault or a database for large datasets. Multi-conversation history, indexing and search are planned for a later SQLite stage.

## Reliability
Use typed errors, timeouts, bounded retries, cancellation and visible task status. Do not silently retry actions with external side effects.

## Live Island and screen-assist boundary
The current Live Island is an in-app floating capsule that remains visible across KYRON navigation screens. It provides shortcuts to Voice Studio, Chat and Live Monitor. It is not an Android system overlay and does not remain above other apps.

The repository contains Android-native source modules under native/android. MainActivity requests a fresh MediaProjection consent token for each capture session and exposes a Flutter MethodChannel. ScreenCaptureService runs as a mediaProjection foreground service, displays an ongoing notification with STOP, reads frames into a bounded latest-frame buffer, and clears resources on stop or projection revocation. Live Monitor polls the latest JPEG frame locally. No frame upload, cloud transmission, recording archive, OCR, or AI interpretation is currently implemented.

An optional IslandOverlayService uses Android TYPE_APPLICATION_OVERLAY after the user explicitly grants the special overlay permission. It is draggable and opens KYRON when tapped; the richer interactive controls remain in the in-app Live Island. The overlay is optional and must not be enabled silently. Capture must always begin from the app after the Android system consent flow, remain visible through the foreground notification, and stop cleanly. Android requires fresh consent for each MediaProjection session and restricts reuse of projection tokens. The Skydive product itself is not an embeddable Android SDK; KYRON implements an independent Android-native screen-assist foundation.

## Motion and performance
The Live Island uses a short animated expansion, a restrained pulse, and an explicit reduced-motion branch. Keep animation controllers scoped to visible widgets, dispose them, and profile frame pacing on representative Android devices before making performance claims.


## Network awareness

KYRON's Android network indicator uses ConnectivityManager and NetworkCapabilities. It reports an internet connection only when Android marks the active network as validated, rather than treating Wi-Fi/mobile transport as proof of internet access. The app refreshes on foreground resume and periodically while open. This is a device-level reachability signal, not a guarantee that a particular AI provider or website is reachable; each provider request still needs its own timeout, error handling, and connection test. The indicator also exposes transport and metered status without reading SSIDs or other identifying network details.
