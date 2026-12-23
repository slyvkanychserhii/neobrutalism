import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:neobrutalism/src/theme/neo_theme.dart';

/// The magnifier over the text under a finger that moves the cursor or a
/// selection handle: a box of the kit, bordered, with a hard shadow.
///
/// It follows Material's magnifier of Android: above the line, tracking the
/// finger along it, kept on screen and pointing inside the field. A field
/// uses it through [NeoTextMagnifier.configuration].
class NeoTextMagnifier extends StatefulWidget {
  /// Creates a magnifier that follows [magnifierInfo].
  const NeoTextMagnifier({required this.magnifierInfo, super.key});

  /// The magnifier on touch platforms (Android and iOS), none elsewhere, as
  /// Flutter's own fields have it. iOS shows the handles in it, as there.
  static TextMagnifierConfiguration get configuration =>
      TextMagnifierConfiguration(
        shouldDisplayHandlesInMagnifier:
            defaultTargetPlatform == TargetPlatform.iOS,
        magnifierBuilder: (context, controller, magnifierInfo) {
          switch (defaultTargetPlatform) {
            case TargetPlatform.android:
            case TargetPlatform.iOS:
              return NeoTextMagnifier(magnifierInfo: magnifierInfo);
            case TargetPlatform.fuchsia:
            case TargetPlatform.linux:
            case TargetPlatform.macOS:
            case TargetPlatform.windows:
              return null;
          }
        },
      );

  /// The size of the lens, border included.
  static const Size size = Size(96, 44);

  /// How much it magnifies.
  static const double magnification = 1.25;

  /// The gap between the lens and the middle of the line it shows.
  static const double gap = 22;

  /// How long it takes to jump to another line.
  static const Duration lineJumpDuration = Duration(milliseconds: 70);

  /// Where the text being moved is: the line, the caret, the finger.
  final ValueNotifier<MagnifierInfo> magnifierInfo;

  @override
  State<NeoTextMagnifier> createState() => _NeoTextMagnifierState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<ValueNotifier<MagnifierInfo>>(
        'magnifierInfo',
        magnifierInfo,
      ),
    );
  }
}

class _NeoTextMagnifierState extends State<NeoTextMagnifier> {
  // Null only before the first build, so it does not animate in.
  Offset? _position;
  Offset _focalShift = Offset.zero;
  // While set, a jump between lines animates.
  Timer? _jumpTimer;

  @override
  void initState() {
    super.initState();
    widget.magnifierInfo.addListener(_place);
  }

  @override
  void didUpdateWidget(NeoTextMagnifier oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.magnifierInfo != widget.magnifierInfo) {
      oldWidget.magnifierInfo.removeListener(_place);
      widget.magnifierInfo.addListener(_place);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _place();
  }

  @override
  void dispose() {
    widget.magnifierInfo.removeListener(_place);
    _jumpTimer?.cancel();
    super.dispose();
  }

  void _place() {
    const size = NeoTextMagnifier.size;
    final info = widget.magnifierInfo.value;
    final screen = Offset.zero & MediaQuery.sizeOf(context);

    // Above the middle of the line, following the finger within the line.
    final x = clampDouble(
      info.globalGesturePosition.dx,
      info.currentLineBoundaries.left,
      info.currentLineBoundaries.right,
    );
    final natural =
        Offset(x, info.caretRect.center.dy) -
            Offset(size.width / 2, size.height + NeoTextMagnifier.gap) &
        size;
    final rect = MagnifierController.shiftWithinBounds(
      bounds: screen,
      rect: natural,
    );

    // Point inside the field, however the lens was moved.
    final inset = size.width / 2 / NeoTextMagnifier.magnification;
    final focusX = info.fieldBounds.width < inset * 2
        ? info.fieldBounds.center.dx
        : clampDouble(
            rect.center.dx,
            info.fieldBounds.left + inset,
            info.fieldBounds.right - inset,
          );

    var jump = _jumpTimer;
    if (_position != null && rect.top != _position!.dy) {
      _jumpTimer?.cancel();
      jump = Timer(NeoTextMagnifier.lineJumpDuration, () {
        if (mounted) setState(() => _jumpTimer = null);
      });
    }
    setState(() {
      _position = rect.topLeft;
      _jumpTimer = jump;
      _focalShift = Offset(focusX - rect.center.dx, natural.top - rect.top);
    });
  }

  @override
  Widget build(BuildContext context) {
    final neo = NeoTheme.of(context);
    const size = NeoTextMagnifier.size;
    return AnimatedPositioned(
      left: _position!.dx,
      top: _position!.dy,
      duration: _jumpTimer != null
          ? NeoTextMagnifier.lineJumpDuration
          : Duration.zero,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          RawMagnifier(
            size: size,
            magnificationScale: NeoTextMagnifier.magnification,
            focalPointOffset:
                _focalShift + Offset(0, NeoTextMagnifier.gap + size.height / 2),
            decoration: MagnifierDecoration(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(neo.metrics.radius),
              ),
            ),
          ),
          // Drawn after the lens, which magnifies only what lies under it.
          IgnorePointer(
            child: CustomPaint(
              size: size,
              painter: _FramePainter(
                borderColor: neo.colors.border,
                shadowColor: neo.colors.shadow,
                borderWidth: neo.metrics.borderWidth,
                radius: neo.metrics.radius,
                shadowOffset: neo.metrics.shadowOffsetSmall,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The border of the lens and its hard shadow, which stays out of the lens.
class _FramePainter extends CustomPainter {
  const _FramePainter({
    required this.borderColor,
    required this.shadowColor,
    required this.borderWidth,
    required this.radius,
    required this.shadowOffset,
  });

  final Color borderColor;
  final Color shadowColor;
  final double borderWidth;
  final double radius;
  final Offset shadowOffset;

  @override
  void paint(Canvas canvas, Size size) {
    final lens = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(lens.outerRect.inflate(shadowOffset.distance + 1))
          ..addRRect(lens),
      )
      ..drawRRect(lens.shift(shadowOffset), Paint()..color = shadowColor)
      ..restore()
      ..drawDRRect(
        lens,
        lens.deflate(borderWidth),
        Paint()..color = borderColor,
      );
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) =>
      borderColor != oldDelegate.borderColor ||
      shadowColor != oldDelegate.shadowColor ||
      borderWidth != oldDelegate.borderWidth ||
      radius != oldDelegate.radius ||
      shadowOffset != oldDelegate.shadowOffset;
}
