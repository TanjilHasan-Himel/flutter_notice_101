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

## AI Usage Log (Prompts, Discussions & My Decisions)

**Notice 101** bananor somoy ami AI coding assistant ke blind "code likhe dao" type prompt dei nai—age nije brief ta break down korechi, trade-off niye discussion o counter-question korechi, decision nije lock korechi, ar tarpor AI er generate kora code/UI real phone e test kore review korechi. Niche chronological Banglish log dewa holo (original working prompt gula readable o typo-free kore sajano; mirrored in [AI_PROMPTS.md](AI_PROMPTS.md)).

### Step 1 — Brief Breakdown & Planning First (No Code Yet)
> **Ami ja bolsi:** "Age code e hat diba na—attached 4-page `Notice 101` PDF brief ta pore shob core/bonus requirement ar wireframe state alada kore breakdown koro, ar amar local Flutter/Dart setup ta check kore amra age kotha boli."

- **Amar Discussion & Counter-Question:** Shuru tei ekta jinish clear korte chaisilam—brief e kichu jinish open chhilo (mock delay 5s naki fast korbo, 5 ta starter JSON item-i rakhbo naki barabo, error simulation random hobe naki manual switch). Tai jump kore coding na kore age ambiguity gula list korlam.
- **Amar Decision:** Code generation er age full plan ar state map finalized thakbe; random error na diye deterministic debug switch rakha better hobe jate demo o QA bar bar repeat kora jay.
- **AI er Kaj:** Requirement checklist ar environment audit kore dilo; ami brief er sathe milai dekhe nilam kono state miss jay nai to.

---

### Step 2 — Architecture, Starter Data & Guideline Check
> **Ami ja bolsi:** "Amader GitHub remote `flutter_notice_101`, `GET /notices` e 5s delay confirm, starter 5-notice JSON ar wireframe screenshot dilam. Eigula thik ache kina ar clean architecture boundary brief er sathe match kore kina double-check koro."

- **Amar Discussion & Counter-Question:** PDF theke copy kora JSON er Bangla Unicode character gula kichu jaygay bhenge jacchilo—ami ask korlam ogula clean kore 12 ta notice banale UI o filter test korte bhalo hobe kina, ar `presentation` layer jeno kono bhabei `data` import na kore seta enforce korbo kivabe.
- **Amar Decision:** Strict feature-first clean architecture (`domain` / `data` / `presentation`) lock korlam (`NoticesRepository` contract `domain/` e thakbe). Starter 5 ta notice ke 12 ta bilingual (EN/BN) notice e expand korar decision nilam ar broken Bangla Unicode repair kora confirm korlam.
- **AI er Kaj:** Architecture rule ar Unicode fix suggest korlo; ami data structure ar guideline gula review kore next step e gelam.

---

### Step 3 — Incremental Workflow & Edge-Case Talk
> **Ami ja bolsi:** "Production file generate korar age ekta small step-by-step commit plan niye kotha boli. Kothay kothay edge case e app bhangte pare age list koro."

- **Amar Discussion & Counter-Question:** Ami age discussion korlam: student jodi ekta notice e double-tap kore tahole duplicate API call jabe naki? Ar jodi starter-read notice ke swipe kore unread banay, app restart er por seta ki read e fire jabe? Header e language, theme, debug switch sob rakhle wireframe nosto hobe kina?
- **Amar Decision:** Ekta boro dump commit na diye small, reviewable commit sequence e kaj korbo—core flow age, bonus o polish pore. Double-tap guard, read/unread override persistence, ar minimal header niye coding er agei clear line tanlam.
- **AI er Kaj:** Edge-case checklist ar commit breakdown draft korlo; ami trade-off gula check kore final direction dilam.

---

### Step 4 — Stress-Testing the Plan & Locking UX Scope (`/plan`, `/grill-me`, TDD)
> **Ami ja bolsi:** "Ebar ekta TDD implementation plan banao, kintu coding er age amake question kore sob UX o architecture decision lock koro—tarpor `implementation_plan.md` review korbo."

- **Amar Discussion & Counter-Question:** Ami counter-question korlam offline mock `attachment_url` er jonno `url_launcher` ba PDF viewer add korar asolei dorkar ache kina (karon link gula mock/offline), ar random error chara `IoNetworkChecker` er sathe debug switches kivabe eksathe kaj korbe.
- **Amar Decision (Ami ja lock korlam):**
  1. **Sob 3 ta bonus feature-i rakhbo:** Category filter chips (`Exams`, `Classes`, `General`), swipe-to-toggle read/unread (`UNDO` snackbar shoho), ar expanded notice e attachment chip.
  2. **Header clean rakhbo:** Wireframe thik rakhte `EN`/`বাংলা`, Light/Dark theme, ar 1-shot debug toggles (`Fail next load once`, `Fail next save once`, `Simulate empty response once`) ekta overflow menu (`⋮`) te rakhbo.
  3. **Extra plugin cut:** Native browser/PDF package bad diye offline in-app preview + copy-link bottom sheet use korbo—kom dependency, reliable offline behavior.
  4. **Real + Debug error mix:** Actual internet off (`IoNetworkChecker`) ar deterministic 1-shot debug trigger duitai thakbe.
