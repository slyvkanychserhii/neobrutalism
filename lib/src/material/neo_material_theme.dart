// Flutter 3.50 deprecates package:flutter/material.dart for the
// material_ui package; the bridge keeps it while it supports Flutter 3.35.
// ignore_for_file: deprecated_member_use, migrate_design_widgets

import 'package:flutter/material.dart';
import 'package:neobrutalism/src/material/neo_material_border.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';
import 'package:neobrutalism/src/theme/neo_theme_data.dart';

/// Carries a [NeoThemeData] in a Material [ThemeData], so that
/// [NeoMaterialBridge] finds the kit's theme under the app's, and both
/// change, and animate, together.
@immutable
class NeoMaterialThemeExtension
    extends ThemeExtension<NeoMaterialThemeExtension> {
  /// Creates the extension.
  const NeoMaterialThemeExtension(this.data);

  /// The kit's theme.
  final NeoThemeData data;

  @override
  NeoMaterialThemeExtension copyWith({NeoThemeData? data}) =>
      NeoMaterialThemeExtension(data ?? this.data);

  @override
  NeoMaterialThemeExtension lerp(
    covariant NeoMaterialThemeExtension? other,
    double t,
  ) => other == null
      ? this
      : NeoMaterialThemeExtension(NeoThemeData.lerp(data, other.data, t));
}

/// Puts the kit's theme under a Material app's: the [NeoThemeData] of the
/// [ThemeData] above, as `toMaterialTheme` stores it, for the kit's
/// widgets below.
///
/// ```dart
/// MaterialApp(
///   theme: NeoThemeData.light().toMaterialTheme(),
///   darkTheme: NeoThemeData.dark().toMaterialTheme(),
///   builder: NeoMaterialBridge.builder,
///   home: ...,
/// )
/// ```
///
/// A theme without one gives the kit's light or dark theme, after its
/// brightness.
class NeoMaterialBridge extends StatelessWidget {
  /// Creates the bridge.
  const NeoMaterialBridge({required this.child, super.key});

  /// What the kit's theme is for.
  final Widget child;

  /// For `MaterialApp.builder`: wraps the app's pages.
  static Widget builder(BuildContext context, Widget? child) =>
      NeoMaterialBridge(child: child ?? const SizedBox.shrink());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data =
        theme.extension<NeoMaterialThemeExtension>()?.data ??
        (theme.brightness == Brightness.dark
            ? NeoThemeData.dark()
            : NeoThemeData.light());
    return NeoTheme(data: data, child: child);
  }
}

