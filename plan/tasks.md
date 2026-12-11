# Implementation Tasks — Notice 101

| ID | Phase | Description | Req IDs | Dependencies | Completion Criteria | Status |
|---|---|---|---|---|---|---|
| T-001 | Spec Setup | Create `plan/` specification files (`requirements.md`, `design.md`, `tasks.md`, `GEMINI.md`, `tests.md`) | All | None | All 5 files exist and are reviewed | Completed |
| T-002 | Project Init | Initialize Flutter project, Git repo, `main` branch, and remote origin | NFR-002 | T-001 | `flutter create` succeeds, git initialized | Completed |
| T-003 | Dependencies | Configure `pubspec.yaml` with Riverpod, Dio, Freezed, GoRouter, EasyLocalization, SharedPreferences, Mocktail | NFR-002 | T-002 | `flutter pub get` succeeds | Completed |
| T-004 | Assets & L10n | Create `assets/data/notices.json` (12 bilingual notices) and `assets/translations/{en-US,bn-BD}.json` | FR-002, FR-019 | T-003 | Valid JSONs with 12 notices & all UI keys | Completed |
| T-005 | Core & Theme | Implement `core/constants`, `core/errors/failure.dart`, `core/theme/` (light & dark), `core/widgets` | NFR-004 | T-003 | Theme tokens & Failure types compile cleanly | Completed |
| T-006 | Domain Layer | Implement `NoticeEntity`, `NoticeFilter`, `NoticeRepository`, and 3 use cases | FR-001, NFR-001 | T-005 | Pure Dart domain layer, 0 Flutter imports | Completed |
| T-007 | Data Layer | Implement `NoticeModel`, `MockNoticeAdapter` (Dio), `NoticeLocalDatasource`, `NoticeRemoteDatasource`, `NoticeRepositoryImpl` | FR-001, FR-012, FR-013, FR-014, FR-015 | T-006 | All 4 mock endpoints, 5s delay config, debug switch, persistence | Completed |
| T-008 | State Mgmt | Implement `NoticeBoardState`, `NoticeBoardNotifier`, and DI providers with optimistic updates & rollback | FR-003..FR-011 | T-007 | Codegen passes, optimistic + rollback + tap guard implemented | Completed |
| T-009 | Presentation | Implement `NoticesScreen`, `NoticeAppBar`, `NoticeFilterBar`, `NoticeCard`, `NoticeCardBody`, `NoticeListView`, `NoticeSkeletonList`, `GoRouter` | FR-003..FR-019 | T-008 | All screens/widgets <= 200 lines, no data imports in screens | Completed |
| T-010 | Bonus | Implement category filter chips (`Exams`, `Classes`, `General`) and attachment chip | BON-001, BON-003 | T-009 | Category chips & attachment chip verified | Completed |
| T-011 | Unit Tests | Write domain, repository, mock API, persistence, and notifier tests | FR-001..FR-015 | T-008 | All unit tests pass | Completed |
| T-012 | Widget Tests | Write widget tests for loading, empty, error, expansion, optimistic rollback, retry, and EN/BN l10n | FR-016..FR-019 | T-009 | All widget tests pass | Completed |
| T-013 | Integration Tests | Write end-to-end integration test in `integration_test/` | NFR-006 | T-012 | Integration test passes on Windows desktop | Completed |
| T-014 | QA & Audit | Run `build_runner`, `dart format .`, `flutter analyze`, 200-line file audit, boundary check | NFR-003, NFR-005 | T-013 | 0 analyzer issues, all files <= 200 lines | Completed |
| T-015 | Docs & Delivery | Write `README.md`, `AI_USAGE.md`, commit & push to GitHub (screenshots/recording require manual device capture) | Deliverables | T-014 | Docs & commits complete | Completed |
