# MVP Input Standards and Quality Evaluation

**Workflow:** MVP Workflow A — real-person product-video cartoonization  
**Purpose:** Define a manageable first input envelope and a repeatable evaluation method before selecting a production model.

## 1. Supported input envelope for the first prototype

These are proposed prototype limits, not permanent product limits. They should be adjusted after measuring upload reliability, GPU memory, processing time, and output quality.

| Attribute | Initial target | Handling outside target |
| --- | --- | --- |
| Duration | 5–15 seconds | Reject longer clips in the first prototype with a clear message |
| Orientation | Vertical 9:16 preferred | Accept other aspect ratios only in controlled tests; preserve framing |
| Resolution | 720 × 1280 preferred; up to 1080 × 1920 for evaluation | Normalize a working copy; preserve original source |
| Frame rate | 24, 25, or 30 fps preferred | Normalize timestamps/frame cadence; avoid silently changing playback speed |
| Container | MP4 preferred; MOV may be accepted after validation | Reject unsupported containers with a clear explanation |
| Video codec | H.264 preferred | Transcode supported alternatives before inference |
| Audio | AAC preferred; audio may be absent | Preserve original audio when present |
| File size | Prototype cap: 150 MB | Reject before upload or processing and show the limit |
| Scene | One presenter and one primary product | Multiple people/products are outside initial acceptance scope |

The API must validate actual media metadata after upload. File extensions and client-declared MIME types are not sufficient.

## 2. Recording guidance shown to users

For the best first-version results, advise users to:
- Keep one presenter and one main product in frame.
- Keep the product visible and reasonably well lit.
- Avoid rapid camera movement, heavy motion blur, and abrupt cuts.
- Avoid hands fully covering the product for long periods.
- Keep the presenter and product separated from visually cluttered backgrounds where possible.
- Record in a quiet environment if the original voice is important.
- Use a stable camera and avoid digital zoom during the clip.

These are quality recommendations, not reasons to reject every imperfect video.

## 3. Test-set design

Use only videos created by the project team or submitted with explicit permission for testing. Do not place customer uploads or private faces in the public repository. Store test media in a private, access-controlled location; Git should contain only test descriptions and evaluation results.

Create a compact first evaluation set with at least these scenarios:

| Test ID | Scenario | Main risk to evaluate |
| --- | --- | --- |
| T01 | Presenter holds product steadily at chest height | Basic mask quality and product preservation |
| T02 | Presenter moves the product closer to the camera | Scale/perspective changes and tracking |
| T03 | Fingers cross the product front | Hand/product occlusion order |
| T04 | Product rotates in the presenter's hands | Tracking and changing visible product surface |
| T05 | Presenter turns or moves quickly | Temporal stability and identity consistency |
| T06 | Product has small printed text or a detailed logo | Text and brand-mark preservation |
| T07 | Low light or motion blur | Conservative fallback behavior |
| T08 | Product is partly hidden behind a hand or arm | Uncertain boundaries and safe fallback |
| T09 | Presenter moves against a cluttered background | Person/background segmentation |
| T10 | Source contains speech and background sound | Audio preservation and synchronization |

For each clip, record duration, dimensions, frame rate, audio presence, and a short note describing the expected difficult regions. Keep original files unchanged.

## 4. Evaluation rubric

Score each dimension from 1 to 5. A higher score is better. Evaluators should inspect the entire clip, not only a selected attractive frame.

| Dimension | 1 — Unacceptable | 3 — Usable with visible defects | 5 — Strong |
| --- | --- | --- | --- |
| Product fidelity | Product shape/text/logo visibly altered | Mostly preserved, minor local defects | Product appearance and readable details match source |
| Hand/product occlusion | Clear incorrect overlap | Occasional boundary errors | Correct front-to-back order throughout |
| Temporal stability | Severe flicker or mask jumps | Some visible instability | Stable appearance and boundaries |
| Presenter stylization | Broken or inconsistent person rendering | Recognizable style with some defects | Coherent style and recognizable motion |
| Background preservation | Major unintended changes | Minor changes near boundaries | Background remains consistent with source |
| Audio and sync | Missing audio or obvious desync | Small tolerable variation | Original audio preserved and synchronized |
| Export integrity | Corrupt, incomplete, or wrong duration | Plays with minor technical issues | Valid MP4 with expected duration and frame cadence |

Record a short defect note for every score below 4. Do not average away a critical product-fidelity failure.

## 5. Release gates for the first internal demo

A candidate pipeline should not be called demo-ready unless:
- All test clips complete or fail with a clear, recoverable explanation.
- No product text/logo is intentionally passed through the stylization model.
- No test clip has a severe product deformation caused by synthesis.
- Hand/product overlap is correct in the majority of evaluated frames, with uncertain cases flagged or handled conservatively.
- No severe temporal flicker makes the clip unusable.
- Original audio is present and synchronized when the source has audio.
- Output files pass playback and metadata checks.
- Processing time, peak GPU memory, and failure rate are recorded for every run.
- The model, weights, code, and dependencies have passed commercial-use license review before any commercial deployment.

For the first internal demo, use human review of every output. Automated quality checks are helpful but do not replace visual review.

## 6. Per-run experiment record

For each pipeline/model version, record:
- Test ID and source asset checksum.
- Pipeline version and model/checkpoint identifier.
- Model and dependency license review status.
- Hardware/GPU type and available VRAM.
- Input and output metadata.
- Processing time by stage and peak GPU memory.
- Retry count and structured error codes.
- Scores for all evaluation dimensions.
- Reviewer notes and pass/fail decision.

Do not record personal data beyond what is necessary for authorized testing. Keep media private and define a deletion date for test assets.

## 7. Prototype decision

Start with the preferred 9:16, 720p, 5–15 second envelope and the ten scenario descriptions above. Run a small number of representative clips through candidate approaches before committing to a model. Expand resolution, duration, styles, and scene complexity only after quality and cost are measured.
