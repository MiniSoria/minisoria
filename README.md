# Mini Soria — AI-Native Financial Research Terminal

Educational portfolio project inspired by the engineering problem behind AI-native financial research platforms.

> **This is an independent educational project inspired by challenges in AI-native financial research. It is not affiliated with or a reproduction of Soria.**

It does **not** copy proprietary UI, prompts, architecture, data, APIs, branding, or internal processes. Demo companies and documents are fictional.

## The problem

Financial research fails when numbers float free of lineage. Analysts need to answer, for every claim:

1. What is the value?
2. When was it true?
3. Where did it come from?
4. When was the source published?
5. What document supports it?
6. What changed from the previous version?
7. How confident are we?
8. Did another source contradict it?

Mini Soria turns messy public/synthetic information into a **source-backed, historically versioned financial model**, then exposes that model through a research terminal and a tool-using AI agent.

## Core pipeline

```text
RAW INFORMATION
  → SOURCE DISCOVERY → INGESTION → DOCUMENT PROCESSING
  → EXTRACTION → ENTITY RESOLUTION → NORMALIZATION
  → SOURCE-BACKED FACTS → RECONCILIATION → FINANCIAL MODEL
  → AI RESEARCH → INVESTOR TERMINAL
```

## Repositories

| Path | Purpose |
|------|---------|
| [`database/`](./database) | Schema, migrations, seeds (PostgreSQL + pgvector) |
| [`shared/`](./shared) | Go domain types, queue/storage/LLM interfaces, metrics |
| [`api/`](./api) | Research Terminal REST API + SSE |
| [`ingestion/`](./ingestion) | Source registration, retrieval, object storage, job enqueue |
| [`worker/`](./worker) | Document processing, extraction, entity resolution, reconciliation |
| [`agent/`](./agent) | Tool-calling research agent + memo generation |
| [`web/`](./web) | React research terminal (Vite, Tailwind, shadcn/ui) |
| [`infrastructure/`](./infrastructure) | Docker Compose, LocalStack, MinIO, Terraform |
| [`docs/`](./docs) | Architecture, OpenAPI, demo guide |

Backend services are **Go**. Frontend is **React + TypeScript**. Local stack requires **no AWS credentials**.

## Status

**Phase 0 complete:** multi-repo layout, architecture proposal, schema, API contracts, queue design, agent tools, milestones.

**Next:** Phase 1 — database migrations + seed skeleton (in progress in `database/`).

See [`docs/architecture/milestones.md`](./docs/architecture/milestones.md).

## Quick start (when stack is wired)

```bash
cd infrastructure
make dev
```

Planned local ports (non-colliding with sibling portfolio projects):

| Service | Port |
|---------|------|
| API | http://localhost:8083 |
| Web | http://localhost:3003 |
| Agent | http://localhost:8084 |
| Postgres | localhost:5435 |
| LocalStack | localhost:4569 |
| MinIO API | localhost:9002 |
| MinIO Console | localhost:9003 |

## Documentation

- [Architecture proposal](./docs/architecture/proposal.md)
- [Database schema](./docs/architecture/schema.md)
- [API contracts](./docs/architecture/api-contracts.md)
- [Directory structure](./docs/architecture/directory-structure.md)
- [Queue architecture](./docs/architecture/queue.md)
- [Agent tool definitions](./docs/architecture/agent-tools.md)
- [Implementation milestones](./docs/architecture/milestones.md)
