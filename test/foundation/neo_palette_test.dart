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
    paperMuted: Color(0xFF010104),
    inkMuted: Color(0xFF010105),
    night: Color(0xFF010106),
    nightSurface: Color(0xFF010107),
    nightMuted: Color(0xFF010108),
    paperOnNightMuted: Color(0xFF010109),
    primary: Color(0xFF01010A),
    accent: Color(0xFF01010B),
    danger: Color(0xFF01010C),
    success: Color(0xFF01010D),
    warning: Color(0xFF01010E),
    hairlineLight: Color(0xFF01010F),
    hairlineDark: Color(0xFF010110),
  );

  testValueClass(
    a: a,
    b: b,
    copyNone: a.copyWith,
    withAll: () => a.copyWith(
      ink: b.ink,
      paper: b.paper,
      white: b.white,
      paperMuted: b.paperMuted,
      inkMuted: b.inkMuted,
      night: b.night,
      nightSurface: b.nightSurface,
      nightMuted: b.nightMuted,
      paperOnNightMuted: b.paperOnNightMuted,
      primary: b.primary,
      accent: b.accent,
      danger: b.danger,
      success: b.success,
      warning: b.warning,
      hairlineLight: b.hairlineLight,
      hairlineDark: b.hairlineDark,
    ),
    withField: {
      'ink': () => a.copyWith(ink: b.ink),
      'paper': () => a.copyWith(paper: b.paper),
      'white': () => a.copyWith(white: b.white),
      'paperMuted': () => a.copyWith(paperMuted: b.paperMuted),
      'inkMuted': () => a.copyWith(inkMuted: b.inkMuted),
      'night': () => a.copyWith(night: b.night),
      'nightSurface': () => a.copyWith(nightSurface: b.nightSurface),
      'nightMuted': () => a.copyWith(nightMuted: b.nightMuted),
      'paperOnNightMuted': () =>
          a.copyWith(paperOnNightMuted: b.paperOnNightMuted),
      'primary': () => a.copyWith(primary: b.primary),
      'accent': () => a.copyWith(accent: b.accent),
      'danger': () => a.copyWith(danger: b.danger),
      'success': () => a.copyWith(success: b.success),
      'warning': () => a.copyWith(warning: b.warning),
      'hairlineLight': () => a.copyWith(hairlineLight: b.hairlineLight),
      'hairlineDark': () => a.copyWith(hairlineDark: b.hairlineDark),
    },
  );
}
