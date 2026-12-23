# D1 Database Schema

This document explains the first Cloudflare D1 schema migration for the Cartoon Seller AI MVP.

Migration file: `migrations/0001_initial_schema.sql`

## Tables

| Table | Purpose | Important design notes |
| --- | --- | --- |
| `users` | App-side user identity | Stores the external identity provider and subject, not passwords |
| `assets` | Uploaded and generated media metadata | Private R2 object key, ownership, media metadata, lifecycle status |
| `workflow_configs` | Versioned workflow definitions | The first cartoonization workflow is seeded but disabled |
| `jobs` | Asynchronous generation jobs | State, stage, progress, input/output asset references, retry and idempotency fields |
| `usage_ledger` | Usage accounting events | Append-only event model; unique idempotency key; adjustments may be signed |
| `admin_audit_logs` | Sensitive admin actions | Actor, target, reason, request ID, structured metadata |

## Important relationships

- One user can own many assets, jobs, and usage ledger entries.
- A job references one immutable workflow key/version.
- A job's input and output asset IDs are stored as JSON arrays in this initial schema. The API must validate that every referenced asset belongs to the job owner. If querying asset-to-job relationships becomes important, a later migration can normalize these into join tables.
- A usage ledger entry may refer to a job. Ledger entries are not edited to rewrite history; corrections are new entries.
- Audit actor references become null if a user record is removed, preserving the audit event.

## Security and data handling

- The schema stores object keys, not public media URLs.
- R2 buckets must remain private. API endpoints issue short-lived upload/download authorizations after ownership checks.
- Never put signed URLs, access tokens, passwords, or GPU credentials in D1.
- User-owned API queries must filter by both resource ID and owner user ID.
- Keep original uploads immutable. Deletion should be an explicit lifecycle operation that removes storage objects and then updates metadata.
- Do not store raw video frames or media bytes in D1.

## Job and usage semantics

- Job states are constrained to a known set. The Worker API is responsible for enforcing valid transitions.
- `progress_percent` is informational and must remain between 0 and 100.
- Queue delivery is at-least-once in practice; job dispatch and worker callbacks must be idempotent.
- Usage events have globally unique idempotency keys. Reserve, consume, release, refund, and adjustment are separate ledger events.
- The initial migration does not implement quota enforcement or payments.

## Workflow seed

The migration inserts `person_cartoonization` version `1` with `is_enabled = 0`. It describes the MVP input preferences and product/background/audio preservation requirements. Keep it disabled until the API, mock worker, and end-to-end tests are implemented.

## Apply and verify later

Do not run this migration against a production database yet. After the Worker project and D1 database are explicitly configured:

1. Confirm the target Cloudflare account and D1 database.
2. Add the D1 binding to the Worker configuration.
3. Apply migrations in order using Wrangler.
4. Verify the six tables and indexes in the intended development database.
5. Run API integration tests against development before considering production.

No Cloudflare resources or databases were created or modified by committing this SQL file.
