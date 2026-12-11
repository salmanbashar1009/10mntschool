# AI Usage Log — Notice 101

This log records the prompts used during AI-assisted development in chronological order.

1. **Initial Specification & Implementation Prompt**:
   - Provided `Assessment Brief.pdf` and requested spec-driven development: creating `plan/{requirements.md,design.md,tasks.md,GEMINI.md,tests.md}` first, followed by Clean Architecture implementation with `flutter_riverpod`, `riverpod_annotation`, `go_router`, `dio`, `freezed`, `easy_localization`, `shared_preferences`, bilingual 12-notice mock data, optimistic updates with rollback, deterministic debug failure switch, unit/widget/integration tests, 200-line file-size compliance, `README.md`, and incremental Git commits pushed to `https://github.com/salmanbashar1009/10mntschool.git`.

2. **Follow-up Continuation Prompt**:
   - `"continue and complete the next process"` — resumed `build_runner` code generation, upgraded Riverpod/Freezed/Analyzer packages for Dart 3.13 compatibility, implemented the presentation layer widgets and `NoticesScreen`, and resolved Riverpod 3 / Freezed 3 static analysis issues.

3. **Test & QA Continuation Prompt**:
   - `"continue"` — executed the full unit and widget test suite (`flutter test`), fixed Riverpod 3 automatic retry behavior so the explicit Error + Retry UI renders on failure, verified `integration_test/app_test.dart`, split `notice_card.dart` to satisfy the 200-line limit, and completed documentation and Git delivery.
