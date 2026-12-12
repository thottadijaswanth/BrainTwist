# BrainTwist

**BrainTwist** is a minimalist, completely offline Android brain-training puzzle game built with Flutter and Dart. Designed with the calm typography and hierarchy of a print puzzle publication, BrainTwist lets you start solving immediately with zero internet connection, zero accounts, and zero ads.

---

## Overview

BrainTwist combines hand-curated riddles with deterministic algorithmic puzzle generators so players can progress endlessly across steadily escalating difficulty stages while maintaining a daily challenge habit.

---

## Features

- **Endless Level Progression** — Balanced rotation across all four puzzle categories with six internal difficulty stages (`Beginner` → `Easy` → `Medium` → `Hard` → `Expert` → `Master`) and deterministic seed reproduction across restarts.
- **Daily Challenge** — Four deterministic puzzles every local calendar day (one from each category), complete with daily completion tracking, streaks, and a completion summary.
- **Strict Daily Hint System** — Exactly 5 hints per local calendar day, resetting at midnight, with two progressive hints per puzzle and no duplicate deductions for already-revealed hints.
- **"Think Again" Explanations** — Every solved puzzle reveals a concise explanation of the underlying reasoning or mathematical rule.
- **Category Mode** — Independent progression and difficulty tracking per puzzle category.
- **Progress & Statistics** — Real-time metrics computed from local gameplay data: total solved, first-try count, accuracy percentage, daily streaks, category breakdown, and difficulty breakdown.
- **Achievements** — Eight locally persisted milestones (`First Steps`, `Getting Started`, `Thinker`, `Brain Master`, `Perfect Logic`, `Daily Dedication`, `Category Explorer`, `Mastermind`).
- **Editorial Minimalist Design** — Warm paper light theme and charcoal dark theme, restrained terracotta accent, reduced-motion support, sound & haptic toggles, and safe progress reset.

---

## Four Puzzle Categories

1. **Tricky Questions** *(Curated)* — Deceptively simple questions with unexpected, logically sound answers and accepted answer variations.
2. **Mathematical Puzzles** *(Algorithmic)* — Dynamically generated arithmetic balances, custom operators, symbol equations, modular riddles, algebraic identities, and multi-step word problems.
3. **Sequence Puzzles** *(Algorithmic)* — Pure mathematical progressions including arithmetic, geometric, squares, alternating rules, Fibonacci/Tribonacci recurrences, primes, interleaved progressions, second-order differences, and cube/square-difference patterns.
4. **Lateral Thinking** *(Curated)* — Clever text-based riddles and situational puzzles that reward perspective shifts and unconventional reasoning.

---

## Technology Stack

- **Platform:** Android Only
- **Framework:** Flutter `3.50.1` (`material_ui`)
- **Language:** Dart `3.14.0`
- **Local Persistence:** `shared_preferences` (JSON-serialized local state)
- **System Feedback:** Built-in Flutter `SystemSound` and `HapticFeedback`

---

## Offline Functionality

BrainTwist works **100% offline**:

- No `INTERNET` permission in `AndroidManifest.xml`.
- No remote APIs, cloud databases, analytics, authentication, or subscriptions.
- All curated question banks, algorithmic puzzle engines, daily challenge selection, hint allowances, streaks, statistics, and achievements run and persist locally on the device.

---

## Architecture Overview

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   └── theme/                  # Editorial light/dark palettes & typography
├── core/
│   ├── constants/              # App-wide constants & limits
│   └── utilities/              # Local date helpers & deterministic FNV-1a seeding
├── data/
│   └── question_bank/          # Curated Tricky & Lateral question banks
├── engines/
│   ├── answer_validator.dart   # Numeric equivalence & normalized text matching
│   ├── difficulty_manager.dart # Endless & category difficulty scaling + rotation
│   ├── hint_manager.dart       # 5-hints/day allowance & midnight reset logic
│   ├── math_puzzle_engine.dart # Deterministic multi-strategy math generator
│   ├── question_manager.dart   # Central retrieval & duplicate avoidance
│   └── sequence_puzzle_engine.dart # Deterministic mathematical sequence engine
├── models/                     # Question, PlayerProgress, DailyChallenge, Achievement
├── services/
│   ├── daily_challenge_service.dart
│   ├── feedback_service.dart
│   ├── progress_service.dart
│   └── storage_service.dart
└── features/
    ├── achievements/
    ├── categories/
    ├── common/
    ├── daily_challenge/
    ├── gameplay/
    ├── home/
    ├── progress/
    └── settings/
```

---

## Screenshots

> Add Android device screenshots here after capturing on your target device or emulator:
>
> - Home Screen (Warm Paper & Charcoal themes)
> - Gameplay Screen ("Think Again" explanation & Hints)
> - Daily Challenge & Completion Summary
> - Categories, Progress & Achievements

---

## Build Instructions

Prerequisites: Flutter SDK (`>=3.50`) and Android SDK configured (`flutter doctor` passing).

```bash
# Install dependencies
flutter pub get

# Run static analysis and automated tests
flutter analyze
flutter test

# Build release APK
flutter build apk --release
```

The compiled release APK is generated at:

`build/app/outputs/flutter-apk/app-release.apk`

---

## Installation Instructions

1. Download `app-release.apk` from the [GitHub Releases](https://github.com/thottadijaswanth/BrainTwist/releases) page (or build locally).
2. Transfer the APK to your Android device (or install via ADB):
   ```bash
   adb install build/app/outputs/flutter-apk/app-release.apk
   ```
3. Enable **Install unknown apps** if prompted when sideloading directly on Android.

---

## Release Information

- **Current Version:** `1.0.0` (`v1.0.0`)
- **Release Tag:** `v1.0.0`
- **APK Target:** Android (`< 50 MB`, verified under budget)
- **License / Distribution:** Standalone offline Android build
