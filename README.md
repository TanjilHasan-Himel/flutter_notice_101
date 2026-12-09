# Notice 101

A single-screen student notice board built with Flutter and Dart 3. Unread notices stand out clearly without relying on color alone, tapping a notice expands it in place and marks it read optimistically, and failed saves roll back gracefully with a `RETRY` snackbar.

## Features Implemented

### Core
- **Single-screen notice board** with `All` and `Unread` (live badge count) filter pills and `Mark all read`.
- **Expand-in-place cards** (`AnimatedCrossFade`) with no separate detail screen.
- **Accessible unread indicators:** bold title, indicator dot, `"New"` badge, tinted icon tile, and high-contrast border/surface vs. faded read cards.
- **Optimistic updates & double-tap protection:** immediate UI feedback with `inFlightIds` and `isMarkingAll` guards against duplicate requests.
- **Graceful rollback:** failed saves restore the prior read status and show `"Couldn't mark as read"` with a `RETRY` action (no raw error strings).
- **All required states:**
  - **Loading:** 5-card animated skeleton (`5s` simulated `GET /notices` latency).
  - **Empty:** `"No notices yet"` (global empty) and `"You're all caught up"` (when `Unread` filter has zero unread items).
  - **Error:** `"Couldn't load notices"` with `Retry` button (triggered by offline network check or debug toggle).
- **Pull-to-refresh** via `RefreshIndicator` across list, empty, and error states.
- **Mock API + persistence:** `Dio` `NoticeMockInterceptor` serving 12 English & Bangla notices from `assets/mock/notices.json`, keeping read flags in memory and persisting overrides in `SharedPreferences` across app restarts.
- **Localization & theming:** English (`en`) and Bangla (`bn`) via `easy_localization` (zero hard-coded UI strings), plus Light & Dark themes using `#0891B2`, `#E6F6FA`, `#0F2530`, and `#E5484D`.

### Bonus Features
- **Category filter chips:** `Exams`, `Classes`, and `General`.
- **Swipe to mark read/unread with undo:** horizontal swipe (`Dismissible` with `confirmDismiss` returning `false`) plus `UNDO` snackbar.
- **Attachment chip:** notices with `attachment_url` show an attachment chip inside the expanded body that opens an offline preview and copy-link bottom sheet.

## Screenshots & Demo

- **30-second screen recording:** [Watch demo video (`Screen Recording 2026-12-09 215622.mp4`)](app_demo/Screen%20Recording%202026-12-09%20215622.mp4)

| Loading Skeleton (5s) | Feed (Light · EN) | Expanded In Place |
| :---: | :---: | :---: |
| ![Loading skeleton](app_demo/01_loading_skeleton.jpeg) | ![Feed light English](app_demo/02_feed_light_en.jpeg) | ![Notice expanded in place](app_demo/03_notice_expanded_in_place.jpeg) |

| All Read (`You're all caught up`) | Bangla + Dark Mode | Debug Controls |
| :---: | :---: | :---: |
| ![All read state](app_demo/04_all_read.jpeg) | ![Bangla dark mode](app_demo/05_bangla_dark_mode.jpeg) | ![Debug controls](app_demo/06_debug_controls.jpeg) |

| Save Failed (Rollback + Retry) | Empty State | Error State |
| :---: | :---: | :---: |
| ![Save failed rollback](app_demo/07_save_failed_rollback.jpeg) | ![Empty state](app_demo/08_empty_state.jpeg) | ![Error state](app_demo/09_error_state.jpeg) |

## Architecture

Feature-first clean architecture under `lib/features/notices/`:

- `domain/` — `Notice`, `NoticesResponse` (Freezed), `NoticeFilter`, `NoticeFailure`, `NoticeDebugStore`, and `NoticesRepository` contract (plus `noticesRepositoryProvider`).
- `data/` — `NoticeMockInterceptor` (Dio), `IoNetworkChecker`, and `NoticesRepositoryImpl`.
- `presentation/` — `NoticesController` (Riverpod `AsyncNotifier`), `NoticesScreen`, and widgets (`NoticeCard`, `NoticesSkeletonList`, `NoticesEmptyView`, `NoticesErrorView`, `AttachmentPreviewSheet`, `DebugOptionsSheet`).

**Dependency rule:** `presentation` imports only `domain` and `core`. Screens never import `data`.

## How to Run

```bash
flutter pub get
dart run build_runner build
flutter run
```

### Verification Commands

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

### Testing States & Rollback in the App
Open the overflow menu (`⋮`) in the top-right corner to switch **Language (EN / বাংলা)**, **Light / Dark theme**, or open **Debug options**:
- **Fail next load once:** triggers the Error state on the next load/refresh.
- **Fail next save once:** triggers optimistic rollback + `"Couldn't mark as read"` `RETRY` snackbar on the next tap/swipe/mark-all.
- **Simulate empty response once:** triggers `"No notices yet"` on the next load/refresh.
- **Reset read state:** clears `SharedPreferences` overrides and restores the starter flags.
- Turning off device internet also triggers the offline error state via `IoNetworkChecker`.

## Key Decisions

1. **Disabling Riverpod 3 automatic retry (`_noAutoRetry`):** Riverpod 3 retries failed `AsyncNotifier.build()` calls automatically after 200ms by default. Passing `retry: _noAutoRetry` ensures the Error screen remains visible until the user taps **Retry**.
2. **Read override map in `SharedPreferences`:** Storing `{id: bool}` overrides instead of only read IDs preserves both newly read notices and starter-read notices swiped back to unread across restarts.
3. **`build.yaml` `field_rename: snake`:** Maps JSON `snake_case` keys to Dart `camelCase` Freezed fields cleanly without `@JsonKey` parameter lint warnings or `// ignore` suppressions.
4. **Overflow menu (`⋮`) & offline attachment sheet:** Keeps the header faithful to the wireframe (`Notices` + `Mark all read`) and lets attachment links work reliably offline without extra native plugin setup.

