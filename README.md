# neobrutalism

Neobrutalism UI kit for Flutter: thick borders, hard shadows and bold type.

> **Status:** early development. The API is not stable yet.

## Goals

- **Works everywhere.** The core depends on `package:flutter/widgets.dart`
  only, so it runs in `WidgetsApp`, `MaterialApp` or `CupertinoApp`.
- **Themeable.** Colors, metrics (border width, shadow offset, radius,
  spacing), typography and motion all come from the theme, not constants.
- **Fast.** Borders and hard shadows are painted directly; pressing a
  control moves it at paint time and never triggers layout.
- **Accessible.** Minimum tap targets, keyboard and focus support, screen
  reader semantics, and respect for reduced motion.

## Fonts and icons

[Oswald](https://github.com/googlefonts/OswaldFont) and
[Manrope](https://github.com/sharanda/manrope) are bundled with the package
under the SIL Open Font License 1.1 (see `assets/fonts/`).

Icons are [Material Symbols](https://fonts.google.com/icons?icon.style=Sharp)
Sharp by Google, bundled at weight 700 under the Apache License 2.0 (see
`assets/fonts/LICENSE-MaterialSymbols.txt`) and available as `NeoIcons`:

```dart
const Icon(NeoIcons.search)
```

## With Material

The core needs no Material. In a `MaterialApp`, the bridge gives Material
widgets the kit's look and the kit the app's theme:

```dart
import 'package:neobrutalism/material.dart';
import 'package:neobrutalism/neobrutalism.dart';

MaterialApp(
  theme: NeoThemeData.light().toMaterialTheme(),
  darkTheme: NeoThemeData.dark().toMaterialTheme(),
  builder: NeoMaterialBridge.builder,
  home: const HomePage(),
);
```

## Development

```sh
flutter pub get
flutter analyze
flutter test
cd example && flutter run   # component gallery
```

Architecture decisions are recorded in [`doc/adr/`](doc/adr/).

## License

MIT, see [LICENSE](LICENSE).
