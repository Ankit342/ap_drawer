import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ap_drawer_theme.dart';

/// Edge from which [showApDrawer] slides in.
enum ApDrawerEdge {
  /// Left in LTR, right in RTL.
  start,

  /// Right in LTR, left in RTL.
  end,

  /// Top edge (dropdown sheet).
  top,

  /// Bottom edge (modal sheet).
  bottom,
}

/// Opens a modal drawer overlay from **any** [BuildContext] — no `Scaffold`
/// required — supporting all four edges, frosted backdrop blur, drag-to-close,
/// Escape key dismissal, stacked drawers, and returning a typed [Future<T?>].
///
/// ```dart
/// final choice = await showApDrawer<String>(
///   context: context,
///   edge: ApDrawerEdge.bottom,
///   backdropBlur: 6,
///   builder: (context) => MySheetContent(),
/// );
/// ```
Future<T?> showApDrawer<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  ApDrawerEdge edge = ApDrawerEdge.start,
  double? sizeFraction,
  double? maxSize,
  bool barrierDismissible = true,
  Color? barrierColor,
  double backdropBlur = 0,
  BorderRadius? borderRadius,
  Color? backgroundColor,
  Duration duration = const Duration(milliseconds: 280),
  Curve curve = Curves.easeOutCubic,
  bool dragToDismiss = true,
  String? semanticLabel,
}) {
  assert(
    sizeFraction == null || (sizeFraction > 0 && sizeFraction <= 1),
    'sizeFraction must be in (0, 1].',
  );
  assert(backdropBlur >= 0, 'backdropBlur cannot be negative.');

  final theme = ApDrawerTheme.of(context);
  final effectiveColor = backgroundColor ?? theme.drawerBackground;
  final effectiveBarrier =
      barrierColor ?? const Color(0xFF000000).withValues(alpha: 0.42);

  return Navigator.of(context, rootNavigator: false).push<T>(
    _ApDrawerOverlayRoute<T>(
      builder: builder,
      edge: edge,
      sizeFraction: sizeFraction,
      maxSize: maxSize,
      barrierDismissible: barrierDismissible,
      barrierColor: effectiveBarrier,
      backdropBlur: backdropBlur,
      borderRadius: borderRadius,
      backgroundColor: effectiveColor,
      duration: duration,
      curve: curve,
      dragToDismiss: dragToDismiss,
      semanticLabel: semanticLabel ?? 'Overlay drawer',
    ),
  );
}

class _ApDrawerOverlayRoute<T> extends PopupRoute<T> {
  _ApDrawerOverlayRoute({
    required this.builder,
    required this.edge,
    required this.sizeFraction,
    required this.maxSize,
    required this.barrierDismissible,
    required this.barrierColor,
    required this.backdropBlur,
    required this.borderRadius,
    required this.backgroundColor,
    required this.duration,
    required this.curve,
    required this.dragToDismiss,
    required this.semanticLabel,
  });

  final WidgetBuilder builder;
  final ApDrawerEdge edge;
  final double? sizeFraction;
  final double? maxSize;
  @override
  final bool barrierDismissible;
  @override
  final Color barrierColor;
  final double backdropBlur;
  final BorderRadius? borderRadius;
  final Color backgroundColor;
  final Duration duration;
  final Curve curve;
  final bool dragToDismiss;
  final String semanticLabel;

  @override
  String? get barrierLabel => barrierDismissible ? 'Dismiss drawer' : null;

  @override
  Duration get transitionDuration => duration;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final isLtr = Directionality.of(context) == TextDirection.ltr;
    final horizontal = edge == ApDrawerEdge.start || edge == ApDrawerEdge.end;
    final physicalLeft = edge == ApDrawerEdge.start
        ? isLtr
        : edge == ApDrawerEdge.end && !isLtr;
    final isTop = edge == ApDrawerEdge.top;

    final alignment = switch (edge) {
      ApDrawerEdge.top => Alignment.topCenter,
      ApDrawerEdge.bottom => Alignment.bottomCenter,
      ApDrawerEdge.start =>
        physicalLeft ? Alignment.centerLeft : Alignment.centerRight,
      ApDrawerEdge.end =>
        physicalLeft ? Alignment.centerLeft : Alignment.centerRight,
    };

    final beginOffset = switch (edge) {
      ApDrawerEdge.top => const Offset(0, -1),
      ApDrawerEdge.bottom => const Offset(0, 1),
      ApDrawerEdge.start =>
        physicalLeft ? const Offset(-1, 0) : const Offset(1, 0),
      ApDrawerEdge.end =>
        physicalLeft ? const Offset(-1, 0) : const Offset(1, 0),
    };

    final defaultRadius = switch (edge) {
      ApDrawerEdge.top => const BorderRadius.vertical(
        bottom: Radius.circular(24),
      ),
      ApDrawerEdge.bottom => const BorderRadius.vertical(
        top: Radius.circular(24),
      ),
      ApDrawerEdge.start || ApDrawerEdge.end =>
        physicalLeft
            ? const BorderRadius.horizontal(right: Radius.circular(24))
            : const BorderRadius.horizontal(left: Radius.circular(24)),
    };

    final size = MediaQuery.sizeOf(context);
    final fraction = sizeFraction ?? (horizontal ? 0.78 : 0.45);
    final rawExtent = (horizontal ? size.width : size.height) * fraction;
    final maxExtent = maxSize ?? (horizontal ? 380.0 : size.height * 0.9);
    final extent = rawExtent.clamp(0.0, maxExtent).toDouble();

    final curved = CurvedAnimation(parent: animation, curve: curve);

    Widget panel = SizedBox(
      width: horizontal ? extent : double.infinity,
      height: horizontal ? double.infinity : extent,
      child: Material(
        color: backgroundColor,
        borderRadius: borderRadius ?? defaultRadius,
        clipBehavior: Clip.antiAlias,
        elevation: 16,
        child: SafeArea(
          top: edge != ApDrawerEdge.bottom,
          bottom: edge != ApDrawerEdge.top,
          left: !horizontal || physicalLeft,
          right: !horizontal || !physicalLeft,
          child: Semantics(
            container: true,
            label: semanticLabel,
            child: Builder(builder: builder),
          ),
        ),
      ),
    );

    if (dragToDismiss) {
      panel = GestureDetector(
        onHorizontalDragEnd: horizontal
            ? (details) {
                final v = details.primaryVelocity ?? 0;
                final closing = physicalLeft ? v < -220 : v > 220;
                if (closing) Navigator.of(context).maybePop();
              }
            : null,
        onVerticalDragEnd: !horizontal
            ? (details) {
                final v = details.primaryVelocity ?? 0;
                final closing = isTop ? v < -220 : v > 220;
                if (closing) Navigator.of(context).maybePop();
              }
            : null,
        child: panel,
      );
    }

    Widget child = CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).maybePop(),
      },
      child: Focus(
        autofocus: true,
        child: Align(
          alignment: alignment,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: beginOffset,
              end: Offset.zero,
            ).animate(curved),
            child: panel,
          ),
        ),
      ),
    );

    if (backdropBlur > 0) {
      child = AnimatedBuilder(
        animation: curved,
        builder: (context, inner) => BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: backdropBlur * curved.value + 0.001,
            sigmaY: backdropBlur * curved.value + 0.001,
          ),
          child: inner,
        ),
        child: child,
      );
    }

    return child;
  }
}
