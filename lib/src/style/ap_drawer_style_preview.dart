import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/ap_drawer.dart';
import '../theme/ap_drawer_theme.dart';
import 'ap_drawer_style_info.dart';

/// A looping miniature of the real drawer transition for [style].
///
/// The animation mirrors the geometry used by `ApDrawer`, with the menu
/// opening on the right-hand side, and takes its colors from the surrounding
/// [ApDrawerTheme].
class ApDrawerStylePreview extends StatefulWidget {
  /// Creates a preview of [style].
  const ApDrawerStylePreview({required this.style, super.key});

  /// The transition to demonstrate.
  final ApDrawerStyle style;

  @override
  State<ApDrawerStylePreview> createState() => _ApDrawerStylePreviewState();
}

class _ApDrawerStylePreviewState extends State<ApDrawerStylePreview>
    with SingleTickerProviderStateMixin {
  static const double _cubeAngle = 0.85;
  static const double _sign = -1; // the menu opens from the right

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double get _minScale => widget.style.recommendedMinScale;

  Matrix4 _pageMatrix(double p, double w, double persp) {
    final dx = _sign * w * 0.66 * p;
    final s = 1 - (1 - _minScale) * p;

    if (widget.style == ApDrawerStyle.slide ||
        widget.style == ApDrawerStyle.parallax ||
        widget.style == ApDrawerStyle.stack) {
      return Matrix4.identity()
        ..scaleByDouble(s, s, 1, 1)
        ..translateByDouble(dx, 0, 0, 1);
    }

    if (widget.style == ApDrawerStyle.pivot) {
      return Matrix4.translationValues(dx * 0.8, 0, 0)
          .multiplied(Matrix4.rotationZ(_sign * 0.24 * p))
          .multiplied(Matrix4.diagonal3Values(s, s, 1));
    }

    const hinge = -_sign;
    final rotation = Matrix4.identity();
    switch (widget.style) {
      case ApDrawerStyle.slide:
      case ApDrawerStyle.parallax:
      case ApDrawerStyle.stack:
      case ApDrawerStyle.pivot:
      case ApDrawerStyle.none:
      case ApDrawerStyle.glass:
      case ApDrawerStyle.reveal:
      case ApDrawerStyle.liquid:
      case ApDrawerStyle.fold:
      case ApDrawerStyle.wipe:
        break;
      case ApDrawerStyle.tilt:
        rotation.rotateY(hinge * 0.5 * p);
      case ApDrawerStyle.cube:
        rotation.rotateY(hinge * _cubeAngle * p);
      case ApDrawerStyle.door:
        rotation.rotateY(hinge * 0.9 * p);
      case ApDrawerStyle.float:
        rotation
          ..rotateZ(hinge * 0.06 * p)
          ..rotateY(hinge * 0.3 * p);
    }

    final perspective = Matrix4.identity()..setEntry(3, 2, persp);
    return Matrix4.translationValues(dx, 0, 0)
        .multiplied(perspective)
        .multiplied(rotation)
        .multiplied(Matrix4.diagonal3Values(s, s, 1));
  }

  Matrix4 _menuMatrix(double p, double menuW, double persp) {
    final inv = 1 - p;
    final perspective = Matrix4.identity()..setEntry(3, 2, persp);

    if (widget.style == ApDrawerStyle.cube) {
      final s = 1 - (1 - _minScale) * p;
      return Matrix4.translationValues(-_sign * menuW * inv, 0, 0)
          .multiplied(perspective)
          .multiplied(Matrix4.identity()..rotateY(_sign * _cubeAngle * inv))
          .multiplied(Matrix4.diagonal3Values(s, s, 1));
    }

    if (widget.style == ApDrawerStyle.parallax) {
      return Matrix4.translationValues(-_sign * menuW * 0.35 * inv, 0, 0);
    }

    final m = perspective;
    switch (widget.style) {
      case ApDrawerStyle.tilt:
      case ApDrawerStyle.float:
      case ApDrawerStyle.pivot:
        m
          ..translateByDouble(-_sign * menuW * 0.3 * inv, 0, 0, 1)
          ..scaleByDouble(0.9 + 0.1 * p, 0.9 + 0.1 * p, 1, 1);
      case ApDrawerStyle.door:
        m
          ..translateByDouble(-_sign * menuW * 0.15 * inv, 0, 0, 1)
          ..rotateY(_sign * inv * 0.5)
          ..scaleByDouble(0.92 + 0.08 * p, 0.92 + 0.08 * p, 1, 1);
      case ApDrawerStyle.slide:
      case ApDrawerStyle.parallax:
      case ApDrawerStyle.stack:
      case ApDrawerStyle.cube:
      case ApDrawerStyle.none:
      case ApDrawerStyle.glass:
      case ApDrawerStyle.reveal:
      case ApDrawerStyle.liquid:
      case ApDrawerStyle.fold:
      case ApDrawerStyle.wipe:
        break;
    }
    return m;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);

    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        return ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: DecoratedBox(
            decoration: BoxDecoration(color: theme.tileHoverColor),
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                // Hold briefly at both ends of the loop.
                final t = ((_c.value - 0.12) / 0.76).clamp(0.0, 1.0);
                final p = Curves.easeInOutCubic.transform(t);
                return widget.style.isOverlay
                    ? _overlayStage(theme, w, p)
                    : _transformStage(theme, w, p);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _transformStage(ApDrawerTheme theme, double w, double p) {
    if (widget.style == ApDrawerStyle.fold) {
      return _foldStage(theme, w, p);
    }
    final menuW = w * 0.66;
    // The real perspective is tuned for a ~400px screen.
    final persp = 0.0012 * (400 / w);
    final isCube = widget.style == ApDrawerStyle.cube;
    final menuAlign = isCube || widget.style == ApDrawerStyle.door
        ? Alignment.centerLeft
        : Alignment.center;
    final style = widget.style;
    final pageAlign = switch (style) {
      ApDrawerStyle.tilt ||
      ApDrawerStyle.cube ||
      ApDrawerStyle.door ||
      ApDrawerStyle.float => Alignment.centerRight,
      ApDrawerStyle.pivot => Alignment.bottomRight,
      _ => Alignment.center,
    };
    final menuOpacity = isCube
        ? (p * 3)
        : (style == ApDrawerStyle.parallax || style == ApDrawerStyle.stack)
        ? 1.0
        : (p * 1.6);

    return Stack(
      children: <Widget>[
        Align(
          alignment: Alignment.centerRight,
          child: Opacity(
            opacity: menuOpacity.clamp(0.0, 1.0).toDouble(),
            child: Transform(
              alignment: menuAlign,
              transform: _menuMatrix(p, menuW, persp),
              child: SizedBox(
                width: menuW,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    color: isCube
                        ? const Color(0xFF000000)
                              .withValues(alpha: 0.2 * (1 - p))
                        : const Color(0x00000000),
                  ),
                  child: _MenuFace(theme: theme),
                ),
              ),
            ),
          ),
        ),
        if (style == ApDrawerStyle.stack)
          for (var depth = 2; depth >= 1; depth--)
            Transform(
              alignment: Alignment.center,
              transform:
                  Matrix4.translationValues(_sign * 10.0 * depth * p, 0, 0)
                      .multiplied(_pageMatrix(p, w, persp))
                      .multiplied(
                        Matrix4.diagonal3Values(
                          1 - 0.06 * depth * p,
                          1 - 0.06 * depth * p,
                          1,
                        ),
                      ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color.alphaBlend(
                    const Color(0xFF000000).withValues(alpha: 0.07 * depth),
                    theme.surfaceColor,
                  ),
                  borderRadius: BorderRadius.circular(6 + 8 * p),
                ),
                child: const SizedBox.expand(),
              ),
            ),
        Transform(
          alignment: pageAlign,
          transform: _pageMatrix(p, w, persp),
          child: _PageFace(
            theme: theme,
            width: w,
            radius: 6 + 8 * p,
            shade: isCube ? 0.2 * p : 0,
          ),
        ),
      ],
    );
  }

  /// A miniature of the fold: a two-panel menu whose crease recedes, with the
  /// accent color showing through the notches, and the page pushed aside.
  Widget _foldStage(ApDrawerTheme theme, double w, double p) {
    final menuW = w * 0.66;
    final persp = 0.0012 * (400 / w);
    final segment = menuW / 2;
    final theta = (math.pi / 2) * (1 - p);
    final depth = 1 + persp * segment * math.sin(theta);
    final boxWidth = segment * math.cos(theta) / depth;

    final face = DecoratedBox(
      decoration: BoxDecoration(color: theme.surfaceColor),
      child: _MenuFace(theme: theme),
    );

    Widget half({required bool left}) {
      final pivot = left ? Alignment.centerLeft : Alignment.centerRight;
      return SizedBox(
        width: boxWidth,
        child: OverflowBox(
          minWidth: segment,
          maxWidth: segment,
          alignment: pivot,
          child: Transform(
            alignment: pivot,
            transform: Matrix4.identity()
              ..setEntry(3, 2, persp)
              ..rotateY(left ? -theta : theta),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                color: const Color(0xFF000000)
                    .withValues(alpha: (left ? 0.08 : 0.3) * (1 - p)),
              ),
              child: ClipRect(
                child: Align(
                  alignment: pivot,
                  widthFactor: 0.5,
                  child: SizedBox(width: menuW, child: face),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Stack(
      children: <Widget>[
        Positioned.fill(child: ColoredBox(color: theme.accentColor)),
        Align(
          alignment: Alignment.centerRight,
          child: p >= 0.999
              ? SizedBox(width: menuW, child: face)
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[half(left: true), half(left: false)],
                ),
        ),
        Transform.translate(
          offset: Offset(_sign * 2 * boxWidth, 0),
          child: _PageFace(theme: theme, width: w, radius: 0, shade: 0),
        ),
      ],
    );
  }

  Widget _overlayStage(ApDrawerTheme theme, double w, double p) {
    final panelW = w * 0.66;
    final style = widget.style;
    const black = Color(0xFF000000);
    const white = Color(0xFFFFFFFF);
    const radius = BorderRadius.horizontal(left: Radius.circular(10));

    Widget panel;
    if (style == ApDrawerStyle.glass) {
      panel = Padding(
        padding: const EdgeInsets.all(5),
        child: Transform.translate(
          offset: Offset(panelW * (1 - p), 0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Color.alphaBlend(
                    white.withValues(alpha: 0.4),
                    theme.surfaceColor,
                  ).withValues(alpha: 0.9 * p),
                  theme.surfaceColor.withValues(alpha: 0.7 * p),
                ],
              ),
              border: Border.all(color: white.withValues(alpha: 0.5 * p)),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: black.withValues(alpha: 0.18 * p),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Opacity(
              opacity: p,
              child: _MenuFace(theme: theme),
            ),
          ),
        ),
      );
    } else if (style == ApDrawerStyle.wipe) {
      panel = ClipPath(
        clipper: _PreviewWipe(progress: p),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.surfaceColor,
            borderRadius: radius,
          ),
          child: _MenuFace(theme: theme),
        ),
      );
    } else if (style == ApDrawerStyle.liquid) {
      panel = ClipPath(
        clipper: _PreviewLiquid(progress: p),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.surfaceColor,
            borderRadius: radius,
          ),
          child: _MenuFace(theme: theme),
        ),
      );
    } else if (style == ApDrawerStyle.reveal) {
      final t = Curves.easeOutCubic.transform(p);
      panel = ClipPath(
        clipper: _PreviewReveal(center: Offset(panelW - 10, 12), progress: t),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.surfaceColor,
            borderRadius: radius,
          ),
          child: _MenuFace(theme: theme),
        ),
      );
    } else {
      panel = Transform.translate(
        offset: Offset(panelW * (1 - p), 0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.surfaceColor,
            borderRadius: radius,
            boxShadow: <BoxShadow>[
              BoxShadow(color: black.withValues(alpha: 0.2 * p), blurRadius: 8),
            ],
          ),
          child: _MenuFace(theme: theme),
        ),
      );
    }

    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: _PageFace(theme: theme, width: w, radius: 0, shade: 0),
        ),
        Positioned.fill(
          child: ColoredBox(
            color: black.withValues(
              alpha: (style == ApDrawerStyle.glass ? 0.14 : 0.28) * p,
            ),
          ),
        ),
        Positioned(top: 0, bottom: 0, right: 0, width: panelW, child: panel),
      ],
    );
  }
}

