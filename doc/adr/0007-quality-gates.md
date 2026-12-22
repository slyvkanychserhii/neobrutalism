# 0007. Quality gates

**Status:** Accepted · 2026-12-22

## Decision

Every change must pass, locally and in CI:

- `dart format --set-exit-if-changed .`
- `flutter analyze` with `very_good_analysis` and strict casts, inference
  and raw types; public API is documented (`public_member_api_docs`).
- `flutter test`, which includes the architecture test.
- `flutter analyze` of `example/`.
- `dart pub publish --dry-run`.

CI runs on the lowest supported Flutter (3.35.0) and on stable.

Every component ships with:

- widget tests for behaviour, keyboard activation, focus and semantics;
- golden tests in light and dark themes (added with the first component);
- a gallery page in `example/`.

Performance rules for components: `const` constructors, no
`IntrinsicHeight`/`IntrinsicWidth`, interaction state changes repaint only
(no layout), and no rebuilds of the subtree on hover or focus.

## Implementation notes (step 2)

- Goldens carry the `golden` tag (see `dart_test.yaml`). Font
  rasterization differs between operating systems, so they are generated
  and checked on macOS: `flutter test --tags golden --update-goldens`.
  CI runs `flutter test --exclude-tags golden`.
- `test/flutter_test_config.dart` loads the bundled fonts so goldens show
  real glyphs.
- `flutter analyze` runs on stable only: lint sets differ between SDK
  versions. Tests run on both the lowest supported version and stable, so
  tests use only APIs present in Flutter 3.35 (e.g. `matchesSemantics`,
  not `isSemantics`, which arrived in 3.41).
- `example/test/` holds a smoke test that walks the gallery.
