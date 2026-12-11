# Architecture & Design Specification — Notice 101

## 1. Architectural Overview
Notice 101 follows **Clean Architecture** organized by **feature** (`features/notices`) and **core** shared infrastructure (`core/`), with **Riverpod** (`riverpod_annotation` + `riverpod_generator`) for dependency injection and reactive state management, **go_router** for navigation, **Dio** for mock HTTP transport, **Freezed** for immutable models/states, and **easy_localization** for bilingual (`en-US`, `bn-BD`) support.

### Dependency Rule
```text
Presentation  --->  Domain  <---  Data
(UI, State)         (Pure Dart)    (Dio, SharedPreferences, DTOs)
```
- **Presentation** depends only on **Domain** (entities, repository interfaces, use cases) and Riverpod providers. Screens never import `data/`.
- **Domain** is pure Dart: contains `NoticeEntity`, `NoticeFilter`, `Failure`, `NoticeRepository` interface, and use cases.
- **Data** implements `NoticeRepository`, maps JSON DTOs (`NoticeModel`) to `NoticeEntity`, manages `MockNoticeApi` (via Dio `Interceptor`/`HttpClientAdapter`) and `NoticeLocalStorage` (`SharedPreferences`).

---

## 2. Folder Structure
```text
lib/
├── app/
│   ├── app.dart                  # MaterialApp.router + EasyLocalization + Theme
│   ├── router/
│   │   └── app_router.dart       # GoRouter configuration
│   └── providers/
│       └── app_providers.dart    # SharedPreferences & core DI overrides
├── core/
│   ├── constants/
│   │   ├── api_constants.dart    # Mock endpoints & default 5s delay
│   │   └── app_constants.dart    # Storage keys, locale codes
│   ├── errors/
│   │   └── failure.dart          # Typed Failure union (NetworkFailure, ServerFailure, CacheFailure)
│   ├── theme/
│   │   ├── app_colors.dart       # #0891B2, #E6F6FA, #0F2530, #E5484D + dark palette
│   │   ├── app_spacing.dart      # Consistent spacing & radii tokens
│   │   ├── app_typography.dart   # Text styles
│   │   └── app_theme.dart        # Light & Dark ThemeData
│   └── widgets/
│       └── empty_state_view.dart # Reusable empty/error state widget
├── features/
│   └── notices/
│       ├── data/
│       │   ├── datasources/
│       │   │   ├── mock_notice_adapter.dart  # Dio HttpClientAdapter for /notices endpoints
│       │   │   ├── notice_local_datasource.dart
│       │   │   └── notice_remote_datasource.dart
│       │   ├── models/
│       │   │   └── notice_model.dart         # Freezed DTO with fromJson/toEntity
│       │   └── repositories/
│       │       └── notice_repository_impl.dart
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── notice_entity.dart        # Freezed domain entity
│       │   │   └── notice_filter.dart        # All, Unread, Exams, Classes, General
│       │   ├── repositories/
│       │   │   └── notice_repository.dart    # Abstract contract
│       │   └── usecases/
│       │       ├── get_notices_usecase.dart
│       │       ├── mark_all_read_usecase.dart
│       │       └── mark_notice_read_usecase.dart
│       └── presentation/
│           ├── providers/
│           │   ├── notice_board_notifier.dart # AsyncNotifier / Notifier managing list & optimistic ops
│           │   └── notice_di_providers.dart   # Riverpod providers wiring repository & use cases
│           ├── screens/
│           │   └── notices_screen.dart        # Single-screen notice board
│           ├── state/
│           │   └── notice_board_state.dart    # Freezed UI state (notices, filter, expandedId, pendingIds, etc.)
│           └── widgets/
│               ├── notice_app_bar.dart        # Title, unread badge, Mark all read, locale/theme/debug actions
│               ├── notice_card.dart           # Expandable card with read/unread distinction
│               ├── notice_filter_bar.dart     # All, Unread, Exams, Classes, General chips
│               ├── notice_list_view.dart      # Pull-to-refresh list + empty/error states
│               └── notice_skeleton_list.dart  # 5s loading skeleton placeholders
└── main.dart
```

