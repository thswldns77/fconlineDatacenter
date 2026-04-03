# SON-3 Android Audit and Refactor Plan

Date: 2026-04-03
Branch: `dev/son-3-audit-refactor`
Scope: `/Users/sonjiwoon/StudioProjects/fconline`

## Baseline Findings

- `flutter analyze`: 16 issues (immutability violations, deprecated APIs, nullability/dead code warnings, unnecessary import, missing `.env` asset)
- `flutter test`: failed (`test/` directory not present on current `main` baseline)
- Highest concentration of maintainability debt: `lib/secondScreen.dart` (1711 LOC), `lib/main.dart` (687 LOC), `lib/playersStats.dart` (706 LOC)

## First Refactor Batch Executed

Goal: remove low-risk analyzer debt without changing user-facing behavior.

- Fixed immutable widget field definitions in:
  - `lib/StatsofMatches.dart`
  - `lib/comparison.dart`
  - `lib/playersStats.dart`
- Updated deprecated Flutter API usage:
  - `ColorScheme.background` removal in `lib/main.dart`
  - `DropdownButtonFormField.value` -> `initialValue` in `lib/main.dart`
  - `Color.withOpacity` -> `Color.withValues(alpha: ...)` in `lib/playersStats.dart`, `lib/secondScreen.dart`
- Cleaned code-quality warnings:
  - Removed impossible null-check for non-nullable `String` in `lib/main.dart`
  - Removed unused local variable in `lib/secondScreen.dart`
  - Removed unnecessary non-null assertion in `lib/secondScreen.dart`
  - Removed unnecessary `cupertino.dart` import in `lib/value_compare.dart`

## Measurable Impact

- `flutter analyze`: **16 -> 1 issue**
- Remaining issue:
  - `pubspec.yaml` references `.env` asset, but local `.env` is intentionally gitignored and not present in this checkout.

## Prioritized Next Refactor Backlog

1. P0: environment config handling
- Add safe `.env` bootstrap strategy for local/CI parity (e.g., documented `.env.example` + optional load guard) so analyzer/builds are deterministic.
- Risk: startup failure if API keys missing.
- Rollback: revert only env-loading/pubspec edits.

2. P1: split large screens into feature modules
- Extract `lib/secondScreen.dart` into focused widgets/services (`data_fetch`, `stats_aggregation`, `presentation`).
- Expected impact: lower cognitive load, easier testing, faster iteration.
- Rollback: keep extraction in incremental commits per module.

3. P1: introduce lightweight unit tests for pure data logic
- Add tests for stat aggregation helpers in `secondScreen.dart` and `playersStats.dart`.
- Expected impact: safer refactoring of analytics calculations.
- Rollback: tests are additive; no rollback needed unless flaky.

4. P2: naming/type cleanup for consistency
- Normalize class naming (`UpperCamelCase`) and tighten dynamic types in parsing paths.
- Expected impact: improved readability and stronger static safety.
- Rollback: apply per-file commits to isolate rename impact.

## Validation Checklist Used

- `dart format` on all touched files
- `flutter analyze`
- `flutter test` (not runnable due missing `test/` directory on current branch baseline)

