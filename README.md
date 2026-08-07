# Mini Soria — AI-Native Financial Research Terminal

Educational portfolio project inspired by the engineering problem behind AI-native financial research platforms.

> **This is an independent educational project inspired by challenges in AI-native financial research. It is not affiliated with or a reproduction of Soria.**

It does **not** copy proprietary UI, prompts, architecture, data, APIs, branding, or internal processes. Demo companies and documents are fictional healthcare issuers (Acme Therapeutics, Northstar Health, Meridian Medical Devices, Atlas Diagnostics, NovaCare).

---

## 1. The problem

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

---

## 2. Why lineage matters

A revenue figure without provenance is not research — it is rumor. Lineage connects every metric to:

- the **document** and **passage** that support it,
- the **source authority** (SEC filing vs press release vs news),
- the **effective date** when the fact was true,
- and the **supersession chain** when newer evidence arrives.

Without lineage, AI assistants hallucinate citations. With lineage, analysts can audit, reconcile conflicts, and trust the model.

---

## 3. Architecture

```mermaid
flowchart TB
  subgraph clients [Clients]
    Web[Research Terminal]
  end

  subgraph edge [Sync edge]
    API[Research API :8083]
    Agent[Research Agent :8084]
  end

  subgraph async [Async pipeline]
    Ingest[Ingestion Service]
    Worker[Document Worker]
    Extract[Fact Extraction]
    Entity[Entity Resolution]
    Recon[Reconciliation]
  end

  subgraph data [Data plane]
    PG[(PostgreSQL + pgvector)]
    S3[(Object Storage / MinIO)]
    Q[[SQS / LocalStack]]
  end

  Web --> API
  Web --> Agent
  Agent -->|tools only| API
  API --> PG
  API --> Q
  API --> S3
  Ingest --> S3
  Ingest --> PG
  Ingest --> Q
  Q --> Worker
  Worker --> Extract
  Extract --> Entity
  Entity --> Recon
  Worker --> PG
  Worker --> S3
  Recon --> PG
  API -->|SSE events| Web
```

