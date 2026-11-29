import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Widest the page content grows before it is centered.
const double kContentMaxWidth = 960;

/// Below this width the demo switches to its compact layout.
const double kCompactBreakpoint = 560;

/// Below this width the search action is hidden from the top bar.
const double kTinyBreakpoint = 420;

/// Whether the screen is narrow, as on most phones.
bool isCompact(BuildContext context) =>
    MediaQuery.sizeOf(context).width < kCompactBreakpoint;

/// Page padding that keeps content centered on wide screens and leaves room
/// for the bottom bar.
EdgeInsets pagePadding(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  final side = math.max(20.0, (width - kContentMaxWidth) / 2);
  return EdgeInsets.fromLTRB(side, 20, side, 124);
}
