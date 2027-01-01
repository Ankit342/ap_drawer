import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Maximum content width before centering on large screens.
const double kContentMaxWidth = 1160;

/// Below this width the layout switches to compact/mobile spacing.
const double kCompactBreakpoint = 640;

/// Below this width secondary top bar icons collapse.
const double kTinyBreakpoint = 420;

/// Whether the viewport is compact (phone-sized).
bool isCompact(BuildContext context) =>
    MediaQuery.sizeOf(context).width < kCompactBreakpoint;

/// Responsive page padding with bottom clearance for the curved bottom bar.
EdgeInsets pagePadding(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  final side = math.max(20.0, (width - kContentMaxWidth) / 2);
  return EdgeInsets.fromLTRB(side, 24, side, 128);
}
