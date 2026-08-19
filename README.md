# Sensay Kids

Sensay Kids is a parent-led iPhone and iPad app for everyday family situations—big, small, new, or challenging. It creates practical guidance and a short, age-appropriate story grounded in attachment-informed principles.

Try the web tester: **https://8gaston8.github.io/sensay-kids/**

## First vertical slice

- Two-step onboarding: a plain-language attachment and shared-reading introduction, then the child’s local story settings
- Frictionless start with no account or login
- Nickname, one of three age-based story modes, and a persistent illustrated interest world including nature, ocean, and cars
- An open prompt for what happened and what the parent hopes will happen next, alongside concrete age-relevant examples
- Local, deterministic story generation for ages 0–2, 2–3, and 4–5
- Age-specific vocabulary, page count, emphasis, and read-aloud direction
- Page-by-page open-book reader with clear page-turn arrows and a saved library
- Five reusable illustrated worlds with fuller scenes, consistent landscapes, palettes, props, and recurring characters
- Logo-watermarked landscape PDF spreads with an illustrated cover, story pages, and grown-up guide
- No network requests or third-party tracking

## Run

```sh
xcodegen generate
open Sensay.xcodeproj
```

The project targets iOS 17 and uses SwiftUI. The current generator is intentionally local so product behavior and safety rules can be tested before connecting a hosted AI service. Nickname, age, story world, situations, and saved books remain on the device.

To run the web tester locally:

```sh
cd web
npm ci
npm run dev
```

Every push to `main` builds the static web tester and publishes it through GitHub Pages.

## Public App Store path

The app target is prepared for normal Apple signing, versioned as 1.0 (build 1), and categorized as Education. A public App Store link still requires an Apple Developer team, a unique registered bundle identifier, final app icons and screenshots, privacy and age-rating answers, and an App Store Connect submission.
