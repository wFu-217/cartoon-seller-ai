# MVP Workflow A: Real-Person Product Video Cartoonization

**Decision:** The first MVP workflow is real-person product-video cartoonization.  
**Primary promise:** Stylize the presenter while preserving the real product and the original audio.  
**Initial scope:** One presenter, one main product, short vertical clips, one 3D-cartoon style, unchanged background.

## 1. User experience

1. User uploads a short source video.
2. The app checks duration, resolution, file size, and audio presence.
3. User previews the source and chooses the initial 3D-cartoon style.
4. User confirms which visible object is the product if automatic detection is uncertain.
5. The app creates a job and shows queued/processing progress.
6. The service processes a low-resolution preview first when practical.
7. User reviews the preview for face, hands, product appearance, text/logo clarity, and motion.
8. The service renders the final output, combines the original audio, and makes the video available for download.

The app must explain that results depend on source-video quality and that complex occlusions may require review.

## 2. Processing pipeline

### Stage 1 — Ingest and normalize
- Validate the upload and ownership.
- Probe codec, frame rate, dimensions, duration, rotation metadata, and audio streams.
- Preserve the original file as an immutable private source asset.
- Create a normalized working copy with consistent timestamps and frame ordering.
- Reject unsupported or excessive inputs with a clear user-facing reason.

### Stage 2 — Analyze the video
For each frame, estimate:
- Presenter/person region.
- Face and head region.
- Hands and arms where supported.
- Main product region.
- Background region.
- Occlusion order where a hand/person passes in front of or behind the product.

Track regions across adjacent frames so that masks do not jump or flicker. Allow a user correction when the product detector is uncertain.

### Stage 3 — Build protection and style masks
Create temporally consistent masks for:
- **Product protection:** pixels belonging to the real product must come from the original video.
- **Presenter stylization:** the presenter is eligible for style conversion.
- **Background protection:** the initial MVP keeps the original background unchanged.
- **Occlusion boundaries:** preserve the correct front-to-back ordering between hands, arms, and product.

Do not assume that a single person mask is sufficient. A product held in the presenter's hands requires separate product and hand/arm handling.

### Stage 4 — Stylize the presenter
- Apply the selected 3D-cartoon style only to eligible presenter regions.
- Maintain identity and appearance consistency across frames.
- Preserve pose, body movement, and timing as closely as the selected model allows.
- Use temporal conditioning/tracking or another video-consistent method to reduce flicker.
- Do not stylize product pixels or the protected background.

The model and inference strategy remain replaceable. No specific model is selected until commercial licensing, hardware needs, temporal quality, and product-preservation tests are evaluated.

### Stage 5 — Composite layers
Use the original frame as the base:
1. Keep the original background.
2. Insert the stylized presenter in the presenter region.
3. Restore the original product pixels in the correct layer order.
4. Reconstruct or retain hand/arm regions according to the measured occlusion order.
5. Blend boundaries carefully without blurring product text, labels, or logos.

If the system cannot confidently separate a hand from a product boundary, prefer a conservative fallback: retain more original pixels around the boundary or flag the preview for review rather than inventing product details.

### Stage 6 — Restore audio and export
- Reuse the original audio stream without voice cloning or speech regeneration.
- Preserve synchronization with the processed video.
- Export a standard MP4 output with validated dimensions, frame rate, duration, and audio/video synchronization.
- Store the result as a private output asset and provide a short-lived download authorization.

## 3. Product-fidelity rules

The following are acceptance requirements, not optional style preferences:

- Product shape, packaging, cover, labels, brand marks, and printed text should remain sourced from original pixels.
- Do not redraw, beautify, translate, replace, or hallucinate product text or logos.
- Preserve the product's movement and perspective from the source video.
- Preserve the correct hand/product overlap in each frame.
- When the product is blurred, occluded, or outside the frame in the source, do not fabricate missing details.
- If reliable preservation is not possible, show a warning or request a user correction.

## 4. MVP boundaries

Included:
- One presenter.
- One primary product.
- One 3D-cartoon style preset.
- Original background retained.
- Original audio retained.
- Short clips and a limited set of supported input formats.
- Preview and final render.

Deferred:
- Multiple presenters or multiple interacting products.
- Background replacement or generated scenes.
- Voice cloning, lip-sync generation, and AI narration.
- Long-form videos and batch processing.
- User-defined style prompts and a large style marketplace.
- Automatic ad copy, subtitles, and publishing integrations.

## 5. Quality checks

Before marking a job successful, validate:
- Every expected frame exists and is in sequence.
- No major gaps, black frames, or severe boundary artifacts.
- Product region remains visually consistent with the source.
- Product text/logo regions are not passed through the stylization model.
- Presenter masks do not visibly flicker or leak into the product.
- Audio is present when the source had audio and remains synchronized.
- Output duration and frame rate are within the supported tolerance.

The preview review should explicitly ask the user to inspect the product, fingers/occlusion, face, and motion. A technically completed render is not automatically a quality-approved render.

## 6. Failure handling

- Analysis failure: retain the upload and explain which analysis step failed.
- Uncertain product mask: request user correction or use a conservative original-pixel fallback.
- Stylization failure: retry only when the failure is transient and safe to retry.
- Composite failure: do not publish a partial or misleading output as successful.
- Audio/export failure: retry the export stage without rerunning expensive AI inference when intermediate assets are valid.
- User cancellation: stop work at a safe checkpoint and clean temporary assets according to retention policy.

Each stage should write structured status, timing, and error codes to the job record. Do not log raw media or credentials.

## 7. GPU worker stage contract

The orchestrator sends a job ID and authorized asset references to the worker. The worker:
- Fetches only the job's authorized source assets.
- Writes intermediate artifacts to private storage.
- Reports stage changes and progress through an authenticated internal channel.
- Uploads the final output and returns metadata.
- Uses idempotency keys so retries do not create duplicate outputs or usage charges.

Suggested stage names:
`ingest`, `analyze`, `masks`, `stylize`, `composite`, `audio_mux`, `quality_check`, `export`.

## 8. Evaluation plan before choosing a model

Build a small, permissioned test set covering:
- Product held steadily in front of the body.
- Hands crossing the product.
- Product rotating or moving.
- Presenter turning or moving quickly.
- Motion blur and partial occlusion.
- Small printed text and detailed packaging.
- Different lighting and backgrounds.

Compare candidate pipelines on:
1. Product pixel preservation and text/logo readability.
2. Correct hand/product occlusion.
3. Temporal stability and flicker.
4. Presenter style quality and identity consistency.
5. Processing time and GPU memory.
6. Commercial license and deployment rights.

Do not choose a model from a single attractive still frame. The decision must be based on full-clip tests and license review.

## 9. Next engineering step

Before implementing the production pipeline, define the MVP input limits and create a small evaluation protocol. Then implement the backend job skeleton with a mock worker, so upload, queue, progress, cancellation, and result delivery can be tested without paying for GPU inference.
