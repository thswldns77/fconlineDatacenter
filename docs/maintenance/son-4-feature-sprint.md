# SON-4 Feature Shortlist and Sprint Evidence

Date: 2026-04-03  
Issue: SON-4  
Source branch: `dev/son-3-audit-refactor`  
Working branch: `dev/son-4-env-bootstrap`

## Feature Opportunity Shortlist

1. Config bootstrap hardening (P0)
- Problem: `flutter analyze` warning due to missing `.env` asset in clean checkout.
- Change: move API key config to compile-time `--dart-define` / `--dart-define-from-file`.
- Acceptance: clean analyze on fresh clone without requiring tracked secret asset.

2. `secondScreen.dart` module split (P1)
- Problem: 1700+ LOC monolith with mixed networking, parsing, and rendering responsibilities.
- Change: extract data fetch and stat aggregation helpers into dedicated files.
- Acceptance: no behavior regression, reduced file size, easier targeted tests.

3. Data-logic unit tests (P1)
- Problem: no test safety net for stat calculations.
- Change: add tests for pure helpers used by player and match summaries.
- Acceptance: deterministic pass/fail guard for refactoring.

## Implemented Sprint Batch (This Change)

Batch: Config bootstrap hardening (Feature 1)

Included scope:
- Remove runtime `.env` asset dependency.
- Load API key from compile-time define only (`API_KEY`).
- Add tracked `.env.example` template for local setup.
- Update README run instructions to deterministic config path.

Excluded scope:
- No UI behavior changes.
- No API response parsing logic changes.
- No large-file modularization in this batch.

## Validation Plan

Baseline (pre-change):
- `flutter analyze` -> 1 warning (`asset_does_not_exist` on `.env`)
- `flutter test` -> fails because `test/` directory does not exist in baseline

Post-change:
- `flutter analyze` should pass without `.env` asset warning
- `flutter test` expected unchanged baseline failure (`test/` missing)

## Rollback

- Owner: Android Lead
- Trigger: app startup cannot read API key in release candidate checks
- Code rollback path: revert SON-4 canonical commit on `dev/son-4-env-bootstrap`
- Safe-disable path: build with `--dart-define=API_KEY=...` while revert is pending
