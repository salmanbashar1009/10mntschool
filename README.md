# Notice 101 — Student Notice Board

A single-screen bilingual (English & Bangla) student notice board built with Flutter, Clean Architecture, Riverpod, Dio mock adapter, Freezed, GoRouter, and `easy_localization`.

---

## Features

- **Notice Listing & Filtering**: `All`, `Unread`, `Exams`, `Classes`, and `General` filter chips with live unread count badge and pull-to-refresh.
- **Swipe to Mark Read / Unread with Undo**: Swipe any notice card left or right to toggle its read state with an instant **Undo** snackbar.
- **In-Place Expansion & Attachment Chip**: Tapping a notice expands it smoothly in place without navigating to a separate detail screen, showing an attachment chip when a link is present.
- **Optimistic Mark-as-Read & Rollback**: Opening an unread notice marks it read immediately and decrements the unread badge. If saving fails, it rolls back to unread and shows a snackbar with a **Retry** action.
- **Mark All Read**: Optimistically marks all notices read with full rollback and duplicate-tap protection.
- **Local Persistence**: Read flags are persisted in `SharedPreferences` and restored across app restarts.
- **Bilingual Support**: Full English (`en-US`) and Bangla (`bn-BD`) localization with runtime language switching.
- **Light & Dark Themes**: Calm, accessible palette (`#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`) with non-color unread indicators (`New` badge, bold title, border highlight).
- **All Required States**: 5-second skeleton loading state, contextual empty states (`No notices yet` / `You're all caught up`), and friendly error state with `Retry`.

---

## Tech Stack

- **Flutter** `3.47.4` / **Dart** `3.13.3`
- **State Management & DI**: `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator`
- **Navigation**: `go_router`
- **Networking (Mock API)**: `dio` (`MockNoticeAdapter` implementing `HttpClientAdapter`)
- **Immutability & JSON**: `freezed`, `freezed_annotation`, `json_serializable`
- **Localization**: `easy_localization`
- **Persistence**: `shared_preferences`
- **Testing**: `flutter_test`, `integration_test`, `mocktail`

---

## Architecture & Folder Structure

Clean Architecture with strict layer boundaries (`presentation` -> `domain` <- `data`). Screens never import `data/`; `domain/` has zero Flutter or infrastructure imports; every Dart source file in `lib/` is <= 200 lines.

```text
lib/
├── app/                  # App root, GoRouter, DI providers, ThemeMode controller
├── core/                 # Constants, typed Failure/Result, Theme tokens, EmptyStateView
├── features/notices/
│   ├── data/             # MockNoticeAdapter (Dio), LocalDatasource, RemoteDatasource, NoticeModel, RepositoryImpl
│   ├── domain/           # NoticeEntity, NoticeFilter, NoticeRepository, UseCases
│   └── presentation/     # NoticeBoardState, NoticeBoardNotifier, NoticesScreen, Widgets
└── main.dart
```

---

## Getting Started

```bash
# 1. Install dependencies
flutter pub get

# 2. Run code generation
dart run build_runner build --delete-conflicting-outputs

# 3. Run the app (5s skeleton loading delay enabled by default)
flutter run
```

---

## Running Tests & Quality Checks

```bash
dart format .
flutter analyze
flutter test
flutter test integration_test -d windows
```

---

## Verifying States & Debug Failure Switch

- **Loading State**: Launch the app or pull-to-refresh; `ApiConstants.defaultLoadDelay` is set to **5 seconds** so the animated skeleton list is clearly visible.
- **Error State & Rollback**: Tap the `⋮` overflow menu in the top-right app bar:
  - **Fail next load once**: Arms a deterministic one-shot failure for the next `GET /notices` (use pull-to-refresh or restart to see `Couldn't load notices` + `Retry`).
  - **Fail next save once**: Arms a deterministic one-shot failure for the next `POST /notices/{id}/read` or `POST /notices/read-all` to observe immediate optimistic update, rollback to unread, and the `Couldn't mark as read` snackbar with `RETRY`.
  - **Reset read state**: Clears persisted read flags in `SharedPreferences` and resets the mock API cache.
- **Empty State**: Switch to `Unread` after marking all notices read to verify `"You're all caught up"`.

---

## Key Architectural Decisions & Trade-offs

