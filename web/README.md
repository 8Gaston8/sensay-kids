# Sensay Kids web tester

A one-page, no-login companion to the Sensay Kids iOS app. Parents can describe any family situation, generate a short personalized story with simple read-aloud guidance, and download a visibly watermarked test PDF.

The prototype stores nothing and sends no family information to a server. Story generation and PDF creation happen inside the browser.

## Run locally

Requires Node.js 22.13 or newer.

```bash
npm ci
npm run dev
```

Open `http://localhost:3000`.

## Validate

```bash
npm test
```

This creates a production build and checks the rendered product content and social sharing image.

## Product coordination

Changes that affect the product experience should be mirrored in the native iOS app under the parent project’s `Sensay/` directory. The shared contract is documented in the parent `AGENTS.md`.
