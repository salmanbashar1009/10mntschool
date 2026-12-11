# Testing Strategy — Notice 101

## 1. Overview
All core behaviors, state transitions, persistence, localization, and UI states are verified through unit, widget, and integration tests. Tests override the mock API delay to `Duration.zero` (or short duration) unless specifically verifying the 5-second skeleton loading behavior.

---

## 2. Test Matrix

| Test ID | Layer | Test Description | Req IDs |
|---|---|---|---|
| TST-001 | Unit (Domain) | `NoticeEntity` localization helper returns `titleEn`/`bodyEn` for `en` and `titleBn`/`bodyBn` for `bn` | FR-019 |
| TST-002 | Unit (Domain) | `GetNoticesUseCase`, `MarkNoticeReadUseCase`, `MarkAllReadUseCase` delegate to repository and propagate `Failure` | FR-001, FR-007, FR-010 |
| TST-003 | Unit (Data) | `MockNoticeAdapter` handles `GET /notices`, `GET /notices?filter=unread`, `POST /notices/{id}/read`, `POST /notices/read-all` with exact JSON shapes | FR-013 |
| TST-004 | Unit (Data) | `MockNoticeAdapter` deterministic debug switch fails next load once and next save once, then auto-resets | FR-014 |
| TST-005 | Unit (Data) | `NoticeLocalDatasource` persists and restores read IDs across instances (`SharedPreferences`) | FR-012 |
| TST-006 | Unit (Data) | `NoticeRepositoryImpl` merges remote notices with local read state and persists on mark-read / mark-all-read | FR-001, FR-012 |
| TST-007 | Unit (Notifier) | Initial load fetches 12 notices and calculates `unreadCount` accurately | FR-001, FR-002, FR-004 |
| TST-008 | Unit (Notifier) | Filtering (`All`, `Unread`, `Exams`, `Classes`, `General`) returns expected notice subsets | FR-003, BON-001 |
| TST-009 | Unit (Notifier) | Optimistic mark-as-read updates `isRead` and `unreadCount` immediately on open, and keeps state on API success | FR-006, FR-007 |
| TST-010 | Unit (Notifier) | Single-notice save failure rolls back `isRead` to `false`, restores `unreadCount`, and emits retryable error | FR-008 |
| TST-011 | Unit (Notifier) | Duplicate tap protection prevents concurrent `POST /notices/{id}/read` calls for the same ID | FR-009 |
| TST-012 | Unit (Notifier) | `markAllAsRead` optimistically marks all read, persists on success, and rolls back exact prior states on failure | FR-010, FR-011 |
| TST-013 | Unit (Notifier) | Pull-to-refresh reloads notices from repository and updates state | FR-005 |
| TST-014 | Widget | Loading state renders skeleton placeholders while load is in flight (including 5-second delay verification) | FR-015, FR-016 |
| TST-015 | Widget | Empty state renders `"No notices yet"` when list is empty and `"You're all caught up"` when Unread filter is empty | FR-017 |
| TST-016 | Widget | Error state renders friendly message without raw exceptions and `Retry` button reloads notices | FR-018 |
| TST-017 | Widget | Tapping notice expands card in place, marks read, decrements unread badge, and shows rollback snackbar + Retry on failure | FR-006, FR-007, FR-008 |
| TST-018 | Widget | Switching language between English and Bangla updates UI labels and notice text | FR-019 |
| TST-019 | Integration | End-to-end flow: launch -> loading -> list -> filter -> tap to expand & mark read -> restart persistence | FR-001..FR-019 |
