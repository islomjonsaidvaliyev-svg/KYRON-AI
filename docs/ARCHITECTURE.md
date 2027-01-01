# KYRON-AI Architecture

## Layers
1. Presentation — Flutter screens, design tokens, navigation, accessibility and motion.
2. Application — use cases, state coordination, validation and approval flows.
3. Domain — agents, tasks, provider contracts, memory records and permissions.
4. Infrastructure — API clients, encrypted credential storage, SQLite and file adapters.
5. Cloud services — optional FastAPI orchestration and provider proxy services.

## Cloud-only inference
KYRON does not download or execute local language models. AI requests are routed to configured cloud providers. If no provider is configured, AI actions remain unavailable and the app explains how to connect one.

## Provider adapter contract
Each provider adapter should expose metadata, capability discovery, connection validation, model discovery where supported, normalized chat requests/responses, typed errors, quota reporting and cancellation. Provider-specific differences stay behind adapters. Never assume every provider supports every modality or a free quota.

## Agent orchestration
The Chief Agent classifies a task, selects eligible specialists, checks declared permissions and combines results. Agents do not gain permission merely because another agent requested an action.

## Approval boundary
Require explicit confirmation before sending, publishing, deleting, overwriting, running consequential device operations, deploying, purchasing or enabling paid billing.

## Credential handling
Credentials must be stored encrypted on Android using platform-backed secure storage. Never place credentials in source code, logs, analytics, crash reports or Git history. The current API screen is a visual prototype and must not accept real credentials.

## Reliability
Use typed errors, timeouts, bounded retries, cancellation and visible task status. Do not silently retry actions with external side effects.
