# Development Roadmap

This roadmap is staged. Each phase should have a working checkpoint before the next phase expands scope.

## Phase 0 — Product and repository foundation

- [x] Create the public GitHub repository.
- [x] Add product, architecture, roadmap, and safety baseline documents.
- [ ] Confirm the first MVP workflow and measurable quality criteria.
- [ ] Record model and dependency license review for the chosen workflow.

**Exit condition:** agreed MVP scope, architecture boundaries, and technical acceptance criteria.

## Phase 1 — Backend foundation

- [ ] Define API conventions and versioning.
- [ ] Establish environment and secret management.
- [ ] Implement user identity integration and authorization model.
- [ ] Define database schema for assets, jobs, and usage ledger.
- [ ] Implement private upload/download authorization.
- [ ] Implement job creation, status, cancellation, and idempotency.
- [ ] Add a minimal admin/operations view.
- [ ] Add tests and deployment health checks.

**Exit condition:** a user can securely upload a test asset, create a job, and observe its lifecycle without running AI inference.

## Phase 2 — First AI workflow

- [ ] Select one workflow based on feasibility and user value.
- [ ] Define a stable worker request/result contract.
- [ ] Implement queue dispatch and a Python GPU worker.
- [ ] Add progress, retry, timeout, and failure handling.
- [ ] Validate output quality and resource consumption.
- [ ] Test real-world edge cases and media fidelity.

**Exit condition:** one complete source-to-output workflow works reliably on representative test media.

## Phase 3 — Flutter mobile client

- [ ] Build the app shell and navigation.
- [ ] Add sign-in and account screens.
- [ ] Add media selection and upload.
- [ ] Add workflow settings and usage estimate.
- [ ] Add job progress, preview, and download.
- [ ] Test Android and iOS device behavior.

**Exit condition:** a user can complete the first workflow from a phone.

## Phase 4 — Commercial readiness

- [ ] Add plans, subscription/payment integration, and usage entitlements.
- [ ] Define refunds/credit restoration for failed jobs.
- [ ] Add privacy controls, deletion, and retention enforcement.
- [ ] Complete security, abuse prevention, and content moderation.
- [ ] Complete legal review of model, data, music, likeness, and platform rights.
- [ ] Add monitoring, support workflows, backups, and incident procedures.
- [ ] Prepare store listings and comply with current app-store billing rules.

**Exit condition:** operational, legal, privacy, and payment readiness reviewed before public launch.

## Later — Expand creation modes

Add additional styles, avatar/presenter generation, image-to-video, product showcase, and creative advertising as separate workflows with independent quality and cost validation.
