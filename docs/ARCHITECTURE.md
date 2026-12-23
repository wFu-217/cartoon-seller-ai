# System Architecture

## 1. Architectural direction

Use a mobile client plus cloud business services plus independently deployable AI processing workers.

The mobile app should not run large AI models locally. It communicates with the business API, uploads media to object storage using controlled upload authorization, and polls or subscribes to job status.

## 2. Logical components

| Layer | Initial technology | Responsibility |
| --- | --- | --- |
| Mobile client | Flutter | Sign-in, workflow selection, upload, job tracking, preview, download |
| Business API | Cloudflare Workers | Authentication integration, validation, job orchestration, usage and access checks |
| Database | Cloudflare D1 | Users/profile references, job metadata, workflow configuration, usage ledger |
| Object storage | Cloudflare R2 | Private source media and generated outputs |
| Queue | Cloudflare Queues | Durable asynchronous job dispatch and retry coordination |
| AI worker | Python service on GPU infrastructure | Decode, inference, compositing, encoding, quality checks |
| Admin | Web application | Operational review, job inspection, support and configuration |

Technology choices are initial defaults and may change when measured requirements justify it.

## 3. Main processing flow

1. Client requests an upload session from the API.
2. API authenticates the user, checks limits, and issues narrowly scoped upload authorization.
3. Client uploads media to private object storage.
4. Client creates a processing job with asset references and selected options.
5. API validates the request, records the job, reserves applicable usage, and enqueues work.
6. A queue consumer dispatches the job to an available GPU worker using an authenticated service-to-service interface.
7. GPU worker retrieves authorized inputs, processes the media, and stores outputs.
8. Worker reports progress and terminal status to the API.
9. API updates job and usage records; client displays progress and makes the output available through time-limited access.
10. Retention policies and user deletion requests remove associated media and metadata as applicable.

## 4. Service boundaries

### Business API

Owns user-facing authorization, job state, usage accounting, upload/download authorization, workflow configuration, and API contracts.

### AI processing worker

Owns media decoding/encoding and model execution. It should not own user authentication or billing decisions. It receives a job-scoped authorization context and reports structured results.

### Storage

Keep user media private by default. Avoid public buckets and permanent public object URLs. Use short-lived signed access or an authenticated media gateway.

## 5. Job lifecycle

Initial suggested states:

- `created`
- `queued`
- `processing`
- `succeeded`
- `failed`
- `cancel_requested`
- `cancelled`

Store timestamps, progress, worker attempts, safe error codes, input/output references, workflow version, and usage reservation/settlement records. Do not expose internal secrets or sensitive stack traces to clients.

## 6. Reliability and cost controls

- Use idempotency keys for job creation and worker callbacks.
- Make retries bounded and distinguish retryable from permanent errors.
- Prevent duplicate billing when a job is retried.
- Reserve usage before dispatch and settle or release it according to verified outcomes.
- Define maximum duration, file size, resolution, and queue concurrency.
- Track GPU time and per-workflow cost.
- Provide a documented policy for failed jobs and credit refunds.

## 7. Security baseline

- Keep secrets in deployment secret stores, never source control.
- Enforce per-user authorization for every asset and job.
- Validate file type, size, duration, and decoding safety.
- Use least-privilege service credentials and rotate them.
- Encrypt transport and use provider-managed encryption at rest where available.
- Log operational metadata without logging raw media or sensitive user content.
- Apply retention and deletion policies to originals, intermediates, outputs, and backups.

## 8. Evolution

Start with a small number of Workers and one GPU worker implementation. Keep interfaces stable so the GPU provider, model family, database, or queue implementation can be replaced without rewriting the mobile product.
