# Security Policy

## Reporting a vulnerability

Please do not publish exploitable vulnerability details, credentials, private media, or personal data in a public issue.

Use GitHub's private vulnerability reporting feature if enabled for this repository. Otherwise, contact the repository owner privately through GitHub to coordinate a report.

## Development requirements

- Never commit API tokens, passwords, private keys, signing certificates, or production credentials.
- Store runtime secrets in the hosting provider's secret manager.
- Do not commit user videos, photos, generated media, or private test data.
- Do not commit model weights or large datasets.
- Use least-privilege credentials and rotate exposed secrets immediately.
- Validate uploads and authorize every job and media access.
- Avoid logging raw user content, credentials, or sensitive personal information.
- Keep dependencies patched and review security advisories.
