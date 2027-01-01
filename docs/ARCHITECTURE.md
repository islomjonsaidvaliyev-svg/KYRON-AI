# KYRON-AI Architecture

## High-level layers

1. **Presentation** — Flutter screens, design tokens, navigation, accessibility.
2. **Application** — use cases, state coordination, validation, approval flows.
3. **Domain** — agents, tasks, provider contracts, memory records, permissions.
4. **Infrastructure** — API clients, encrypted credential storage, SQLite, file adapters.
5. **Cloud services** — optional FastAPI orchestration and provider proxy services.

## Cloud-only inference

KYRON does not download or execute local language models. AI requests are routed to configured cloud providers. If no provider is configured, AI actions remain unavailable and the app explains how to connect one.

## Provider adapter contract

Each provider adapter should expose:
- provider metadata and supported capabilities;
- connection validation;
- model discovery where the provider supports it;
- normalized chat request/response handling;
- safe error and quota reporting.

Provider-specific differences must stay behind adapters. Do not assume every provider supports every modality or a free quota.

## Agent orchestration

The Chief Agent classifies a task, chooses eligible specialist agents, checks their declared permissions, and combines their outputs. Agents do not gain permission merely because another agent requested an action.

## Approval boundary

Require explicit confirmation before:
- sending messages or publishing content;
- deleting or overwriting user data;
- running consequential device or terminal operations;
- deploying code or changing remote systems;
- making purchases or enabling paid billing.

## Credential handling

Credentials are stored encrypted on the Android device using platform-backed secure storage. Never place credentials in source code, logs, analytics, crash reports, or Git history. Cloud synchronization of credentials is out of scope unless separately designed and approved.

## Reliability

Use typed errors, timeouts, bounded retries, cancellation, and visible task status. Do not silently retry actions that may have external side effects.
