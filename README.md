# BrainTwist

**BrainTwist** is a minimalist, completely offline Android brain-training puzzle game built with Flutter and Dart. Designed with the calm typography and hierarchy of a print puzzle publication, BrainTwist combines text puzzles with a **procedural visual puzzle engine** and **interactive trick puzzles**—with zero internet connection, zero accounts, and zero ads.

---

## Overview

BrainTwist pairs hand-curated riddles with deterministic algorithmic generators and runtime Canvas illustrations so players can progress endlessly across steadily escalating difficulty stages while maintaining a daily challenge habit.

---

## Features

- **Procedural Visual Puzzle Engine (v1.1.0)** — Generates crisp, publication-style diagrams at runtime using Flutter `Canvas` and `CustomPainter` with zero image bloat. Visuals appear selectively only when they deepen clarity or gameplay.
- **Interactive Trick & Logic Puzzles (v1.1.0)** — Supports touch selection (`selectOne`, `selectMultiple`), sequence reordering (`reorderSequence` via drag or arrows), and drag-and-drop/tap placement (`placeIntoTargets`).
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

1. **Tricky Questions** *(Curated — 54 puzzles)* — Deceptively simple questions with unexpected, logically sound answers, selective scene/object illustrations (tables, clocks, wells, ship ladders), and interactive visual comparisons.
2. **Mathematical Puzzles** *(Algorithmic)* — Dynamically generated arithmetic balances, custom operators, symbol-weight diagrams, 3×3 missing-number grids, geometric area/perimeter grids, balance scales, number-machine pipelines, and algebraic word problems.
3. **Sequence Puzzles** *(Algorithmic)* — Visual number-sequence diagrams (arithmetic, geometric, squares, Fibonacci/Tribonacci, primes, interleaved, second-order differences, cubes) plus visual geometric shape sequences (alternating cycles, rotations, polygon side counts).
4. **Lateral Thinking** *(Curated — 52 puzzles)* — Clever text-based riddles, minimalist scene illustrations (elevator floors, 3-switch room, two jars, bridge crossing, wireframe cube), and interactive deduction puzzles.

---

## Visual Puzzle Engine

BrainTwist renders illustrations procedurally without storing per-question PNG/image files:

- **Single Source of Truth:** `MathPuzzleEngine`, `SequencePuzzleEngine`, and curated banks emit typed `VisualSpec` and `InteractionSpec` data synchronized with the puzzle answer and explanation.
- **Visual Validation & Fallback:** `VisualPuzzleEngine.isValid` checks grid dimensions, sequence node counts/terms, element counts, and interactive target mappings; `VisualPuzzleEngine.sanitize` safely falls back to text-only presentation if a spec is invalid.
- **Reusable Drawing Library:** Six lightweight `CustomPainter` modules (`GridPainter`, `ShapeElementPainter`, `SequenceDiagramPainter`, `MathDiagramPainter`, `SceneAndObjectPainter`, and shared `BrainDrawingPrimitives`) draw geometric primitives, everyday objects, and scenes using the app's active `BrainPalette`.

---

## Technology Stack

- **Platform:** Android Only
- **Framework:** Flutter `3.50.1` (`material_ui`)
- **Language:** Dart `3.14.0`
- **Local Persistence:** `shared_preferences` (JSON-serialized local state)
- **Procedural Rendering:** Built-in Flutter `Canvas`, `CustomPainter`, `RepaintBoundary`, `Draggable`, `DragTarget`
- **System Feedback:** Built-in Flutter `SystemSound` and `HapticFeedback`

---

## Offline Functionality

BrainTwist works **100% offline**:

- No `INTERNET` permission in `AndroidManifest.xml`.
- No remote APIs, cloud databases, analytics, image-generation APIs, or online services.
- All curated question banks, algorithmic puzzle engines, procedural illustrations, interactive puzzles, daily challenges, hint allowances, streaks, statistics, and achievements run and persist locally on the device.