- **AI er Kaj:** Plan doc (`implementation_plan.md`) sajai dilo; ami puro plan ta pore approval (`Proceed`) dilam.

---

### Step 5 — Core Build, Layer Check & Riverpod 3 Auto-Retry Catch
> **Ami ja bolsi:** "Plan approved. `NoticeMockInterceptor`, `NoticesRepositoryImpl`, Freezed models (`build.yaml` `field_rename: snake`), `inFlightIds`/`isMarkingAll` guard, ar rollback `RETRY` snackbar build koro. Raw error string UI te dekhaba na, ar fail hole error screen stable thakbe."

- **Amar Discussion & Counter-Question:** Build korar por খেয়াল korlam error state o API mapping e duita critical jinish thik ache kina: Riverpod 3 default vabe failed `AsyncNotifier.build()` ke ~200ms por auto-retry kore—tahole user `Retry` chapar agei error screen gayeb hoye jabe! Ar `SharedPreferences` e shudhu read ID list rakhle unread-toggle restart e hariye jabe.
- **Amar Decision:** Error screen stable rakhte `retry: _noAutoRetry` disable kora lock korlam, ar `{id: bool}` override map use korlam jate read o unread dui change-i restart er por thake. Also `build.yaml` e `field_rename: snake` set kore `@JsonKey` lint warning / `// ignore` charai clean rakhar side nilam.
- **AI er Kaj vs. Amar Verify:** AI code, Freezed generation, ar test boilerplate likhlo; ami `presentation/` layer boundary (`data/` import zero), `dart format`, `flutter analyze` (0 issues), ar unit/widget test output check kore commit korlam.

---

### Step 6 — Real-Device Bangla QA & Overflow Fix
> **Ami ja bolsi:** "Asol Android phone (`SM M315F`) e Bangla (`bn`) switch kore test korlam—boro Bengali label er karone debug bottom sheet ar overflow popup menu te text overflow/clip hocche. Responsive constraint fix koro jate EN/BN ar Light/Dark konotatei bhenge na jay, kintu main feed layout change hobe na."

- **Amar Part (QA & Review):** Emulator e na, sorasori physical phone e Bangla language + Light/Dark mode + bottom sheets chalai ei clipping bug ta nije dhorlam ar fix korar por abar phone e re-test kore verify korlam.
- **AI er Kaj:** Constraint ar text-wrapping patch dilo; ami visual result device e check kore merge korlam.

---

### Step 7 — Filter Chip UX Experiment vs. Wireframe (My Call)
> **Ami ja bolsi:** "`Unread` chip er pashe category filter gula compact icon-only pill baniye dekhi (tap korle label expand hobe). Tarpor wireframe er sathe compare kore jeita fast scan kora jay seta final rakhbo."

- **Amar Discussion & Experiment:** Ami age compact icon-only pills try kore dekhlam space bache kina. Kintu phone e use kore compare korar por mone holo extra tap korle students der notice filter korte ek step bere jay, ar wireframe er satheo always-visible label gulai beshi clear lage.
- **Amar Decision:** Icon-only experiment ta drop kore abar labeled `Wrap` filter chips (`All`, `Unread`, `Exams`, `Classes`, `General`) restore korlam ar widget test gula oi onujayi update koralam.
- **AI er Kaj:** Dui layout-i implement kore dilo; final UX choice ami compare kore nilam.

---

### Step 8 — Real-Device Demo Capture & Final Audit
> **Ami ja bolsi:** "Phone e 9 ta state er screenshot ar 30-second video record kore `app_demo/` e rakhlam. Ebar `README.md` te demo table, video link, architecture notes, ar synced prompt log update koro. Commit er age format, analyze, ar test sob pass ache kina verify koro."

- **Amar Part (Verification & Delivery):** Nije phone e 9 ta UI state (5s loading skeleton, light EN feed, expanded card, all-read, Bangla dark mode, debug menu, rollback snackbar, empty, error) ar screen recording capure korlam; `README.md` / `AI_PROMPTS.md` er link ar text review korlam, ar `dart format --output=none --set-exit-if-changed .`, `flutter analyze`, o `flutter test` pass verify kore GitHub e push korlam. readable inside `README.md`.
