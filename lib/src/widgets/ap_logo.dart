import 'package:material_ui/material_ui.dart';

import '../theme/ap_drawer_theme.dart';

/// The `ap_drawer` mark: a rounded tile with a menu column and a page card
/// tilting away from it, optionally followed by a wordmark.
///
/// Colors come from the surrounding [ApDrawerTheme], so the logo follows your
/// brand palette.
class ApLogo extends StatelessWidget {
  /// Creates a logo.
  const ApLogo({
    this.size = 40,
    this.showWordmark = true,
    this.wordmark = 'ap_drawer',
    super.key,
  });

  /// Width and height of the mark.
  final double size;

  /// Whether the [wordmark] is shown next to the mark.
  final bool showWordmark;

  /// Text shown next to the mark. The part before the first underscore is
  /// drawn bold.
  final String wordmark;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    final split = wordmark.indexOf('_');
    final strong = split < 0 ? wordmark : wordmark.substring(0, split);
    final light = split < 0 ? '' : wordmark.substring(split);

    final mark = CustomPaint(
      size: Size.square(size),
      painter: _LogoPainter(
        primary: theme.primaryColor,
        accent: theme.accentColor,
        onPrimary: theme.onPrimaryColor,
      ),
    );

    return Semantics(
      label: wordmark,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            mark,
            if (showWordmark) ...<Widget>[
              SizedBox(width: size * 0.25),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    children: <InlineSpan>[
                      TextSpan(
                        text: strong,
                        style: theme.textStyle(
                          fontSize: size * 0.4,
                          fontWeight: FontWeight.w900,
                          color: theme.primaryColor,
                          letterSpacing: -0.2,
                        ),
                      ),
                      TextSpan(
                        text: light,
                        style: theme.textStyle(
                          fontSize: size * 0.4,
                          color: theme.mutedTextColor,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter({
    required this.primary,
    required this.accent,
    required this.onPrimary,
  });

  final Color primary;
  final Color accent;
  final Color onPrimary;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // Tile
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(w * 0.28)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color.lerp(primary, onPrimary, 0.22)!, primary],
        ).createShader(rect),
    );

    // Menu column
    final bars = Paint()..color = accent;
    const widths = <double>[0.2, 0.15, 0.2];
    for (var i = 0; i < widths.length; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            w * 0.17,
            h * (0.3 + i * 0.17),
            w * widths[i],
            h * 0.075,
          ),
          Radius.circular(h * 0.04),
        ),
        bars,
      );
    }

    // Page card, tilted away from the menu
    canvas
      ..save()
      ..translate(w * 0.66, h * 0.5)
      ..rotate(-0.12);
    final card = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: w * 0.44, height: h * 0.62),
      Radius.circular(w * 0.1),
    );
    canvas
      ..drawShadow(Path()..addRRect(card), const Color(0xFF000000), 4, true)
      ..drawRRect(card, Paint()..color = const Color(0xFFFFFFFF))
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-w * 0.14, -h * 0.2, w * 0.28, h * 0.07),
          Radius.circular(h * 0.035),
        ),
        Paint()..color = accent,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-w * 0.14, -h * 0.06, w * 0.28, h * 0.05),
          Radius.circular(h * 0.025),
        ),
        Paint()..color = primary.withValues(alpha: 0.18),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-w * 0.14, h * 0.04, w * 0.18, h * 0.05),
          Radius.circular(h * 0.025),
        ),
        Paint()..color = primary.withValues(alpha: 0.18),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) =>
      oldDelegate.primary != primary ||
      oldDelegate.accent != accent ||
      oldDelegate.onPrimary != onPrimary;
}
