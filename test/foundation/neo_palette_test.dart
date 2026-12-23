import 'package:flutter/painting.dart';
import 'package:neobrutalism/neobrutalism.dart';

import '../helpers/value_class.dart';

void main() {
  const a = NeoPalette.classic;
  // Distinct colors that differ from every default.
  const b = NeoPalette(
    ink: Color(0xFF010101),
    paper: Color(0xFF010102),
    white: Color(0xFF010103),
    primary: Color(0xFF010104),
    accent: Color(0xFF010105),
    warning: Color(0xFF010106),
    danger: Color(0xFF010107),
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      ink: b.ink,
      paper: b.paper,
      white: b.white,
      primary: b.primary,
      accent: b.accent,
      warning: b.warning,
      danger: b.danger,
    ),
    withField: {
      'ink': () => a.copyWith(ink: b.ink),
      'paper': () => a.copyWith(paper: b.paper),
      'white': () => a.copyWith(white: b.white),
      'primary': () => a.copyWith(primary: b.primary),
      'accent': () => a.copyWith(accent: b.accent),
      'warning': () => a.copyWith(warning: b.warning),
      'danger': () => a.copyWith(danger: b.danger),
    },
  );
}
