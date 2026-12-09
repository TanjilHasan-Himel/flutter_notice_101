# AI Usage Log (Prompts & Engineering Decisions)

Below is the chronological log of prompts used while planning, building, testing, and refining **Notice 101** with an AI coding assistant, along with design decisions and verification notes at each stage:

---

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