/// The miniature page: a header row, a hero block and some text lines.
class _PageFace extends StatelessWidget {
  const _PageFace({
    required this.theme,
    required this.width,
    required this.radius,
    required this.shade,
  });

  final ApDrawerTheme theme;
  final double width;
  final double radius;
  final double shade;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        color: const Color(0xFF000000).withValues(alpha: shade),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: theme.surfaceColor,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: theme.shadowColor.withValues(alpha: 0.18),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                _bar(theme.primaryColor, height: 6, width: 16),
                const Spacer(),
                _bar(theme.accentColor, height: 9, width: 9),
              ],
            ),
            const SizedBox(height: 8),
            _bar(theme.highlightColor, height: 30, radius: 6),
            const SizedBox(height: 8),
            for (var i = 0; i < 3; i++) ...<Widget>[
              _bar(
                theme.borderColor,
                height: 5,
                width: i == 2 ? width * 0.3 : null,
              ),
              const SizedBox(height: 6),
            ],
          ],
        ),
      ),
    );
  }

  Widget _bar(
    Color color, {
    required double height,
    double? width,
    double radius = 3,
  }) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// The miniature menu: a header block followed by four item rows.
class _MenuFace extends StatelessWidget {
  const _MenuFace({required this.theme});

  final ApDrawerTheme theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 22,
            decoration: BoxDecoration(
              color: theme.highlightColor,
              borderRadius: BorderRadius.circular(7),
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < 4; i++) ...<Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: theme.mutedTextColor.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Container(
                    height: 5,
                    decoration: BoxDecoration(
                      color: theme.mutedTextColor.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
          ],
        ],
      ),
    );
  }
}