---

## Architecture Overview

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   └── theme/                      # Editorial light/dark palettes & typography
├── core/
│   ├── constants/                  # App-wide constants & limits (v1.1.0)
│   └── utilities/                  # Local date helpers & deterministic FNV-1a seeding
├── data/
│   └── question_bank/              # Curated Tricky (54) & Lateral (52) banks
├── engines/
│   ├── answer_validator.dart       # Numeric equivalence & normalized text matching
│   ├── difficulty_manager.dart     # Endless & category difficulty scaling + rotation
│   ├── hint_manager.dart           # 5-hints/day allowance & midnight reset logic
│   ├── math_puzzle_engine.dart     # Deterministic multi-strategy math & grid generator
│   ├── question_manager.dart       # Central retrieval & duplicate avoidance
│   ├── sequence_puzzle_engine.dart # Numeric & visual geometric sequence engine
│   ├── visual_interaction_engine.dart # Selection, reorder & drag-target validation
│   ├── visual_puzzle_engine.dart   # Visual/interaction integrity validation & fallback
│   └── visual_question_renderer.dart # Maps VisualSpec to CustomPainter
├── models/                         # Question, VisualSpec, VisualElement, InteractionSpec,
│                                   # PlayerProgress, DailyChallenge, Achievement
├── painters/                       # Procedural Canvas painters & drawing primitives
│   ├── diagram_painter.dart
│   ├── drawing_primitives.dart
│   ├── grid_painter.dart
│   ├── object_painter.dart
│   ├── sequence_painter.dart
│   └── shape_painter.dart
├── widgets/
│   ├── interactive_puzzle_view.dart # Touch selection, reordering & drag-target UI
│   └── visual_puzzle_view.dart     # Responsive RepaintBoundary illustration container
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

## Build Instructions

Prerequisites: Flutter SDK (`>=3.50`) and Android SDK configured (`flutter doctor` passing).

```bash
# Install dependencies
flutter pub get

# Run static analysis and automated tests
flutter analyze
flutter test

# Build release APK (universal or split-per-ABI)
flutter build apk --release
flutter build apk --release --split-per-abi
```

The compiled release APKs are generated in:

`build/app/outputs/flutter-apk/`

---

## Installation Instructions

1. Download the latest APK (`app-release.apk` or architecture-specific `app-arm64-v8a-release.apk`) from the [GitHub Releases](https://github.com/thottadijaswanth/BrainTwist/releases) page.
2. Transfer the APK to your Android device or install via ADB:
   ```bash
   adb install build/app/outputs/flutter-apk/app-release.apk
   ```
3. Enable **Install unknown apps** if prompted when sideloading directly on Android.

---

## Changelog

### v1.1.0 — Visual Puzzle Update
- Added procedural `Canvas` / `CustomPainter` visual puzzle engine (`VisualPuzzleEngine`, `VisualQuestionRenderer`, 6 reusable painter modules).
- Added dynamic mathematical diagrams (3×3 missing-number grids, geometric grids, symbol equations, balance scales, number-machine flows).
- Added visual number-sequence diagrams and visual geometric shape sequences (cycles, rotations, polygon progressions).
- Added selective scene and object illustrations for Tricky Questions and Lateral Thinking riddles.
- Added interactive trick and logic puzzles (`selectOne`, `selectMultiple`, `reorderSequence`, `placeIntoTargets`) with drag-and-drop and tap support.
- Preserved all existing player progress, 5-hints/day limits, daily challenges, achievements, and offline operation.

### v1.0.0 — Initial Release
- Initial offline Android release with four puzzle categories, endless level progression, daily challenges, 5 daily hints, achievements, and statistics.

---

## Release Information

- **Current Version:** `1.1.0` (`1.1.0+2`)
- **Release Tag:** `v1.1.0`
- **APK Target:** Android (`< 50 MB`)
