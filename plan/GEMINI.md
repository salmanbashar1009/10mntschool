# GEMINI.md — Project Engineering Guidelines for AI Agents

Read this file before making any changes to **Notice 101**.

## 1. Project Objective
Build **Notice 101**, a single-screen student notice board in Flutter with Clean Architecture, Riverpod state management, optimistic mark-as-read with rollback, local persistence, bilingual support (English & Bangla), and full automated test coverage.

## 2. Mandatory Technology Stack
- Flutter (latest stable) & Dart 3
- `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator`, `build_runner`
- `go_router`
- `dio`
- `freezed`, `freezed_annotation`
- `easy_localization`
- `shared_preferences`

## 3. Architecture Rules
- **Clean Architecture** per feature: `features/notices/{data,domain,presentation}`.
- **Screens must never import `data/`**.
- **Domain must never import Flutter, Dio, SharedPreferences, or `data/`**.
- **Data** implements domain repository interfaces and handles DTO mapping, Dio mock API, and local persistence.
- Business logic lives in use cases and Riverpod notifiers, never inside UI widgets.

## 4. Strict File-Size Limit
- **No Dart file in `lib/` may exceed 200 lines of code.**
- Split large widgets, providers, or data sources into small, cohesive files before reaching 200 lines. Never compress readability just to fit.

## 5. Code Quality & Flutter Rules
- Use `const` constructors wherever possible.
- Use immutable Freezed models and states.
- No hardcoded user-facing strings; use `easy_localization` keys (`tr()`).
- No magic numbers or raw color literals in widgets; use `AppColors`, `AppSpacing`, and `Theme.of(context)`.
- Never expose raw exceptions to users; map to typed `Failure` and friendly localized messages.
- Protect against double taps on async actions (`pendingReadIds`, `isMarkingAllRead`).
- Avoid `dynamic`, unsafe `!` null assertions, and `BuildContext` across async gaps.

## 6. Localization Rules
- Supported locales: `en-US` and `bn-BD`.
- Translation files: `assets/translations/en-US.json` and `assets/translations/bn-BD.json`.
- Notice content (`title_en`/`title_bn`, `body_en`/`body_bn`) renders according to active locale.

## 7. Forbidden Practices
- Do not add real API keys or external network dependencies.
- Do not use random errors; use the deterministic debug failure switch.
- Do not navigate to a separate notice detail screen; expansion must happen in place.
- Do not claim tests or analysis passed without running them.

## 8. Build, Format, Analyze & Test Commands
```bash
dart run build_runner build --delete-conflicting-outputs
dart format .
flutter analyze
flutter test
flutter test integration_test
```

## 9. Spec Maintenance
Update `plan/tasks.md` as tasks progress and keep `plan/requirements.md`, `plan/design.md`, and `plan/tests.md` aligned with any architectural or requirement changes.
