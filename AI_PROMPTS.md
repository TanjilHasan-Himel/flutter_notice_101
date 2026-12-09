# AI Usage Log (Prompts)

This file logs the prompts used while planning, clarifying, and building **Notice 101** with an AI coding assistant.

---

### Prompt 1 — Initial Brief & Planning Request
> *(Attached `Notice 101` 4-page PDF brief)*  
> "agee amar plan kori , kotha boli sob jani , then amar kaj kori ???"

**Outcome:** Reviewed the workspace environment (Flutter 3.38.7, Dart 3.10.7, Git 2.53.0), broke down the PDF requirements and wireframes, and surfaced ambiguities (5s vs 0.5s delay, 5 starter items vs 12 notices, error trigger mechanism, bonus features).

---

### Prompt 2 — Delay, Starter JSON, & Repository Details
> *(Provided GitHub remote `flutter_notice_101`, confirmed 5s load delay, pasted starter 5-notice JSON, and attached wireframe screenshots)*  
> "egula ki thik ?? and taile to amake code likhe te hobe? abar promt o diye dite hobe taile to khet prnm diye te parbo na ???"

**Outcome:** Validated the architecture (`domain`/`data`/`presentation`), clarified clean Unicode Bangla fixes and expanding to 12 notices, and confirmed the AI assistant writes the code, tests, docs, and prompt log while the developer reviews and records device demos.

---

### Prompt 3 — Step-by-Step Discussion Request
> "taile ekjon ki kora hjaay age talk"

**Outcome:** Aligned on a 4-commit incremental build plan and opened structured design-tree clarification questions.

---

### Prompt 4 — Structured Planning & Interview Mode
> "ok bismillah /compact /plan /grill-me /using-agent-skills /ui-ux-pro-max /ui-styling /test-driven-development ... /ponytail"

**Outcome:** Created `implementation_plan.md` and resolved open design decisions one by one:
1. **Bonus features:** Included all 3 (Category filter chips, Swipe read/unread with undo, Attachment chip).
2. **Header controls:** Single overflow menu (`⋮`) in AppBar for Language (`EN`/`বাংলা`), Light/Dark theme, and Debug controls.
3. **Attachment tap behavior:** In-app preview & copy-link bottom sheet (no extra native dependency, works offline).
4. **Error triggers:** Combined real offline check (`IoNetworkChecker`) with deterministic Debug fail-once switches.
5. **Target device:** Confirmed Android phone/emulator availability for screenshots and 30-second screen recording.

---

### Prompt 5 — Plan Approval & Execution
> Approved `implementation_plan.md` (`Proceed`)

**Outcome:** Executed the 4-commit implementation with TDD:
1. Scaffolded `notice_101`, theme tokens, `en.json`/`bn.json`, `go_router`, and 12-notice `assets/mock/notices.json`.
2. Implemented `domain/` Freezed models + `data/` `NoticeMockInterceptor` + `SharedPreferences` persistence + data unit tests.
3. Implemented `NoticesController` (optimistic updates, double-tap protection, rollback, swipe undo) + `NoticesScreen` + widgets + controller & widget tests.
4. Verified `dart format`, `flutter analyze` (0 issues), `flutter test` (21/21 passing), and wrote `README.md` + `AI_PROMPTS.md`.
