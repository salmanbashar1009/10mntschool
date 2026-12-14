# AI Usage Log — Notice 101

This log records the prompts used during AI-assisted development in chronological order.

1. **Initial Specification & Implementation Prompt**:
   - Provided `Assessment Brief.pdf` and requested spec-driven development: creating `plan/{requirements.md,design.md,tasks.md,GEMINI.md,tests.md}` first, followed by Clean Architecture implementation with `flutter_riverpod`, `riverpod_annotation`, `go_router`, `dio`, `freezed`, `easy_localization`, `shared_preferences`, bilingual 12-notice mock data, optimistic updates with rollback, deterministic debug failure switch, unit/widget/integration tests, 200-line file-size compliance, `README.md`, and incremental Git commits pushed to `https://github.com/salmanbashar1009/10mntschool.git`.

2. **Follow-up Continuation Prompt**:
   - `"continue and complete the next process"` — resumed `build_runner` code generation, upgraded Riverpod/Freezed/Analyzer packages for Dart 3.13 compatibility, implemented the presentation layer widgets and `NoticesScreen`, and resolved Riverpod 3 / Freezed 3 static analysis issues.

3. **Test & QA Continuation Prompt**:
   - `"continue"` — executed the full unit and widget test suite (`flutter test`), fixed Riverpod 3 automatic retry behavior so the explicit Error + Retry UI renders on failure, verified `integration_test/app_test.dart`, split `notice_card.dart` to satisfy the 200-line limit, and completed documentation and Git delivery.

4. **CI/CD & Build Fixes**:
   - Added GitHub Actions workflow (`.github/workflows/ci.yml`) for formatting, static analysis, 200-line enforcement, unit/widget tests, Android debug APK build, and Flutter web release build.
   - Resolved Kotlin incremental compilation error on Android builds, upgraded `freezed` to `^4.0.0` for Dart 3.14.3 compatibility in CI, migrated `package:flutter/material.dart` imports to `package:material_ui/material_ui.dart` with fallback localization delegates for `bn_BD`, and fixed the CI 200-line `awk` check to evaluate per file (`{} \;`) rather than cumulatively (`{} +`).

5. **UI Polish & State Verification**:
   - Added a Light/Dark theme toggle button beside the language switcher in `NoticeAppBar`, added a wireframe empty-state simulation option in the debug menu, and added real-time internet connectivity checking (`InternetChecker`) for deterministic offline error testing.

6. **Assessment Brief Review & Remaining Gaps Completion**:
   - Reviewed the entire codebase against `Assessment Brief.pdf` (Must-Have, Bonus/Optional, UI/UX, Stack, and Deliverables).
   - Implemented the remaining bonus feature: **Swipe to mark read or unread with undo** (`Dismissible` in `NoticeListView`, `POST /notices/{id}/unread` in `MockNoticeAdapter`, `MarkNoticeUnreadUseCase`, undo snackbar in `NoticesScreen`, and widget test coverage).
   - Restored and updated `AI_USAGE.md` and linked it in `README.md`.