---

## 3. Data Flow & Optimistic Update / Rollback Sequence

```mermaid
sequenceDiagram
    participant UI as NoticeCard (UI)
    participant N as NoticeBoardNotifier
    participant UC as MarkNoticeReadUseCase
    participant Repo as NoticeRepositoryImpl
    participant API as MockNoticeApi (Dio)
    participant Local as LocalStorage (Prefs)

    UI->>N: tapNotice(id)
    Note over N: Toggle expandedId in place
    alt Notice is unread & not in pendingIds
        N->>N: Add id to pendingIds
        N->>N: Optimistically set isRead = true
        N-->>UI: Rebuild immediately (read style, unread badge - 1)
        N->>UC: call(id)
        UC->>Repo: markAsRead(id)
        Repo->>API: POST /notices/{id}/read
        alt API 200 OK
            API-->>Repo: { id, is_read: true }
            Repo->>Local: saveReadIds(updatedIds)
            Repo-->>N: Success
            N->>N: Remove id from pendingIds
        else API Failure (debug switch / network)
            API-->>Repo: DioException
            Repo-->>N: Left(Failure)
            N->>N: Rollback isRead = false, remove id from pendingIds
            N->>N: Emit snackbarEvent(message, retryNoticeId: id)
            N-->>UI: Reverts to unread + shows Snackbar with RETRY
        end
    end
```

---

## 4. State Management Design
`NoticeBoardState` (Freezed immutable class):
- `notices`: `List<NoticeEntity>` (canonical full list)
- `activeFilter`: `NoticeFilter` (`all`, `unread`, `exams`, `classes`, `general`)
- `expandedNoticeId`: `String?` (currently expanded card in place)
- `pendingReadIds`: `Set<String>` (duplicate-tap guard for single notice saves)
- `isMarkingAllRead`: `bool` (duplicate-tap guard for mark-all-read)
- `isRefreshing`: `bool`
- `snackbarError`: `NoticeActionError?` (one-shot error event with type `single(id)` or `markAll` for snackbar + retry)

Computed getters on `NoticeBoardState`:
- `unreadCount`: count of `notices` where `!isRead`
- `filteredNotices`: filtered by `activeFilter`

---

## 5. Error Handling Strategy
- Data layer catches `DioException`, `FormatException`, and storage exceptions, mapping them to typed `Failure` subclasses (`NetworkFailure`, `ServerFailure`, `CacheFailure`).
- Presentation layer maps `Failure` to localized user-friendly strings (`errors.load_failed`, `errors.mark_read_failed`, `errors.mark_all_failed`). Raw exception messages are never shown in UI.
- Deterministic Debug Failure Switch (`DebugFailureController`): holds `failNextLoad: bool` and `failNextSave: bool`. Each flag triggers exactly one failure on the next matching operation and resets to `false` immediately.

---

## 6. Local Persistence Strategy
- `SharedPreferences` stores `read_notice_ids` (`List<String>`).
- On `MockNoticeAdapter` initialization / `GET /notices`, base notices from `assets/data/notices.json` are merged with locally persisted `read_notice_ids` (union of `is_read` from JSON and persisted IDs, or persisted override map so read state survives app restart).
- Specifically, storing a `Map<String, bool>` (or `read_notice_ids` + `unread_override_ids` if swipe-to-unread is used) ensures any read/unread state survives app restarts cleanly.

---

## 7. Theme & Localization
- **Light Theme**: Background `#E6F6FA`, Surface `#FFFFFF`, Primary `#0891B2`, Text `#0F2530`, Error `#E5484D`.
- **Dark Theme**: Deep slate `#0B1920` background, `#132630` card surface, `#22D3EE` / `#0891B2` primary accents, `#F1F5F9` text, `#F87171` error.
- **Localization**: `easy_localization` with `assets/translations/en-US.json` and `assets/translations/bn-BD.json`. NoticeEntity holds `titleEn`, `titleBn`, `bodyEn`, `bodyBn` and selects based on current `Locale.languageCode`.