/// Turns the kit's theme into Material's.
extension NeoMaterialTheme on NeoThemeData {
  /// A Material theme in the kit's look, for the Material widgets of an
  /// app that uses the kit: its colors as the color scheme, its type as
  /// the text theme, and thick borders, hard shadows and no ripples on
  /// the buttons, cards, fields, dialogs, menus and the rest. The theme
  /// carries this one too, for [NeoMaterialBridge].
  ///
  /// Material's widgets keep their own behavior: a button pressed loses
  /// its shadow rather than moving into it.
  ThemeData toMaterialTheme() {
    final c = colors;
    final m = metrics;
    final s = spacing;
    final t = typography;
    final dark = c.brightness == Brightness.dark;
    final muted = Color.lerp(c.surface, c.border, 0.3)!;
    final side = BorderSide(color: c.border, width: m.borderWidth);
    final box = NeoMaterialBorder(side: side, radius: m.radius);
    final raised = box.copyWith(
      shadowColor: c.shadow,
      shadowOffset: m.shadowOffset,
    );
    final small = box.copyWith(
      shadowColor: c.shadow,
      shadowOffset: m.shadowOffsetSmall,
    );
    final lifted =
        m.shadowOffset +
        Offset(m.shadowOffset.dx.sign * 2, m.shadowOffset.dy.sign * 2);
    final radius = BorderRadius.circular(m.radius);
    final noOverlay = WidgetStateProperty.all<Color?>(const Color(0x00000000));

    ColorScheme scheme() => ColorScheme(
      brightness: c.brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.primary,
      onPrimaryContainer: c.onPrimary,
      secondary: c.accent,
      onSecondary: c.onAccent,
      secondaryContainer: c.accent,
      onSecondaryContainer: c.onAccent,
      tertiary: c.warning,
      onTertiary: c.onWarning,
      tertiaryContainer: c.warning,
      onTertiaryContainer: c.onWarning,
      error: c.danger,
      onError: c.onDanger,
      errorContainer: c.danger,
      onErrorContainer: c.onDanger,
      surface: c.surface,
      onSurface: c.onSurface,
      onSurfaceVariant: c.onSurfaceMuted,
      surfaceDim: c.background,
      surfaceBright: c.surface,
      surfaceContainerLowest: c.surface,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surface,
      surfaceContainerHighest: c.background,
      outline: c.border,
      outlineVariant: muted,
      shadow: c.shadow,
      scrim: c.scrim,
      inverseSurface: c.inverse,
      onInverseSurface: c.onInverse,
      inversePrimary: c.accent,
      surfaceTint: const Color(0x00000000),
    );

    // A button in the kit's look: its colors, bordered, with a hard
    // shadow that grows on hover and goes on press; off, it lies flat.
    ButtonStyle button(
      Color background,
      Color foreground, {
      bool flat = false,
    }) => ButtonStyle(
      backgroundColor: WidgetStateProperty.fromMap({
        WidgetState.disabled: c.disabled,
        WidgetState.any: background,
      }),
      foregroundColor: WidgetStateProperty.fromMap({
        WidgetState.disabled: c.onDisabled,
        WidgetState.any: foreground,
      }),
      overlayColor: noOverlay,
      elevation: const WidgetStatePropertyAll(0),
      shadowColor: const WidgetStatePropertyAll(Color(0x00000000)),
      textStyle: WidgetStatePropertyAll(t.button),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: s.md, vertical: s.sm),
      ),
      minimumSize: WidgetStatePropertyAll(Size(m.minTapTarget, m.minTapTarget)),
      side: WidgetStatePropertyAll(side),
      shape: WidgetStateProperty.fromMap({
        WidgetState.disabled | WidgetState.pressed: box,
        WidgetState.hovered: flat ? box : raised.copyWith(shadowOffset: lifted),
        WidgetState.any: flat ? box : raised,
      }),
      splashFactory: NoSplash.splashFactory,
    );

    final focusRing = BorderSide(color: c.focus, width: m.focusRingWidth);
    final textTheme = TextTheme(
      displayLarge: t.display,
      displayMedium: t.display,
      displaySmall: t.display,
      headlineLarge: t.headline,
      headlineMedium: t.headline,
      headlineSmall: t.headline,
      titleLarge: t.title,
      titleMedium: t.bodyStrong,
      titleSmall: t.label,
      bodyLarge: t.body,
      bodyMedium: t.body,
      bodySmall: t.caption,
      labelLarge: t.button,
      labelMedium: t.label,
      labelSmall: t.caption,
    );

    return ThemeData(
      brightness: c.brightness,
      colorScheme: scheme(),
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      cardColor: c.surface,
      dividerColor: c.border,
      disabledColor: c.onDisabled,
      focusColor: c.focus.withValues(alpha: 0.24),
      hoverColor: const Color(0x00000000),
      highlightColor: const Color(0x00000000),
      splashColor: const Color(0x00000000),
      splashFactory: NoSplash.splashFactory,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      fontFamily: t.body.fontFamily,
      iconTheme: IconThemeData(color: c.onSurface, size: m.iconSize),
      extensions: [NeoMaterialThemeExtension(this)],
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.onSurface,
        selectionColor: c.accent.withValues(alpha: dark ? 0.5 : 0.7),
        selectionHandleColor: c.primary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: button(c.primary, c.onPrimary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: button(c.accent, c.onAccent),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: button(c.surface, c.onSurface),
      ),
      textButtonTheme: TextButtonThemeData(
        style: button(const Color(0x00000000), c.onBackground, flat: true)
            .copyWith(
              side: const WidgetStatePropertyAll(BorderSide.none),
              backgroundColor: const WidgetStatePropertyAll(Color(0x00000000)),
              foregroundColor: WidgetStateProperty.fromMap({
                WidgetState.disabled: c.onDisabled,
                WidgetState.hovered | WidgetState.pressed: c.primary,
                WidgetState.any: c.onBackground,
              }),
              textStyle: WidgetStatePropertyAll(
                t.button.copyWith(
                  decoration: TextDecoration.underline,
                  decorationThickness: 2,
                ),
              ),
              shape: WidgetStatePropertyAll(
                box.copyWith(side: BorderSide.none),
              ),
            ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          overlayColor: noOverlay,
          foregroundColor: WidgetStateProperty.fromMap({
            WidgetState.disabled: c.onDisabled,
            WidgetState.hovered | WidgetState.pressed: c.primary,
            WidgetState.any: c.onSurface,
          }),
          minimumSize: WidgetStatePropertyAll(
            Size(m.minTapTarget, m.minTapTarget),
          ),
          shape: WidgetStateProperty.fromMap({
            WidgetState.focused: box.copyWith(side: focusRing),
            WidgetState.any: box.copyWith(side: BorderSide.none),
          }),
          splashFactory: NoSplash.splashFactory,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        disabledElevation: 0,
        splashColor: const Color(0x00000000),
        shape: raised,
        extendedTextStyle: t.button,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        shadowColor: const Color(0x00000000),
        surfaceTintColor: const Color(0x00000000),
        shape: raised,
        margin: EdgeInsets.fromLTRB(
          s.xxs,
          s.xxs,
          s.xxs + m.shadowOffset.dx.abs(),
          s.xxs + m.shadowOffset.dy.abs(),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: EdgeInsets.all(s.sm),
        labelStyle: t.label.copyWith(color: c.onSurface),
        floatingLabelStyle: t.label.copyWith(color: c.onSurface),
        hintStyle: t.body.copyWith(color: c.onSurfaceMuted),
        helperStyle: t.caption.copyWith(color: c.onSurfaceMuted),
        errorStyle: t.caption.copyWith(color: c.dangerText),
        border: OutlineInputBorder(borderRadius: radius, borderSide: side),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: side,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: side.copyWith(color: c.focus),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: side.copyWith(color: c.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: side.copyWith(color: c.danger),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: side.copyWith(color: c.onDisabled),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        elevation: 0,
        shadowColor: const Color(0x00000000),
        surfaceTintColor: const Color(0x00000000),
        shape: raised,
        titleTextStyle: t.headline.copyWith(color: c.onSurface),
        contentTextStyle: t.body.copyWith(color: c.onSurface),
        barrierColor: c.scrim,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBackgroundColor: c.surface,
        elevation: 0,
        modalElevation: 0,
        shadowColor: const Color(0x00000000),
        surfaceTintColor: const Color(0x00000000),
        shape: box,
        modalBarrierColor: c.scrim,
        dragHandleColor: c.border,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.onBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: const Color(0x00000000),
        shape: Border(bottom: side),
        titleTextStyle: t.title.copyWith(color: c.onBackground),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.fromMap({
          WidgetState.disabled: c.disabled,
          WidgetState.selected: c.primary,
          WidgetState.any: c.surface,
        }),
        checkColor: WidgetStatePropertyAll(c.onPrimary),
        side: side,
        shape: RoundedRectangleBorder(borderRadius: radius),
        overlayColor: noOverlay,
        splashRadius: 0,
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.fromMap({
          WidgetState.disabled: c.onDisabled,
          WidgetState.selected: c.primary,
          WidgetState.any: c.border,
        }),
        overlayColor: noOverlay,
        splashRadius: 0,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.fromMap({
          WidgetState.disabled: c.onDisabled,
          WidgetState.selected: c.onPrimary,
          WidgetState.any: c.border,
        }),
        trackColor: WidgetStateProperty.fromMap({
          WidgetState.disabled: c.disabled,
          WidgetState.selected: c.primary,
          WidgetState.any: c.surface,
        }),
        trackOutlineColor: WidgetStatePropertyAll(c.border),
        trackOutlineWidth: WidgetStatePropertyAll(m.borderWidth),
        overlayColor: noOverlay,
        splashRadius: 0,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surface,
        selectedColor: c.accent,
        disabledColor: c.disabled,
        checkmarkColor: c.onAccent,
        // Chips resolve a state color in their label's style.
        labelStyle: t.label.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? c.onDisabled
                : states.contains(WidgetState.selected)
                ? c.onAccent
                : c.onSurface,
          ),
        ),
        secondaryLabelStyle: t.label.copyWith(color: c.onAccent),
        side: side,
        shape: RoundedRectangleBorder(borderRadius: radius),
        elevation: 0,
        pressElevation: 0,
        shadowColor: const Color(0x00000000),
        surfaceTintColor: const Color(0x00000000),
      ),
      dividerTheme: DividerThemeData(
        color: c.border,
        thickness: m.borderWidthThin,
        space: s.md,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.onSurface,
        textColor: c.onSurface,
        titleTextStyle: t.bodyStrong.copyWith(color: c.onSurface),
        subtitleTextStyle: t.caption.copyWith(color: c.onSurfaceMuted),
        selectedColor: c.onAccent,
        selectedTileColor: c.accent,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primary,
        linearTrackColor: c.surface,
        circularTrackColor: muted,
        linearMinHeight: 12,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: c.primary,
        inactiveTrackColor: muted,
        thumbColor: c.accent,
        overlayColor: const Color(0x00000000),
        valueIndicatorColor: c.inverse,
        valueIndicatorTextStyle: t.label.copyWith(color: c.onInverse),
        trackHeight: 8,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.inverse,
        contentTextStyle: t.body.copyWith(color: c.onInverse),
        actionTextColor: c.accent,
        elevation: 0,
        shape: small,
        behavior: SnackBarBehavior.floating,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.inverse,
          border: Border.all(color: c.border, width: m.borderWidthThin),
          borderRadius: radius,
        ),
        textStyle: t.caption.copyWith(color: c.onInverse),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        elevation: 0,
        shadowColor: const Color(0x00000000),
        surfaceTintColor: const Color(0x00000000),
        indicatorColor: c.accent,
        indicatorShape: box,
        overlayColor: noOverlay,
        labelTextStyle: WidgetStatePropertyAll(
          t.title.copyWith(fontSize: 12, height: 1.2, color: c.onSurface),
        ),
        iconTheme: WidgetStateProperty.fromMap({
          WidgetState.selected: IconThemeData(color: c.onAccent),
          WidgetState.any: IconThemeData(color: c.onSurface),
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: c.onBackground,
        unselectedLabelColor: c.onSurfaceMuted,
        labelStyle: t.title,
        unselectedLabelStyle: t.title,
        indicatorColor: c.primary,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: c.primary, width: 5),
        ),
        dividerColor: c.border,
        dividerHeight: m.borderWidth,
        overlayColor: noOverlay,
        splashFactory: NoSplash.splashFactory,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        elevation: 0,
        shadowColor: const Color(0x00000000),
        surfaceTintColor: const Color(0x00000000),
        shape: small,
        textStyle: t.bodyStrong.copyWith(color: c.onSurface),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(c.surface),
          elevation: const WidgetStatePropertyAll(0),
          shadowColor: const WidgetStatePropertyAll(Color(0x00000000)),
          surfaceTintColor: const WidgetStatePropertyAll(Color(0x00000000)),
          shape: WidgetStatePropertyAll(small),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: c.surface,
        elevation: 0,
        shadowColor: const Color(0x00000000),
        surfaceTintColor: const Color(0x00000000),
        shape: raised,
        headerBackgroundColor: c.accent,
        headerForegroundColor: c.onAccent,
        headerHeadlineStyle: t.headline,
        dayShape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: radius),
        ),
        todayBorder: side,
        dayOverlayColor: noOverlay,
        yearOverlayColor: noOverlay,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: c.surface,
        elevation: 0,
        shape: raised,
        hourMinuteShape: RoundedRectangleBorder(
          borderRadius: radius,
          side: side,
        ),
        dayPeriodShape: RoundedRectangleBorder(
          borderRadius: radius,
          side: side,
        ),
        dayPeriodBorderSide: side,
        dialBackgroundColor: c.background,
        dialHandColor: c.primary,
      ),
    );
  }
}
