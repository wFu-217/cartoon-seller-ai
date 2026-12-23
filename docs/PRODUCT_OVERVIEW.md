# Product Overview

## 1. Product vision

Cartoon Seller AI is a mobile-first AI video creation product for people and businesses that need engaging product marketing content without operating complex desktop AI workflows.

The product should support several creation methods rather than being limited to converting a real person into a cartoon.

## 2. Intended users

- Small online sellers and independent merchants.
- Short-form video creators and social commerce operators.
- Small marketing teams and agencies.
- Businesses producing product demonstrations and promotional clips.

## 3. Planned capability areas

### A. Video style transformation

Transform selected visual elements or a whole scene into styles such as 3D cartoon, anime, cinematic animation, chibi, clay/puppet, or illustration.

Key requirement: offer controls for what may be stylized. For product-focused footage, preserve the real product and its identifying details wherever the selected workflow promises product fidelity.

### B. AI presenter and avatar

Generate presenter-led clips from authorized photos, scripts, and optionally voice samples. Require clear rights and consent for the person's likeness and voice.

### C. Image-to-video

Animate user-provided portraits, product photos, and scene images. Provide prompt and motion controls, with clear disclosure that generated details may differ from the source.

### D. Product showcase

Create product-focused clips such as model presentation, turntable-style views, and usage scenarios. The workflow must distinguish source-faithful product imagery from AI-generated illustrative scenes.

### E. Creative advertising

Assist with scripts, storyboards, scene concepts, and short promotional videos based on product information and user direction.

## 4. Typical user journey

1. Create an account and accept the relevant terms.
2. Choose a creation workflow.
3. Upload source video, images, product assets, or a script.
4. Choose style, output format, and processing options.
5. Review estimated usage/credits and submit the job.
6. Follow asynchronous progress and receive failure or completion status.
7. Preview the result, download it, or delete the source and output.

## 5. Product fidelity requirements

For workflows that promise to preserve a real product:

- Preserve product shape, colors, packaging, cover artwork, labels, logos, and readable text.
- Do not silently replace, beautify, or hallucinate product details.
- Preserve the correct front/behind relationship between hands and products.
- Treat fingers, hands, and product boundaries as interacting layers, not independent masks.
- Provide a review step and communicate limitations when exact preservation cannot be guaranteed.

Example: in a video where a person holds a real book, the person may be stylized while the book cover, spine, page text, and physical appearance remain sourced from the original footage.

## 6. MVP scope

The first MVP should prove one end-to-end workflow before expanding into all capability areas. Selection criteria:

- A visible user benefit.
- A technically achievable processing pipeline.
- Manageable GPU cost and processing time.
- Measurable output quality.
- Clear rights and privacy requirements.

The exact first workflow will be selected after the backend foundation and technical feasibility review.

## 7. Non-goals for the first stage

- Building every AI video feature at once.
- Training a proprietary foundation model.
- Requiring users to install desktop AI environments.
- Promising perfect product preservation before it is validated.
