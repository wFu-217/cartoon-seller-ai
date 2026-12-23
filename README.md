# Cartoon Seller AI

An AI-powered product video creation platform designed for creators and businesses. The product is planned as a mobile-first application backed by cloud services and replaceable AI processing workers.

> **Project status:** Foundation and architecture planning. The first end-to-end video workflow has not yet been selected or implemented.

## Product direction

Cartoon Seller AI aims to help users create product-focused marketing videos from their own footage, photos, product images, and scripts. Planned capabilities include:

- Multi-style video stylization while preserving important original footage details.
- AI avatar and presenter videos, subject to identity and voice authorization.
- Image-to-video generation.
- Product showcase videos with accurate product appearance.
- Script-assisted creative advertising and short-form story videos.

These are planned capabilities, not claims that the current software already supports them.

## High-level architecture

- **Mobile app:** Flutter for Android and iOS.
- **Business API:** Cloudflare Workers.
- **Application data:** Cloudflare D1 initially.
- **Media storage:** Cloudflare R2.
- **Asynchronous jobs:** Cloudflare Queues.
- **AI processing:** Independently deployable Python GPU workers.
- **Operations:** Web-based administration and monitoring.
- **Source control:** GitHub.

The mobile app handles user interaction, uploads, job status, previews, and downloads. GPU-intensive inference and video processing run in separate worker services.

See [Architecture](docs/ARCHITECTURE.md), [Product Overview](docs/PRODUCT_OVERVIEW.md), and [Roadmap](docs/ROADMAP.md).

## Core product principles

1. **Protect the product:** When a user asks to stylize a person in a product video, real products, packaging, labels, logos, and readable text should remain faithful to the source. Person/product occlusion and hand interactions must be handled carefully.
2. **Modular AI:** Models and GPU providers should be replaceable behind stable processing interfaces.
3. **Mobile-first:** Users should not need to install Python, CUDA, or AI model weights.
4. **Privacy by design:** User media is private by default, access-controlled, and deletable. User uploads must not be used for model training without explicit permission.
5. **Commercially responsible:** Review model, dataset, dependency, music, image, voice, and likeness rights before enabling each capability.
6. **Cost-aware:** Start with a small MVP, asynchronous processing, usage limits, and transparent failure/refund behavior.

## Development approach

Work in small, verifiable stages. Begin with product and system foundations, then build the backend, one complete AI workflow, the mobile client, and commercial operations.

## Repository and licensing

This repository is public for project development and collaboration. **No open-source license has been selected yet.** Until a license is added, do not assume that the code is licensed for reuse, redistribution, or commercial use.

## Security

Never commit API keys, passwords, signing keys, private user media, model weights, or local environment files. See [Security Policy](SECURITY.md).
