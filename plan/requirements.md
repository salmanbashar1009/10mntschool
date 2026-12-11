# Requirements Specification — Notice 101

## 1. Overview
**Notice 101** is a single-screen student notice board application built with Flutter. Students can view bilingual (English and Bangla) school notices, filter notices, expand notices in place to read full content, and have read states persist locally and across mock API calls with optimistic updates and deterministic rollback on failure.

---

## 2. Functional Requirements

### Notice Listing & Filtering
- **FR-001 — Fetch Notices via Repository & Mock API**: The app shall fetch notices through a domain repository backed by a mock API (Dio mock adapter or fake API) reading from local JSON (`assets/data/notices.json`).
  - *Acceptance Criteria*: On launch or refresh, notices are loaded through `NoticeRepository` -> `NoticeRemoteDataSource` -> `MockNoticeApi` without direct UI-to-data imports.
- **FR-002 — Bilingual Mock Dataset (12 Notices)**: The mock dataset shall contain 12 fictional notices in English and Bangla (`id`, `category`, `title_en`, `title_bn`, `body_en`, `body_bn`, `published_at`, `is_read`), using the 5 assessment starter notices as the source of truth plus 7 additional fictional notices across `classes`, `exams`, and `general` categories, with a mix of read and unread items.
  - *Acceptance Criteria*: `assets/data/notices.json` contains 12 valid notice entries with all required fields and no real student data or API keys.
- **FR-003 — All & Unread Filter Chips**: The UI shall display `All` and `Unread` filter chips. Selecting `Unread` displays only unread notices; selecting `All` displays all notices.
  - *Acceptance Criteria*: Tapping `Unread` filters the visible list to items where `isRead == false`; tapping `All` restores the full list.
- **FR-004 — Unread Count Badge**: The UI shall display an accurate unread count badge that updates immediately as notices are read or rolled back.
  - *Acceptance Criteria*: Unread count equals the number of notices with `isRead == false` and decrements/increments synchronously on optimistic updates and rollbacks.
- **FR-005 — Pull-to-Refresh**: Users shall be able to pull down on the notice list to refresh notices from the repository.
  - *Acceptance Criteria*: Pulling down triggers a repository reload and displays refresh feedback until the operation completes or fails.

### Notice Expansion & Optimistic Updates
- **FR-006 — In-Place Notice Expansion**: Tapping a notice card shall expand it in place to reveal the full notice body without navigating to a separate detail screen. Tapping an expanded card may collapse it.
  - *Acceptance Criteria*: No route push occurs on notice tap; the card smoothly expands to show `body` and collapses on subsequent tap.
- **FR-007 — Optimistic Mark-as-Read on Open**: Opening an unread notice shall immediately mark it as read in the UI and decrement the unread count before the mock save request completes.
  - *Acceptance Criteria*: `isRead` becomes `true` and unread count decrements on the same frame as tap, prior to API response.
- **FR-008 — Single-Notice Save Failure Rollback & Retry**: If marking a notice as read fails, the app shall roll back the notice to unread, restore the unread count, show a friendly snackbar (`Couldn't mark as read` / localized equivalent), and provide a `Retry` action that re-attempts the save.
  - *Acceptance Criteria*: On simulated save failure, notice reverts to unread, unread count increments back, snackbar appears with `Retry`, and tapping `Retry` persists the read state when the failure switch is cleared.
- **FR-009 — Duplicate Tap Protection**: Rapid repeated taps on the same notice while a save request is in flight shall not trigger duplicate API calls or corrupt state.
  - *Acceptance Criteria*: Concurrent `markAsRead` calls for the same notice ID are ignored while a request for that ID is pending.

### Mark All as Read
- **FR-010 — Optimistic Mark All as Read**: Tapping `Mark all read` shall immediately mark all unread notices as read in the UI, set unread count to 0, and send `POST /notices/read-all`.
  - *Acceptance Criteria*: All notices become read immediately; `POST /notices/read-all` is invoked once.
- **FR-011 — Mark All Read Failure Rollback & Duplicate Protection**: If `Mark all read` fails, all previously unread notices shall roll back to their prior read states, unread count shall be restored, a friendly snackbar with `Retry` shall be shown, and duplicate taps while in flight shall be ignored.
  - *Acceptance Criteria*: Failed `read-all` restores exact pre-action read flags; repeated taps while pending do not fire multiple requests.

