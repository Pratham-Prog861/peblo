# Peblo AI Story Buddy & Quiz

A production-quality, high-performance Flutter mobile application internship challenge built for **Peblo**, an AI-powered edutainment platform for children. This app provides an interactive, kid-friendly storytelling experience featuring an animated robot buddy, Text-to-Speech (TTS) narration with real-time highlighting, a dynamic data-driven quiz, and delightful success animations.

---

## Table of Contents

1. [Tech Stack & Architecture](#tech-stack--architecture)
2. [Audio State Management Flow](#audio-state-management-flow)
3. [Quiz Reveal & Dynamic Rendering](#quiz-reveal--dynamic-rendering)
4. [Caching & Error Handling](#caching--error-handling)
5. [Performance & Offline Capabilities](#performance--offline-capabilities)
6. [Project Structure](#project-structure)
7. [Getting Started](#getting-started)
8. [AI Usage Disclosure](#ai-usage-disclosure)

---

## Tech Stack & Architecture

### Tech Stack Decisions

- **Flutter:** Selected for its single-codebase efficiency, allowing us to target Android (primary) and iOS with native performance. Its rich declarative UI framework and custom painting support enable smooth 60fps animations.
- **Riverpod (v2.x):** Chosen for state management due to its compile-time safety, testability, and strict unidirectional data flow. It avoids the context-related pitfalls of Provider and allows clean isolation of logic from UI.
- **flutter_tts:** Handles offline-capable Text-to-Speech synthesis with adjustable pitch and speech rate.
- **flutter_animate:** Enables lightweight, declarative micro-animations without the overhead of heavy animation controllers.
- **confetti:** Provides celebratory particle bursts upon successful completion of the quiz.
- **vibration:** Offers immediate tactile feedback (haptics) on incorrect quiz attempts.
- **lottie:** Renders high-quality, lightweight vector animations for our AI buddy character.

### Clean Feature-First Architecture

The project is organized using a **feature-first** structure, separating concerns cleanly into modular features and core utilities.

```text
lib/
├── core/
│   ├── constants/       # App colors, strings, Lottie URLs
│   ├── models/          # JSON decoders (QuizModel, StoryModel)
│   ├── services/         # Storage (SharedPreferences) and TTS engines
│   └── utils/           # Shared helper functions
│
├── features/
│   ├── buddy/           # AI Buddy states (idle, reading, happy, etc.)
│   ├── quiz/            # Quiz selection, validation, haptics, and reset logic
│   └── story/           # TTS coordination, word progress, and audio states
│
├── widgets/             # Reusable, modular presentation components
└── main.dart            # Dependency injection and app entry point
```

---

## Audio State Management Flow

We implement the exact state machine defined in the requirements using a Riverpod `StateNotifier`.

### Audio States

```dart
enum AudioState {
  idle,
  preparing,
  playing,
  completed,
  error
}
```

### Flow Lifecycle

1. **Idle:** The initial app state. The AI Buddy is `BuddyState.idle`. Clicking the *Read Me A Story* button triggers the flow.
2. **Preparing:** The state changes to `preparing`. The AI Buddy updates to `thinking`. In the background, `TtsService` configures the native engine and prepares text audio.
3. **Playing:** Once the audio engine begins outputting sound, the state shifts to `playing`. The buddy starts `reading` (a dynamic custom mouth animation activates).
   * **Real-time Word Highlighting:** The `TtsService` fires a progress callback. The starting and ending character offsets are updated in `StoryState`, causing the `StoryCard` to repaint the text with a highlighted background for the active word.
4. **Completed:** When narration finishes, state changes to `completed`. The buddy updates to `happy`. The *Quiz Section* is revealed automatically, and the learning progress indicator updates.
5. **Error:** If TTS initialization or speaking fails, state transitions to `error` and buddy state to `sad`. A child-friendly warning shows up with a **Retry** action button.

---

## Quiz Reveal & Dynamic Rendering

### Quiz Reveal Transition

When `AudioState` enters `completed`, the `quizStateProvider` updates `isVisible` to `true`. The `QuizSection` detects this change and renders itself with a combined **Fade In** and **Slide Up** transition using `flutter_animate`, creating a smooth, organic feel.

### Data-Driven Quiz Rendering

The quiz is completely dynamic and loaded from JSON:

```json
{
  "question": "What colour was Pip the Robot's lost gear?",
  "options": ["Red", "Green", "Blue", "Yellow"],
  "answer": "Blue"
}
```

Options are rendered dynamically using a `ListView.builder` inside a SingleChildScrollView context. The layout determines the layout parameters programmatically, meaning the quiz naturally supports **3, 4, or 5 options** without any hardcoded dimensions or spacing edits.

---

## Caching & Error Handling

### Caching Strategy (SharedPreferences)

The story text and quiz configuration are persisted locally inside the device's key-value storage (`SharedPreferences`).

- On startup, the app queries local storage. If no values exist, it falls back to the default story and quiz configs.
- **Content Manager:** An integrated settings editor button in the toolbar allows reviewers to live-edit the story text and quiz JSON. The edits are verified, parsed, and cached instantly.
- *Future Enhancement:* Remote audio files (if migrating from TTS to professional voiceovers) could later be cached using the `flutter_cache_manager` package to store MP3s locally.

### Children-First Error Handling

- Native TTS errors are caught in try/catch blocks. Instead of throwing raw system exceptions, they transition to `AudioState.error`.
- The UI displays a friendly, narrative-aligned message: *"Pip couldn't read the story right now."*
- A prominent **Try Again** button resets the state and triggers a retry of the narration flow.
- If JSON parsing fails (e.g., if a reviewer enters invalid JSON in the Content Manager), a friendly toast error is presented, preventing app crashes.

---

## Performance & Offline Capabilities

### Performance Optimizations (60fps Target)

Designed specifically to run smoothly on low-to-mid-range Android devices (~3GB RAM):

1. **Granular Rebuilds:** We use Riverpod selectors `ref.watch(provider.select(...))` to ensure widgets only rebuild when their specific slice of data changes (e.g. only repainting the progress indicator when the step changes).
2. **Const Constructors:** Maximized the use of `const` builders to cache widget sub-trees and minimize element garbage collection.
3. **Optimized List Rendering:** Using `ListView.builder` for the quiz options ensures viewport-only layout allocations.
4. **Lottie Optimizations:** Configured Lottie with `FrameRate.max` (matching device refresh rate up to 60fps) and set up hardware acceleration tags in `AndroidManifest.xml`.

### Offline Stability & Custom-Painted Fallbacks

Lottie network requests can fail in poor connectivity environments or offline emulators. To guarantee the app remains functional and visually premium under all circumstances:

- We implemented a complete **FallbackRobotWidget** inside the `BuddyWidget`.
- If `Lottie.network` encounters a loading error or timeout, the app seamlessly replaces the animation with a beautiful, vector-drawn robot face using a `CustomPainter` and `flutter_animate`.
- The fallback robot has full expression mapping for all states: blinking eyes, pulsating glowing antenna, and animated mouth movement during speech.

---

## Getting Started

### Prerequisites

- Flutter SDK: `^3.10.3` (or higher)
- Dart SDK: `^3.0.0` (or higher)
- Android SDK configured with a connected device/emulator

### Installation

1. Clone the project or open the folder in your terminal.
2. Fetch dependencies:

   ```bash
   flutter pub get
   ```

3. Run unit tests to verify JSON decoding and models:

   ```bash
   flutter test
   ```
   
4. Run the application:

   ```bash
   flutter run
   ```

---

## AI Usage Disclosure

This application was engineered with the assistance of **Antigravity**, a Google DeepMind agentic AI coding assistant. The architecture, custom painting calculations, and state integration routines were planned, implemented, and verified programmatically.
