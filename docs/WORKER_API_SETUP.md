# Worker API Setup

This is the first Cloudflare Worker API skeleton for the MVP. It is intentionally not production-ready and has not been deployed.

## Files

- `apps/api/src/index.ts` — Worker routes.
- `apps/api/wrangler.toml` — Worker and D1 binding configuration.
- `apps/api/package.json` — local development scripts and dependencies.
- `apps/api/tsconfig.json` — strict TypeScript configuration.
- `apps/api/.dev.vars.example` — example local environment variables.

## Implemented routes

### `GET /api/v1/health`
Runs a small D1 query and reports whether the configured database is reachable. It does not expose database identifiers or secrets.

### `GET /api/v1/workflows`
Returns only enabled workflow configurations. The seeded `person_cartoonization` workflow remains disabled until a processing implementation is ready.

### `POST /api/v1/jobs`
Currently returns `501 authentication_not_configured`. This is intentional: job creation must not be enabled before identity verification, user ownership checks, input validation, quota reservation, and queue dispatch are implemented.

Unknown routes return a stable JSON error response. Responses include a request ID and disable caching.

## Local setup after Cloudflare D1 is created

Run commands from the repository root:

1. Install the API package dependencies:

   `cd apps/api`

   `npm install`

2. Create or select a dedicated development D1 database in the intended Cloudflare account.

3. Copy its database ID into `apps/api/wrangler.toml`, replacing `REPLACE_WITH_DEV_D1_DATABASE_ID`. Do not use a production database for the first test.

4. Return to the repository root and apply the migration locally:

   `npx wrangler d1 migrations apply cartoon-seller-ai-dev --local --config apps/api/wrangler.toml`

5. Start the local Worker from the API directory:

   `npm run dev`

6. Test:
   - `GET http://localhost:8787/api/v1/health`
   - `GET http://localhost:8787/api/v1/workflows`

   The workflow list should be empty while the first workflow is disabled.

7. Run TypeScript validation from the API directory:

   `npm run typecheck`

The exact Wrangler CLI behavior should be checked against the installed version before applying any remote migration.

## Before remote deployment

- Confirm the Cloudflare account and development database explicitly.
- Replace the placeholder D1 database ID.
- Apply and verify the migration against the development database only.
- Configure the allowed app origin.
- Add authentication verification and authorization before enabling user-specific endpoints.
- Add queue bindings and a separately authenticated GPU worker only in a later step.
- Store secrets using Cloudflare's secret management; never commit them to Git.

## Current limitations

- No Cloudflare Worker has been deployed.
- No D1 database has been created or modified by this commit.
- No authentication provider is configured.
- Job creation, asset upload, queue dispatch, and GPU processing are not implemented yet.
- This skeleton is a safe starting point for local integration tests, not a public production API.
