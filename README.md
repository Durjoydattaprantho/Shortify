<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/brand/shortify_logo_dark.png" />
    <source media="(prefers-color-scheme: light)" srcset="assets/brand/shortify_logo_light.png" />
    <img alt="Shortify — Long links, made short." src="assets/brand/shortify_logo_light.png" width="460" />
  </picture>
</p>

<h3 align="center">Smart URL Shortener built with Flutter</h3>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.12-0175C2?logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Desktop-3D35C9" alt="Platform" />
  <a href="https://shortify-url-shortener.web.app"><img src="https://img.shields.io/badge/Live%20Demo-Firebase%20Hosting-16A34A?logo=firebase&logoColor=white" alt="Live Demo" /></a>
</p>

A clean, modern **Flutter** URL shortener app featuring universal URL detection, smart bracket unwrapping, a live 5-step shortening pipeline with real HTTP redirect verification, QR Code Studio, click analytics, Light/Dark themes, and English / বাংলা localization.

---

## Brand Identity

| Light Logo | Dark Logo | App Icon |
| :---: | :---: | :---: |
| <img src="assets/brand/shortify_logo_light.png" alt="Shortify Light Logo" width="260" /> | <img src="assets/brand/shortify_logo_dark.png" alt="Shortify Dark Logo" width="260" /> | <img src="assets/brand/shortify_icon.png" alt="Shortify App Icon" width="84" /> |

---

## Live Demo

**[Open Shortify Live Web App (Firebase Hosting)](https://shortify-url-shortener.web.app)**

> Powered by **Firebase Cloud Firestore** (`shortify-url-shortener`, region `asia-south1`) for real-time link sync, atomic click counters, and live theme/language preferences.
> Also includes a GitHub Pages workflow at [`.github/workflows/deploy-web.yml`](.github/workflows/deploy-web.yml).

---

## UI Screenshots

### Onboarding & Dashboard

| Splash | Onboarding | Home | Create Short URL |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/01_splash.png" alt="Splash Screen" width="210" /> | <img src="screenshots/02_onboarding.png" alt="Onboarding Screen" width="210" /> | <img src="screenshots/03_home.png" alt="Home Dashboard" width="210" /> | <img src="screenshots/04_create.png" alt="Create Short URL" width="210" /> |

### Link Management & Analytics

| My Links | Link Details & QR | Analytics | Settings (Light) |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/05_links.png" alt="My Links" width="210" /> | <img src="screenshots/06_link_details.png" alt="Link Details & QR Preview" width="210" /> | <img src="screenshots/07_analytics.png" alt="Analytics Dashboard" width="210" /> | <img src="screenshots/08_settings.png" alt="Settings Light Mode" width="210" /> |

### Dark Mode & Live 5-Step Shortening Process

| Settings (Dark Mode) | 5-Step Bracket & Live URL Pipeline |
| :---: | :---: |
| <img src="screenshots/09_dark_mode.png" alt="Settings Dark Mode" width="220" /> | <img src="screenshots/10_shorten_process.png" alt="5-Step URL Shortening Process" width="260" /> |

---

## Features

- **Universal URL Detection & Smart Bracket System**
  - Accepts `https://`, `http://`, bare domains (`youtube.com/watch?v=...`), `www.` links, URLs pasted inside messages, `localhost`/private IPs, and custom schemes (`mailto:`, `tel:`, `sms:`, `whatsapp:`, `tg:`, `upi:`).
  - Automatically unwraps outer wrapper pairs (`[...]`, `(...)`, `{...}`, `<...>`, quotes, `«...»`, `【...】`, `「...」`, `《...》`), nested wrappers (`([...])`), and Markdown links (`[Title](url)`).
  - Preserves balanced inner parentheses (e.g., Wikipedia links) and safely percent-encodes inner query brackets (`[0]` → `%5B0%5D`).
- **Live Working Short URLs**
  - Native (Android / iOS / Windows / macOS / Linux): `TinyURL → is.gd → v.gd → clck.ru` fallback chain with real HTTP redirect verification.
  - Web: uses CORS-enabled `clck.ru` via `dart:js_interop` Fetch API with zero extra packages.
- **5-Step Live Process Tracker**
  - Displays each stage live: **Extract & Unwrap Brackets → Detect URL Type → Validate & Normalize → Generate Working Short URL → Verify Redirect & Save**.
- **Full Link Management & QR Studio**
  - Search, sort, filter (`All` / `Active` / `Expired`), edit, delete, copy, preview QR codes, and trace redirects with live click counting.
- **Analytics & Customization**
  - Timeframe switcher (`7 days`, `30 days`, `90 days`, `All Time`), gradient Click Activity chart, Device Breakdown bars, Countries & Referrers.
  - Instant **Light / Dark** theme toggle and **EN / বাংলা** language switch.

---

## Getting Started

```bash
git clone https://github.com/Durjoydattaprantho/Shortify.git
cd Shortify
flutter pub get
flutter run
```

### Build & Test

```bash
flutter analyze
flutter test
flutter build web --release --base-href "/Shortify/"
```
