# VaultX

VaultX is a premium daily reward experience that blends fintech-inspired polish with game-like progression. The product includes a Flutter mobile application and a Next.js marketing landing page, both built around a dark luxury visual system, programmatic visual effects, haptics, glassmorphism, and cinematic reward moments.

## Product Vision

VaultX is not a standard rewards app. It is designed as a high-end ritual: users unlock safes, fracture crystals, collect rare artifacts, complete missions, recharge energy through sponsor uplinks, and manage a premium digital identity. The UI language is intentionally obsidian, navy, platinum, and brushed gold.

## Highlights

- Programmatic 3D splash surface with a custom painted vault/crystal artifact.
- Premium onboarding with glassmorphism, shader reflections, and gold-accent CTAs.
- Dashboard with stat telemetry, a custom safe-cracker dial, haptic angle feedback, and a floating glass navigation bar.
- Dig Zone with a holographic crystal, weak point fracture mechanics, particle bursts, and reward core reveal.
- Reward Reveal with rarity aura, haptic odometer, flash choreography, and vector particle burst.
- Holographic Collection cards with 3D tilt, foil glare, locked/unlocked states, and micro-haptics.
- Vault Pass VIP screen with an obsidian/gold visual system and a black-card inspired pass.
- Auth flow with glowing custom text fields, haptic input feedback, password strength visor, and shimmer submit state.
- Daily Missions command center with custom neon progress tubes, animated checkmarks, and haptic claim show.
- Energy Capsule sponsor modal with a programmatic 3D energy core and scanner line.
- Profile and Settings console with a holographic ID card, custom cyber switches, odometer stats, and refined danger actions.
- Next.js landing page with Framer Motion scroll animation, glass CTAs, responsive hamburger navigation, SEO metadata, and legal pages.

## Tech Stack

### Mobile App

- Flutter
- Riverpod
- GoRouter
- flutter_animate
- Google Fonts
- Firebase Core placeholder service
- CustomPaint, Matrix4, ShaderMask, BackdropFilter, and haptic APIs

### Landing Page

- Next.js App Router
- React
- Tailwind CSS
- Framer Motion
- TypeScript

## Repository Structure

```text
lib/
  core/
    routing/
    theme/
  features/
    auth/
    collection/
    dig/
    home/
    missions/
    onboarding/
    premium/
    profile/
    reward/
    splash/
  services/
  shared/
app/
  page.tsx
  layout.tsx
  privacy/
  terms/
components/
  vaultx-landing.tsx
test/
  widget_test.dart
```

## App Routes

| Route | Surface |
| --- | --- |
| `/splash` | Programmatic 3D splash |
| `/onboarding` | Premium onboarding |
| `/auth` | Secure welcome |
| `/login` | Login terminal |
| `/register` | Register terminal |
| `/home` | Dashboard and Safe Cracker |
| `/dig` | Crystal Dig Zone |
| `/reward` | Reward Reveal |
| `/collection` | Holographic Collection |
| `/missions` | Daily Missions |
| `/premium` | Vault Pass |
| `/profile` | Holographic Profile |
| `/settings` | System Control Panel |

## Getting Started

### Prerequisites

- Flutter SDK 3.41 or newer
- Dart SDK 3.11 or newer
- Node.js 24 or newer
- npm 11 or newer

### Install Flutter Dependencies

```bash
flutter pub get
```

### Run the Flutter App

```bash
flutter run
```

For web preview:

```bash
flutter run -d chrome
```

### Install Landing Page Dependencies

```bash
npm install
```

### Run the Landing Page

```bash
npm run dev
```

The landing page is served by default at:

```text
http://127.0.0.1:3000
```

## Quality Checks

Run Flutter analysis:

```bash
flutter analyze --no-pub
```

Run Flutter widget tests:

```bash
flutter test
```

Build the Next.js landing page:

```bash
npm run build
```

Current verified status:

- Flutter analyzer: passing
- Flutter widget tests: passing
- Next.js production build: passing
- Landing page SEO metadata: configured
- Privacy Policy and Terms of Use routes: present

## Design Principles

- No default white or light gray app backgrounds.
- No ordinary Material UI shortcuts for premium surfaces.
- No dependency on external 3D model assets for core visual moments.
- Programmatic depth through CustomPaint, Matrix4, ShaderMask, gradients, and blur.
- Dark 60-30-10 palette: obsidian, deep navy, platinum, and premium gold.
- Performance-conscious animation using bounded particles, repaint boundaries, and focused state updates.
- Mobile-first responsive landing page with no white flash on load.

## Firebase

Firebase initialization is represented by a safe placeholder service so the app can flow without crashing while production configuration is pending.

## Legal Pages

The landing page includes non-empty legal routes required for store review readiness:

- `/privacy`
- `/terms`

## License

Copyright (c) 2026 VaultX.

All rights reserved unless a separate license file is added.
