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
