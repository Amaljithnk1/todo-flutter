# Task Management App

A Flutter task management app built for the Flodo AI take-home assignment.

---

## Track & Stretch Goal

- **Track B — Mobile Specialist**
- **Stretch Goal — Debounced Autocomplete Search with highlight**

---

## Setup Instructions

### Prerequisites

- Flutter SDK `>=3.0.0`
- Dart SDK `>=3.0.0`
- A connected device or emulator (Android, iOS, or Web)

### Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/Amaljithnk1/todo-flutter.git
   cd task_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

   For a specific platform:
   ```bash
   flutter run -d chrome      # Web
   flutter run -d android     # Android
   flutter run -d ios         # iOS
   ```

### Dependencies used

| Package | Purpose |
|---|---|
| `sqflite` | Local SQLite database (mobile) |
| `shared_preferences` | Draft persistence + web storage fallback |
| `google_fonts` | Nunito font family |
| `flutter_animate` | Animations and transitions |
| `intl` | Date formatting |
| `uuid` | Unique task ID generation |
| `path` | Database path resolution |

---

## Features Implemented

### Core

- **Task model** with Title, Description, Due Date, Status, and optional Blocked By field
- **Main list view** with visual distinction for blocked tasks (greyed out card, lock badge)
- **Task creation and editing** via a bottom-sheet style screen
- **CRUD** — create, read, update, delete tasks
- **Draft persistence** — if you leave the creation or edit screen mid-way, your typed content is restored when you return, using SharedPreferences namespaced per task
- **Search** — debounced text search (300ms) filtering by title
- **Filter** — status filter chips (All, To-Do, In Progress, Done)
- **2-second simulated delay** on all creates and updates, with a loading indicator and the save button disabled during the delay to prevent double-submission

### Stretch Goal — Debounced Autocomplete Search with Highlight

Search input is debounced at 300ms. Matching substrings within task titles are highlighted inline using `Text.rich` with `TextSpan`, preserving existing styles like strikethrough on completed tasks.

### UI Details

- Custom mascot with three mood states: welcome, worried (when tasks are blocked), and celebrate (when a task is marked done)
- Confetti burst and sparkle overlay on task completion
- Speech bubble with a context-aware message
- Progress bar showing completed vs total tasks
- Slide-up page transition to the form screen
- Animated FAB entry
- Welcome screen shown once on first launch

---

## Technical Decisions

**Draft persistence scoped by task ID** — drafts for new tasks are stored under the key `draft_new_*` and drafts for edits are stored under `draft_<taskId>_*`. This means editing two different tasks won't clobber each other's drafts, and the new-task form always restores independently.

**Web/mobile storage split** — `sqflite` doesn't run on Flutter Web, so `DatabaseHelper` detects `kIsWeb` and falls back to JSON stored in `SharedPreferences`. The public API (`getAllTasks`, `createTask`, `updateTask`, `deleteTask`) is identical in both paths, so the rest of the app doesn't need to know.

**Status update debounce on cards** — tapping the status chip on a card adds the task ID to `_statusUpdatingIds`. While it's in that set, further taps are ignored and the chip shows a spinner. This prevents double-updates during the 2-second delay.

---

## AI Usage

Claude and ChatGPT were used during development for basic code generation and boilerplate. All prompts were straightforward — things like generating widget skeletons, looking up Flutter API usage, and getting started with specific packages. Architecture decisions, UI design, and feature logic were done manually.