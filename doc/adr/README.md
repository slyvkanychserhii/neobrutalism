# Architecture decision records

Each record states one decision, why it was made, and what follows from it.
Records are not edited after acceptance; a later record supersedes an
earlier one instead.

| # | Decision | Status |
|---|----------|--------|
| [0001](0001-widgets-only-core.md) | Core depends on `widgets.dart` only | Accepted |
| [0002](0002-layers.md) | Layered package structure | Accepted |
| [0003](0003-theme-model.md) | Own `InheritedTheme` with palette, colors, metrics | Accepted |
| [0004](0004-component-style-pattern.md) | Style + Theme + Widget per component | Accepted |
| [0005](0005-shadow-outside-bounds.md) | Hard shadow painted outside the bounds | Superseded by 0008 |
| [0006](0006-bundled-fonts.md) | Oswald and Manrope bundled | Accepted |
| [0007](0007-quality-gates.md) | Quality gates | Accepted |
| [0008](0008-shadow-inside-bounds.md) | Hard shadow is part of the surface's size | Accepted |
| [0009](0009-material-symbols-icons.md) | Icons from Material Symbols Sharp | Accepted |
| [0010](0010-colors-follow-components.md) | A color comes with the component that needs it | Accepted |
| [0011](0011-select-menu-on-overlay-portal.md) | The select's menu is an `OverlayPortal` | Accepted |
| [0012](0012-overlays-on-widgets-routes.md) | Dialogs and sheets are routes; toasts live in the root overlay | Accepted |