### Local Persistence & Mock API
- **FR-012 — Local Read-State Persistence**: Notice read flags shall be persisted locally (e.g., `SharedPreferences`) outside presentation widgets and restored on app restart.
  - *Acceptance Criteria*: Marking a notice read, restarting the app/container, and reloading shows the notice as read.
- **FR-013 — Mock API Endpoints & State Consistency**: The mock API shall implement:
  - `GET /notices` -> `200 { server_time, notices: [...] }`
  - `GET /notices?filter=unread` -> `200 { server_time, notices: [...] }` (only `is_read: false`)
  - `POST /notices/{id}/read` -> `200 { id, is_read: true }`
  - `POST /notices/read-all` -> `200 { updated: <count> }`
  Read flags are kept in memory inside the mock API and synchronized with local storage.
  - *Acceptance Criteria*: All 4 endpoints return the exact JSON shapes and keep read state consistent across subsequent `GET` calls.
- **FR-014 — Deterministic Debug Failure Switch**: A debug-only switch shall allow failing the next load or next save operation exactly once (deterministic, never random).
  - *Acceptance Criteria*: Enabling fail-next-load causes the next `GET` to fail once and then auto-reset; enabling fail-next-save causes the next `POST` to fail once and then auto-reset.
- **FR-015 — Configurable 5-Second Loading Delay**: The mock GET endpoint shall support a configurable delay defaulting to 5 seconds in app runtime so the skeleton loading state is clearly verifiable.
  - *Acceptance Criteria*: App startup shows skeleton loading for ~5 seconds before rendering notices; tests can override delay via provider.

### UI States & Localization
- **FR-016 — Loading State**: Display skeleton placeholder cards during initial load (visible for the 5-second delay).
  - *Acceptance Criteria*: Skeleton cards are rendered while `AsyncLoading` / loading state is active.
- **FR-017 — Empty State**: When notice list is empty, show friendly icon, `"No notices yet"`, and `"New notices from your school show up here"`. When Unread filter has no unread items, show `"You're all caught up"`.
  - *Acceptance Criteria*: Both empty states render with localized copy and appropriate icons.
- **FR-018 — Error State**: When initial load fails, show friendly error UI (`"Couldn't load notices"`, `"Check your connection and try again."`) with a `Retry` button; never show raw exceptions.
  - *Acceptance Criteria*: Error state renders without exception text, and tapping `Retry` reloads notices.
- **FR-019 — English & Bangla Localization**: All UI labels, messages, categories, accessibility labels, and notice titles/bodies shall be localized in English (`en-US`) and Bangla (`bn-BD`) using `easy_localization`, with runtime language switching.
  - *Acceptance Criteria*: Switching locale between English and Bangla updates all UI copy and notice content without restarting the app.

---

## 3. Non-Functional Requirements
- **NFR-001 — Clean Architecture**: Strict separation into `presentation`, `domain`, and `data` layers per feature. Presentation screens never import `data`. Domain has zero Flutter/infrastructure imports.
- **NFR-002 — Mandatory Tech Stack**: Latest stable Flutter, Dart 3, `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator`, `build_runner`, `go_router`, `dio`, `freezed`, `freezed_annotation`, `easy_localization`, `shared_preferences`.
- **NFR-003 — File Size Limit**: Every `.dart` file in `lib/` must be <= 200 lines of code.
- **NFR-004 — Accessibility & Visual Distinction**: Unread notices must stand out without relying on color alone (e.g., `New` badge, bold typography, unread indicator dot/border). Support light and dark themes, responsive layout, and semantic labels.
- **NFR-005 — Static Analysis & Formatting**: `flutter analyze` must pass with 0 issues and `dart format .` must leave no unformatted files.
- **NFR-006 — Automated Test Coverage**: Unit, widget, and integration tests covering all core flows, optimistic updates, rollbacks, persistence, localization, and states.

---

## 4. Optional Bonus Features (Implemented Only After Mandatory Core)
- **BON-001 — Category Filter Chips**: Filter chips for `Exams`, `Classes`, and `General` in addition to `All` and `Unread`.
- **BON-002 — Swipe to Mark Read/Unread with Undo**: Swipe gesture on notice cards to toggle read/unread status with an undo snackbar.
- **BON-003 — Attachment Chip**: Display an attachment chip when a notice includes an optional `attachment_url` / `attachment_label` field.