| Path | GitHub | Purpose |
|------|--------|---------|
| [`database/`](./database) | [minisoria-database](https://github.com/MiniSoria/minisoria-database) | Schema, migrations, seeds (PostgreSQL + pgvector) |
| [`shared/`](./shared) | [minisoria-shared](https://github.com/MiniSoria/minisoria-shared) | Go domain types, queue/storage/LLM interfaces, metrics |
| [`api/`](./api) | [minisoria-api](https://github.com/MiniSoria/minisoria-api) | Research Terminal REST API + SSE |
| [`ingestion/`](./ingestion) | [minisoria-ingestion](https://github.com/MiniSoria/minisoria-ingestion) | Source registration, retrieval, object storage, job enqueue |
| [`worker/`](./worker) | [minisoria-worker](https://github.com/MiniSoria/minisoria-worker) | Document processing, extraction, entity resolution, reconciliation |
| [`agent/`](./agent) | [minisoria-agent](https://github.com/MiniSoria/minisoria-agent) | Tool-calling research agent + memo generation |
| [`web/`](./web) | [minisoria-web](https://github.com/MiniSoria/minisoria-web) | React research terminal (Vite, Tailwind) |
| [`infrastructure/`](./infrastructure) | [minisoria-infrastructure](https://github.com/MiniSoria/minisoria-infrastructure) | Docker Compose, LocalStack, MinIO, Terraform |
| [`docs/`](./docs) | [minisoria-docs](https://github.com/MiniSoria/minisoria-docs) | Architecture, OpenAPI, demo guide |

Org: [github.com/MiniSoria](https://github.com/MiniSoria)

Backend services are **Go**. Frontend is **React + TypeScript**.

---

## 4. Source ingestion

`POST /api/sources` registers a source URL or synthetic document reference. The ingestion service:

1. **Retrieves** content (HTTP fetch or synthetic fixture),
2. **Checksums** bytes for deduplication,
3. **Stores** the blob in object storage (MinIO locally, S3 in AWS),
4. **Records** source + document rows with status transitions (`DISCOVERED` → `DOWNLOADING` → `STORED`),
5. **Enqueues** a `PROCESS` job on SQS.

Concurrency-safe dedup prevents duplicate ingestion of the same URL + checksum.

---

## 5. Fact extraction

The worker consumes `PROCESS` messages, extracts text, chunks documents, generates embeddings, then runs **schema-validated fact extraction**:

- Facts must reference **evidence** (document chunk + span),
- Metric names, values, units, and periods are validated against domain types,
- Low-confidence extractions are flagged rather than silently accepted.

Extraction uses rule-based parsers for demo documents and a mock LLM provider locally (`USE_MOCK_LLM=true`).

---

## 6. Entity resolution

Company names appear in many forms ("Acme Therapeutics", "ACME", "Acme Therapeutics Inc."). Entity resolution:

- Normalizes aliases to a **canonical entity**,
- Links aliases to seeded demo companies,
- Prevents duplicate company rows when new sources mention variant names.

See `company_aliases` in the database schema and `worker/entity/`.

---

## 7. Historical versioning

Facts are **never deleted** when superseded. A new fact with stronger or newer evidence:

- Creates a new row with `supersedes_id` pointing to the prior version,
- Preserves the full history chain for audit,
- Exposes `/api/companies/{id}/metrics/{metric}/history` for time-travel queries.

---

## 8. Reconciliation

When two sources report different values for the same metric + period, reconciliation:

- Detects **conflicts** using configurable **source authority** rankings (SEC > company report > press release > news),
- Sets status to `PENDING_REVIEW` rather than silently overwriting,
- Surfaces conflicts in `/api/companies/{id}/reconciliation` and the Changes feed.

Demo seed data includes an intentional Acme revenue conflict for walkthroughs.

---

## 9. Research agent

The agent (`agent/`, port **8084**) runs a tool-calling loop:

- Tools call the Research API only (never the database directly),
- Each tool invocation is logged in the response trace,
- Answers include structured citations back to fact evidence.

Endpoints: `POST /api/research/query`, `POST /api/research/memo`.

---

## 10. Citation architecture

Citations are first-class, not post-hoc:

```text
Agent answer → citation ID → fact ID → evidence (chunk + span) → source document → publisher + published_at
```

The web terminal renders clickable citations that open the evidence drawer with the supporting passage highlighted.

---

## 11. Real-time updates (SSE)

`GET /api/events` streams Server-Sent Events when the pipeline mutates model state:

- `source.ingested`, `document.processed`, `facts.extracted`, `reconciliation.updated`, `model.updated`

The web terminal subscribes to refresh company views without polling.

---

## 12. Security

Educational defaults — **not production-hardened**:

| Layer | Local | AWS (Terraform) |
|-------|-------|-----------------|
| Auth | `AUTH_ALLOW_MISSING=true` demo mode | Wire to your IdP / API keys |
| Network | All ports on localhost | Private subnets, SG least privilege |
| Secrets | Compose env vars | Use Secrets Manager, not tfvars in git |
| Rate limits | Token bucket on API | Add WAF + ALB rules |
| Data | Fictional healthcare companies | No real issuer data |

---

## 13. Observability

- Structured JSON logging via `shared/logging`
- Prometheus metrics at `GET /metrics` on API and worker
- Pipeline events persisted for the Changes feed and SSE fan-out
- CloudWatch log groups per ECS service (Terraform)

---

## 14. Testing

```bash
cd infrastructure
make test    # shared, ingestion, api, worker, agent
make lint    # go vet across services
```

Worker tests cover extraction rules, entity resolution, versioning/supersede, reconciliation, and authority ranking. Agent tests cover tool routing and memo generation.

---

## 15. Local development

**Full stack (recommended):**

```bash
cd infrastructure
make dev          # docker compose up --build
```

**Host-native (faster iteration):**

```bash
make postgres     # Postgres :5435, LocalStack :4569, MinIO :9002
make api-run      # http://localhost:8083
make worker-run   # background worker
make agent-run    # http://localhost:8084
make web-run      # http://localhost:3003
```

| Service | Port |
|---------|------|
| API | http://localhost:8083 |
| Web | http://localhost:3003 |
| Agent | http://localhost:8084 |
| Postgres | localhost:5435 |
| LocalStack | localhost:4569 |
| MinIO API / Console | localhost:9002 / 9003 |

No AWS credentials required locally.

---

## 16. AWS deployment architecture

Terraform under [`infrastructure/terraform/`](./infrastructure/terraform/) provisions:

- **VPC** — 2 AZ, public/private subnets, single NAT (cost default)
- **RDS** — PostgreSQL 16 (`db.t4g.micro`) in private subnets
- **SQS** — ingest, process, extract, reconcile queues + DLQs with redrive
- **S3** — encrypted documents bucket
- **ECS Fargate** — api, worker, ingestion, agent task definitions
- **IAM** — least-privilege task roles (SQS + S3 + CloudWatch only)
- **ALB** — optional stub for API and agent

See [`infrastructure/terraform/README.md`](./infrastructure/terraform/README.md).

---

## 17. Limitations

See [`docs/limitations.md`](./docs/limitations.md). Highlights:

- Mock LLM locally; real LLM requires API key configuration
- Not production-hardened (no WAF, no Secrets Manager wiring, single NAT)
- Fictional demo data only
- Vector ANN index applied after embeddings exist
- Web frontend is functional, not pixel-polished

---

## 18. Demo path

Full walkthrough: [`docs/demo.md`](./docs/demo.md)

**Quick path — Acme revenue click → evidence → changes → research:**

1. `make dev` and open http://localhost:3003
2. Select **Acme Therapeutics** (fictional biotech)
3. Open **Financials** → click **2025 revenue**
4. Evidence drawer shows source document + passage
5. **Changes** tab → revenue update from latest press release
6. **Research Terminal** → ask *"What changed about Acme in the last 30 days?"*
7. Inspect agent tool trace + clickable citations
8. Ask *"Are there conflicting revenue figures?"* → reconciliation UI shows `PENDING_REVIEW` conflict

---

## Documentation index

- [Architecture proposal](./docs/architecture/proposal.md)
- [Database schema](./docs/architecture/schema.md)
- [API contracts](./docs/architecture/api-contracts.md)
- [OpenAPI spec](./docs/api/openapi.yaml)
- [Implementation milestones](./docs/architecture/milestones.md)
- [Demo walkthrough](./docs/demo.md)
- [Limitations](./docs/limitations.md)

## Status

**Phases 0–18 complete.** See [`docs/architecture/milestones.md`](./docs/architecture/milestones.md).