1. **Dio `HttpClientAdapter` (`MockNoticeAdapter`)**: Implements all 4 mock endpoints (`GET /notices`, `GET /notices?filter=unread`, `POST /notices/{id}/read`, `POST /notices/read-all`) with in-memory state synchronized with `SharedPreferences`.
2. **Disabled Riverpod 3 Auto-Retry on `NoticeBoardNotifier`**: Riverpod 3 retries failing providers automatically by default; disabling auto-retry ensures the explicit Error + `Retry` UI is shown deterministically when a load fails.
3. **What was cut / future improvements**:
   - All core and bonus requirements (including category filter chips, attachment chips, and swipe-to-toggle read/unread with undo) are implemented.
   - Real backend pagination, downloadable attachments via `url_launcher`, and push notifications would be added next with more time.
4. **Known Limitations**:
   - `flutter test integration_test` on Android currently fails during Gradle compilation due to an upstream AGP 9.1 / Flutter 3.47.4 `integration_test` plugin issue (`Unresolved reference 'flutter'`); the integration test passes on Windows desktop (`flutter test integration_test -d windows`).
5. **AI Usage Log & Media Deliverables**:
   - All prompts used during development are recorded chronologically in [AI_USAGE.md](AI_USAGE.md).
   - Phone screenshots of every state are saved in [deliverables/screenshots/](deliverables/screenshots/) and the 30-second demo recording is saved at [deliverables/notice_101_demo_30s.mp4](deliverables/notice_101_demo_30s.mp4).

---

## Screenshots & Demo Video

All media deliverables are stored in the [`deliverables/`](deliverables/) folder:
- **30-second Demo Video:** [`deliverables/notice_101_demo_30s.mp4`](deliverables/notice_101_demo_30s.mp4)
- **Phone Screenshots:** [`deliverables/screenshots/`](deliverables/screenshots/)

### 30-Second Demo Recording

> **Direct 1-Click Download (MP4):** [Download `notice_101_demo_30s.mp4` (3.68 MB)](https://github.com/salmanbashar1009/10mntschool/raw/main/deliverables/notice_101_demo_30s.mp4)
>
> *(GitHub does not render `.mp4` files inline in READMEs without a GitHub issue-upload attachment. Use the direct download link above or open [`deliverables/notice_101_demo_30s.mp4`](deliverables/notice_101_demo_30s.mp4) in the repository.)*

### Phone Screenshots (All Screens & States)

| Loading (5s Skeleton) | Notices List (Light) | Notice Opened (In-Place) |
| :---: | :---: | :---: |
| <img src="deliverables/screenshots/01_loading_skeleton.png" width="220" alt="Loading Skeleton" /> | <img src="deliverables/screenshots/02_notices_list.png" width="220" alt="Notices List" /> | <img src="deliverables/screenshots/03_notice_opened_inplace.png" width="220" alt="Notice Opened In-Place" /> |

| Save Failed (Rollback) | Empty State | Unread Caught Up |
| :---: | :---: | :---: |
| <img src="deliverables/screenshots/04_save_failed_rollback.png" width="220" alt="Save Failed Rollback" /> | <img src="deliverables/screenshots/05_empty_state.png" width="220" alt="Empty State" /> | <img src="deliverables/screenshots/06_caught_up_unread_empty.png" width="220" alt="Unread Caught Up" /> |

| Error State (Retry) | Dark Mode | Bangla Mode |
| :---: | :---: | :---: |
| <img src="deliverables/screenshots/07_error_state.png" width="220" alt="Error State" /> | <img src="deliverables/screenshots/08_dark_mode.png" width="220" alt="Dark Mode" /> | <img src="deliverables/screenshots/09_bangla_mode.png" width="220" alt="Bangla Mode" /> |

---

## CI/CD (GitHub Actions)

The workflow at [.github/workflows/ci.yml](.github/workflows/ci.yml) runs on every push and pull request to `main`:
1. **`analyze_and_test`**: Installs dependencies, runs `build_runner`, checks `dart format`, runs `flutter analyze`, enforces the 200-line file limit on `lib/*.dart`, and executes `flutter test --coverage`.
2. **`build_android`**: Builds `app-debug.apk` and uploads it as a workflow artifact.
3. **`build_web`**: Builds the Flutter web release bundle and uploads it as a workflow artifact.