/// Clips its child to a circle that grows from [center].
class _PreviewReveal extends CustomClipper<Path> {
  const _PreviewReveal({required this.center, required this.progress});

  final Offset center;
  final double progress;

  @override
  Path getClip(Size size) {
    final dx = math.max(center.dx, size.width - center.dx);
    final dy = math.max(center.dy, size.height - center.dy);
    final maxRadius = math.sqrt(dx * dx + dy * dy);
    return Path()
      ..addOval(Rect.fromCircle(center: center, radius: maxRadius * progress));
  }

  @override
  bool shouldReclip(_PreviewReveal oldClipper) =>
      oldClipper.progress != progress || oldClipper.center != center;
}

/// A liquid-edged reveal for a panel on the right.
class _PreviewLiquid extends CustomClipper<Path> {
  const _PreviewLiquid({required this.progress});

  final double progress;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final edge = w * (1 - progress);
    final bulge = w * 0.45 * math.sin(math.pi * progress);
    return Path()
      ..moveTo(w, 0)
      ..lineTo(edge, 0)
      ..quadraticBezierTo(edge - 2 * bulge, h * 0.5, edge, h)
      ..lineTo(w, h)
      ..close();
  }

  @override
  bool shouldReclip(_PreviewLiquid oldClipper) =>
      oldClipper.progress != progress;
}

/// A diagonal wipe reveal for a panel on the right.
class _PreviewWipe extends CustomClipper<Path> {
  const _PreviewWipe({required this.progress});

  final double progress;

  @override
  Path getClip(Size size) {
    final skew = math.min(size.height * 0.3, size.width);
    final top = (size.width + skew) * (1 - progress);
    final bottom = top - skew;
    return Path()
      ..moveTo(top, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(bottom, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_PreviewWipe oldClipper) => oldClipper.progress != progress;
}