## What Was Cut / Kept Minimal

- External browser launching (`url_launcher`) and PDF viewer packages were omitted since all notice links are offline mock URLs; replaced with an in-app preview and clipboard copy sheet.
- No separate detail screen or deep-link routes beyond `/` (`go_router`), per the single-screen brief.

## What I Would Do With More Time

- Add keyword search across English/Bangla titles and bodies.
- Add golden screenshot tests across Light/Dark and EN/BN locales.
- Add pagination / `server_time` delta sync and local scheduled reminders for upcoming exams.

## AI Usage Log (Prompts & Engineering Decisions)

Below is the chronological log of prompts used while planning, building, testing, and refining **Notice 101** with an AI coding assistant, along with design decisions and verification notes at each stage (also mirrored in [AI_PROMPTS.md](AI_PROMPTS.md)):

### Prompt 1 — Brief Breakdown & Planning Before Coding
> *(Attached the `Notice 101` 4-page PDF brief)*  
> "agee amar plan kori , kotha boli sob jani , then amar kaj kori ???"

- **Intent & Review:** Audited the local Flutter/Dart environment, broke down every requirement and wireframe state from the brief, and surfaced ambiguities upfront (5s vs. 0.5s mock API latency, expanding the 5 starter JSON items to 12 bilingual notices, and using deterministic debug triggers instead of random errors).

---

### Prompt 2 — Architecture & Starter Dataset Validation
> *(Provided GitHub remote `flutter_notice_101`, confirmed 5s load delay, pasted starter 5-notice JSON, and attached wireframe screenshots)*  
> "egula ki thik ?? ar brief onujayi ki AI diye code likhiye shudhu prompt log diye dilei cholbe, naki amake nije sob code likhte hobe?"

- **Intent & Review:** Validated the strict feature-first clean architecture (`domain` / `data` / `presentation` where screens never import the data layer), fixed broken Unicode Bangla characters from the PDF starter snippet, and confirmed expanding the mock dataset to 12 English/Bangla notices with full unit and widget test coverage.

---

### Prompt 3 — Step-by-Step Milestone Alignment
> "taile ekjon ki kora hjaay age talk"

- **Intent & Review:** Aligned on an incremental multi-commit workflow and walked through open UX and technical questions before generating production files.

---

### Prompt 4 — Structured TDD Plan & UX Decisions
> "ok bismillah /compact /plan /grill-me /test-driven-development"

- **Key Decisions Locked In:**
  1. **All 3 Bonus Features:** Included category filter chips (`Exams`, `Classes`, `General`), horizontal swipe-to-toggle read/unread with an `UNDO` snackbar, and an attachment chip inside expanded notices.
  2. **Clean AppBar:** Grouped Language (`EN`/`বাংলা`), Light/Dark theme toggle, and Debug switches into a single overflow menu (`⋮`) to keep the header faithful to the wireframe.
  3. **Offline Attachment Preview:** Built an in-app preview & copy-link bottom sheet so attachment links work reliably offline without extra native dependencies.
  4. **Deterministic Debug Triggers:** Combined real offline detection (`IoNetworkChecker`) with single-shot Debug switches (`Fail next load once`, `Fail next save once`, `Simulate empty response once`).

---

### Prompt 5 — Plan Approval, Riverpod 3 Retry Fix & Core Build
> Approved `implementation_plan.md` (`Proceed`) and verified initial tests

- **Verification Notes:**
  - Confirmed `presentation/` has zero imports from `data/`.
  - Verified Riverpod 3's default auto-retry was disabled (`_noAutoRetry`) so the Error screen stays visible until the user taps `Retry`.
  - Ran `dart format`, `flutter analyze` (0 issues), and unit/widget tests across mock interceptor, controller rollback, and UI states.

---

### Prompt 6 — Fixing Localized Bangla Overflow on Real Device
> *(Tested Bangla locale & bottom sheets on Android device)*  
> "Bangla language switch korle debug sheet ar popup menu te text overflow hocche, egula responsive kore fix koro"

- **Why This Was Needed:** While testing the Bangla (`bn`) locale on a real phone screen width, longer Bengali labels caused minor text clipping in the debug bottom sheet and overflow menu. Verified the responsive fix across both `EN` and `বাংলা` in Light and Dark themes.

---

### Prompt 7 — Experimenting with Category Filter Chips & Restoring Wireframe Layout
> "Unread chip er pashe category filter gula compact icon hishebe try kore dekhi, tarpor wireframe er sathe compare kore best layout ta rakhbo"

- **UX Decision:** Tested collapsible icon-only category pills that expanded on tap, then compared directly against the brief's wireframe. Because visible labels (`All`, `Unread`, `Exams`, `Classes`, `General`) inside a `Wrap` layout are faster to scan without extra taps, restored the labeled `Wrap` filter chips and updated widget tests to match.

---

### Prompt 8 — Device Demo Capture & Final README Documentation
> "sob state (loading 5s, empty, error, rollback, bangla dark mode) phone e record korechi, ebar README te demo section ar final prompt log update koro"

- **Final Verification:** Recorded all 9 UI states and a screen walkthrough video on a physical Android phone (`app_demo/`), verified formatting, static analysis, and all tests pass cleanly, and ensured the full prompt log is directly readable inside `README.md`.
