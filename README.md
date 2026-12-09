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

## AI Usage Log

All prompts used during planning and implementation are documented chronologically in [AI_PROMPTS.md](AI_PROMPTS.md).
