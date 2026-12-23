# Backend Foundation Design

**Status:** Draft for the MVP foundation  
**Scope:** API, data model, storage, and asynchronous job processing. This document deliberately avoids selecting an authentication, payment, or GPU provider.

## 1. Design goals

- Keep the mobile app thin: upload media, submit jobs, view progress, preview, and download results.
- Keep business logic and user data behind the API.
- Run video generation on replaceable GPU workers, not on the phone or Cloudflare Workers.
- Treat user media as private by default.
- Make every generation job traceable, retryable, and auditable.
- Record usage from the beginning, while postponing payment integration until the workflow and costs are measured.

## 2. System responsibilities

| Component | Responsibility |
| --- | --- |
| Flutter app | Sign-in UI, media selection/upload, workflow options, job progress, result preview |
| Cloudflare Worker API | Authentication verification, authorization, validation, job orchestration, usage records |
| Cloudflare D1 | Users, assets, jobs, workflow configuration, usage ledger |
| Cloudflare R2 | Private original uploads, intermediate files when needed, generated outputs |
| Cloudflare Queues | Durable asynchronous dispatch and retry coordination |
| Python GPU worker | Download authorized inputs, run the selected AI workflow, upload outputs, report status |
| Admin web app | Operational visibility, job inspection, failure handling, configuration |

Cloudflare handles application coordination; GPU execution stays in a separate service so its provider and hardware can change independently.

## 3. Core API conventions

- Base path: `/api/v1`.
- JSON for request and response bodies, except direct media upload/download.
- All timestamps use UTC ISO 8601.
- Every resource belongs to a user or an explicitly authorized admin.
- Return a stable error shape: `{ "error": { "code": "...", "message": "...", "request_id": "..." } }`.
- Never expose R2 object keys, worker credentials, internal stack traces, or another user's resource identifiers as authorization.

## 4. Initial API surface

### Account
- `GET /api/v1/me` — current account profile and basic usage summary.
- Authentication provider is intentionally undecided. The API will verify provider-issued identity tokens; it will not store plaintext passwords.

### Assets
- `POST /api/v1/assets/upload-intents` — request a short-lived upload authorization for a file.
- `POST /api/v1/assets/{asset_id}/complete` — confirm upload and record verified metadata.
- `GET /api/v1/assets` — list the current user's assets.
- `DELETE /api/v1/assets/{asset_id}` — request deletion and clean up associated storage when safe.

### Workflows and jobs
- `GET /api/v1/workflows` — list enabled workflows and supported options.
- `POST /api/v1/jobs` — validate inputs and create a generation job.
- `GET /api/v1/jobs` — list the current user's jobs.
- `GET /api/v1/jobs/{job_id}` — get status and progress.
- `POST /api/v1/jobs/{job_id}/cancel` — request cancellation where supported.
- `GET /api/v1/jobs/{job_id}/result` — obtain a short-lived result download authorization when complete.

### Usage
- `GET /api/v1/usage/summary` — usage totals and remaining allowance, once a quota policy is defined.

## 5. Job lifecycle

Recommended states:

`draft → queued → processing → succeeded`

Alternative terminal or recovery states:

- `failed` — processing failed after allowed retries.
- `cancelled` — cancellation completed.
- `needs_attention` — an operational or safety review is required.

A job record should include its workflow key and version, input asset references, validated options, current state, progress, retry count, error code, timestamps, and output asset references.

The client must treat progress as informational. The server is authoritative for job state. Queue messages should carry only an internal job ID and minimal routing metadata, not raw user media or long-lived credentials.

## 6. Initial D1 data model

### `users`
Application user ID, external identity provider and subject, account status, created/updated timestamps.

### `assets`
Asset ID, owner user ID, purpose (source video, source image, audio, generated output, thumbnail), private R2 object key, MIME type, byte size, duration/dimensions when applicable, checksum, processing state, created/deleted timestamps.

### `jobs`
Job ID, owner user ID, workflow key/version, status, progress, options JSON, input references, output references, retry count, error code, created/started/completed timestamps.

### `usage_ledger`
Immutable usage event ID, owner user ID, job ID, event type, quantity, unit, policy/version, timestamp, and idempotency key. Corrections should be additional ledger entries rather than rewriting historical events.

### `workflow_configs`
Workflow key/version, display metadata, accepted input types, option schema, enabled flag, and operational limits. Do not store secrets here.

### `admin_audit_logs`
Admin actor, action, target resource, reason, timestamp, and request ID for sensitive administrative changes.

Foreign keys and indexes will be finalized with the first migration. User-owned lookups must be indexed by owner ID and creation time.

## 7. Private media flow

1. The app asks the API for an upload intent, including file size and MIME type.
2. The API authenticates the user, checks limits, creates an asset record, and returns a short-lived upload authorization.
3. The app uploads directly to a private R2 bucket.
4. The app calls the completion endpoint.
5. The API verifies object existence and metadata before marking the asset ready.
6. A worker receives access only to the specific objects needed for its job.
7. Result downloads use short-lived authorization. Buckets remain private.

Uploads must enforce size/type limits, randomized object keys, ownership checks, and deletion/retention rules. Client-supplied MIME types and filenames are not trusted without validation.

## 8. Asynchronous processing flow

1. The API validates the workflow, input assets, options, and quota.
2. It creates the job and reserves usage atomically/idempotently.
3. It enqueues the job ID.
4. A dispatcher assigns the job to an available GPU worker.
5. The worker reports progress and completion through an authenticated internal callback.
6. The API records output assets and final usage, then exposes the result to the owner.
7. Transient failures may retry with an idempotency key; permanent failures release or refund reserved usage according to the future quota policy.

The GPU worker must not be publicly callable without authentication. Worker credentials belong in runtime secrets, never in Git.

## 9. Security and privacy baseline

- Verify identity on every protected API request and enforce resource ownership.
- Keep R2 buckets private; use short-lived upload/download authorizations.
- Store secrets only in platform secret stores.
- Apply upload limits, rate limits, request validation, and abuse controls.
- Do not use customer media to train models without explicit, separate consent.
- Provide a deletion path for source media, generated outputs, and associated metadata, subject to clearly disclosed retention rules.
- Log operational metadata, not raw media or sensitive tokens.
- Keep admin actions role-protected and audited.

## 10. Decisions intentionally postponed

The following are not locked in by this design:

- Authentication provider.
- Payment provider and subscription plans.
- First production video workflow and its exact model pipeline.
- GPU hosting provider and worker scaling policy.
- Final quota units and pricing.

These choices should follow small tests and cost measurements, not be guessed in advance.

## 11. Recommended implementation order

1. Confirm the API and data model.
2. Add D1 schema migrations and a Worker health/API skeleton.
3. Add private R2 upload intents and asset completion.
4. Add job creation, queue dispatch, and a mock worker for end-to-end testing.
5. Connect a real GPU worker only after the first workflow has been selected and its model licenses reviewed.
