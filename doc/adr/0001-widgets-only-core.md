# 0001. Core depends on `widgets.dart` only

**Status:** Accepted · 2026-12-22

## Context

The previous kit (`neo_ui`) imported `package:flutter/material.dart`
everywhere and kept its tokens in a Material `ThemeExtension`. It could not
be used from a `CupertinoApp` or a plain `WidgetsApp`, and it pulled
Material behaviour (ink splashes, `showDialog`, `Icons`) into components.

## Decision

Everything under `lib/src/` except `lib/src/material/` imports only
`package:flutter/widgets.dart`, `package:flutter/foundation.dart`,
`package:flutter/rendering.dart`, `package:flutter/services.dart`,
`package:flutter/painting.dart`, `package:flutter/animation.dart`,
`package:flutter/gestures.dart`, `package:flutter/physics.dart`,
`package:flutter/scheduler.dart` and `dart:` libraries.

- Interaction states use `WidgetState` / `WidgetStateProperty` /
  `WidgetStatesController`, which live in the widgets layer.
- Overlays use `OverlayPortal` and `Overlay`, not Material routes.
- Icons are passed in by the caller (`IconData` or `Widget`); the kit ships
  no dependency on `Icons` or `CupertinoIcons`.
- `lib/src/material/` is an optional bridge that maps the neobrutalism
  theme onto `ThemeData` for apps that also use Material widgets.

## Consequences

- Works in any app shell.
- Some things Material gives for free (tooltips, text selection toolbars,
  dialog routes) are built here.
- Enforced by `test/architecture_test.dart`.
