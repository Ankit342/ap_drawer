/// The core animated side drawer widget, its styles and its control interface.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'ap_drawer_controller.dart';
import 'ap_drawer_item.dart';

export 'ap_drawer_controller.dart';
export 'ap_drawer_item.dart';

/// Rotation, in radians, of the page face of the cube when fully open.
///
/// The menu face starts at the same angle and unfolds to flat while its inner
/// edge travels with the page, so both faces always share one edge, like two
/// faces of a real cube seen from outside.
const double _cubeAngle = 0.85;

/// Logical side from which a drawer opens.
///
/// [start] is left in LTR layouts and right in RTL layouts. [end] resolves to
/// the opposite physical side.
enum ApDrawerDirection {
  /// Opens from the start side of the ambient text direction.
  start,

  /// Opens from the end side of the ambient text direction.
  end,
}

/// Visual transition used to reveal the drawer menu.
enum ApDrawerStyle {
  /// Page slides and scales (original behavior).
  slide,

  /// Page recedes with a perspective tilt.
  tilt,

  /// Menu and page rotate like two faces of a cube.
  cube,

  /// Page swings open on a hinge.
  door,

  /// Page floats away as a tilted card.
  float,

  /// The page pushes fully aside while the menu glides in behind it more
  /// slowly, for a parallax depth effect.
  parallax,

  /// The page becomes a card on top of a deck of stacked cards.
  stack,

  /// The page swings away around its bottom corner.
  pivot,

  /// The menu swings open as one sheet hinged on the screen edge, in
  /// perspective, while the page is pushed aside by exactly the width the menu
  /// has opened.
  fold,

  /// A frosted-glass panel blurs the page behind it. The page does not move.
  glass,

  /// The menu flows in with a liquid edge that settles flat. The page does not
  /// move.
  liquid,

  /// The menu blooms open in a circle from the corner. The page does not move.
  reveal,

  /// The menu is revealed through a diagonal mask that sweeps across it. The
  /// page does not move.
  wipe,

  /// Classic side panel over a dimmed page. The page does not move.
  none,
}

/// Operations exposed by [ApDrawer.of] to descendants of a drawer.
abstract interface class ApDrawerControl {
  /// Whether the drawer is targeting its open state.
  bool get isOpen;

  /// Closes the drawer.
  void close();

  /// Opens the drawer.
  void open();

  /// Displays [page] through the attached [ApDrawerController].
  void setPage(Widget page);

  /// Opens a closed drawer or closes an open drawer.
  void toggle();
}

/// A side menu that translates and scales its content to reveal drawer items.
class ApDrawer extends StatefulWidget {
  /// Creates an animated side drawer.
  const ApDrawer({
    super.key,
    this.header,
    this.footer,
    this.content,
    this.direction = ApDrawerDirection.start,
    this.items = const <ApDrawerItem>[],
    this.controller,
    this.decoration,
    this.drawerWidth,
    this.minScale,
    this.borderRadius,
    this.shadowBorderRadius,
    this.shadowOffset,
    this.scrollable = true,
    this.menuPadding,
    this.disableContentTap = true,
    this.dragEnabled = true,
    this.dragThreshold = 0.4,
    this.minFlingVelocity = 365,
    this.edgeDragWidth = 8,
    this.animationDuration = const Duration(milliseconds: 280),
    this.slideCurve = Curves.easeInOutCubic,
    this.scaleCurve = Curves.easeInOutBack,
    this.onDrawerChanged,
    this.semanticLabel,
    this.shadowColor = const Color(0x80FFFFFF),
    this.footerPinned = false,
    this.headerPinned = false,
    this.centerScrollableItems = false,
    this.style = ApDrawerStyle.slide,
    this.animateItems = false,
    this.perspective = 0.0012,
    this.contentColor = Colors.white,
    this.backdropColor,
  }) : assert(drawerWidth == null || drawerWidth > 0 && drawerWidth <= 1),
       assert(minScale == null || minScale >= 0 && minScale <= 1),
       assert(borderRadius == null || borderRadius >= 0),
       assert(shadowBorderRadius == null || shadowBorderRadius >= 0),
       assert(dragThreshold >= 0 && dragThreshold <= 1),
       assert(minFlingVelocity >= 0),
       assert(edgeDragWidth >= 0);

  /// Optional widget displayed above the menu items.
  final Widget? header;

  /// Optional widget displayed after or below the menu items.
  final Widget? footer;

  /// Content displayed when [controller] is null or has no current page.
  final Widget? content;

  /// Logical side from which the drawer opens.
  final ApDrawerDirection direction;

  /// Background decoration for the drawer layer.
  final BoxDecoration? decoration;

  /// Items used when [controller] is null.
  final List<ApDrawerItem> items;

  /// Controller that supplies the current page and, when non-null, the items.
  final ApDrawerController? controller;

  /// Revealed drawer width as a fraction of the available screen width.
  final double? drawerWidth;

  /// Scale applied to content while the drawer is fully open.
  final double? minScale;

  /// Content corner radius while the drawer is fully open.
  final double? borderRadius;

  /// Corner radius of the decorative shadow layer.
  final double? shadowBorderRadius;

  /// Horizontal offset of the decorative shadow layer.
  final double? shadowOffset;

  /// Whether drawer items can scroll.
  final bool scrollable;

  /// Padding around the drawer menu.
  final EdgeInsets? menuPadding;

  /// Whether open drawer content absorbs taps and closes when tapped.
  final bool disableContentTap;

  /// Whether horizontal pointer dragging can open and close the drawer.
  final bool dragEnabled;

  /// How far open (0 to 1) a slowly released drag must be for the drawer to
  /// stay open.
  final double dragThreshold;

  /// Horizontal speed, in logical pixels per second, from which a release is
  /// treated as a fling and its direction wins over [dragThreshold].
  final double minFlingVelocity;

  /// Width of the edge gesture area used to start opening a closed drawer.
  final double edgeDragWidth;

  /// Duration of programmatic open and close animations.
  final Duration animationDuration;

  /// Curve used for content translation.
  final Curve slideCurve;

  /// Curve used for content scaling.
  final Curve scaleCurve;

  /// Called when the drawer starts targeting a different open state.
  final ValueChanged<bool>? onDrawerChanged;

  /// Accessibility label applied to the drawer menu while it is visible.
  final String? semanticLabel;

  /// Color of the decorative layer behind the transformed content.
  final Color shadowColor;

  /// Keeps [footer] outside the scrolling item list when enabled.
  final bool footerPinned;

  /// Keeps [header] fixed above the scrolling item list when enabled.
  final bool headerPinned;

  /// Transition style used to reveal the menu.
  final ApDrawerStyle style;

  /// Whether menu items animate in one after another.
  final bool animateItems;

  /// Perspective strength for the 3D styles.
  final double perspective;

  /// Background color behind [content] while it is scaled and clipped.
  final Color contentColor;

  /// Color shown behind the folding menu of [ApDrawerStyle.fold]. Defaults to
  /// the color of [decoration].
  final Color? backdropColor;

  /// Vertically centers a shrink-wrapped scrollable item list.
  ///
  /// Enabling this also keeps [header] and [footer] outside the item list.
  final bool centerScrollableItems;

  /// Returns controls for the nearest ancestor [ApDrawer], if one exists.
  static ApDrawerControl? of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ApDrawerInherited>()
        ?.control;
  }

  @override
  State<ApDrawer> createState() => _ApDrawerState();
}

class _ApDrawerState extends State<ApDrawer>
    with SingleTickerProviderStateMixin
    implements ApDrawerControl {
  static const double _defaultDrawerWidth = 0.66;
  static const double _defaultMinScale = 0.86;
  static const double _defaultBorderRadius = 32;
  static const double _defaultShadowBorderRadius = 44;
  static const double _defaultShadowOffset = 16;

  bool _menuOpened = false;
  bool _isDraggingMenu = false;

  /// Keeps translation and scale linear from a drag until the drawer settles,
  /// so releasing mid-gesture never snaps or jumps.
  bool _linearMotion = false;

  final FocusScopeNode _menuScope = FocusScopeNode(debugLabel: 'ApDrawer menu');
  FocusNode? _returnFocus;

  late Animation<double> _slideAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<BorderRadius?> _radiusAnimation;
  late AnimationController _animationController;

  double get _drawerWidth => widget.drawerWidth ?? _defaultDrawerWidth;

  double get _minScale => widget.minScale ?? _defaultMinScale;

  double get _borderRadius => widget.borderRadius ?? _defaultBorderRadius;

  double get _shadowBorderRadius =>
      widget.shadowBorderRadius ?? _defaultShadowBorderRadius;

  double get _shadowOffset => widget.shadowOffset ?? _defaultShadowOffset;

  double get _translationProgress => _isDraggingMenu || _linearMotion
      ? _animationController.value
      : _slideAnimation.value;

  double get _currentScale => _isDraggingMenu || _linearMotion
      ? ui.lerpDouble(1.0, _minScale, _animationController.value)!
      : _scaleAnimation.value;

  @override
  bool get isOpen => _menuOpened;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    )..addStatusListener(_handleStatus);
    _configureAnimations();
    _attachController(widget.controller);
  }

  @override
  void didUpdateWidget(ApDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _detachController(oldWidget.controller);
      _attachController(widget.controller);
    }
    if (oldWidget.animationDuration != widget.animationDuration) {
      _animationController.duration = widget.animationDuration;
    }
    if (oldWidget.minScale != widget.minScale ||
        oldWidget.borderRadius != widget.borderRadius ||
        oldWidget.slideCurve != widget.slideCurve ||
        oldWidget.scaleCurve != widget.scaleCurve) {
      _configureAnimations();
    }
  }

  void _handleStatus(AnimationStatus status) {
    if (!_isDraggingMenu && !status.isAnimating) {
      _linearMotion = false;
    }
  }

  /// Remembers the focused widget and moves keyboard focus into the menu.
  void _moveFocusIntoMenu() {
    _returnFocus = FocusManager.instance.primaryFocus;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _menuOpened) {
        _menuScope.requestFocus();
      }
    });
  }

  /// Gives focus back to whatever had it before the drawer opened.
  void _restoreFocus() {
    final node = _returnFocus;
    _returnFocus = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          !_menuOpened &&
          node != null &&
          node.context != null &&
          node.canRequestFocus) {
        node.requestFocus();
      }
    });
  }

  void _configureAnimations() {
    _slideAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: widget.slideCurve),
    );
    _scaleAnimation = Tween<double>(begin: 1, end: _minScale).animate(
      CurvedAnimation(parent: _animationController, curve: widget.scaleCurve),
    );
    _radiusAnimation =
        BorderRadiusTween(
          begin: BorderRadius.zero,
          end: BorderRadius.circular(_borderRadius),
        ).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.ease),
        );
  }

  void _attachController(ApDrawerController? controller) {
    if (controller == null) {
      return;
    }
    controller
      ..addListener(_handleControllerChanged)
      ..open = open
      ..close = close
      ..toggle = toggle;
  }

  void _detachController(ApDrawerController? controller) {
    if (controller == null) {
      return;
    }
    controller
      ..removeListener(_handleControllerChanged)
      ..open = null
      ..close = null
      ..toggle = null;
  }

  void _handleControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void open() {
    if (_menuOpened && !_isDraggingMenu) {
      return;
    }
    final changed = !_menuOpened;
    setState(() {
      _menuOpened = true;
      _isDraggingMenu = false;
    });
    if (changed) {
      _moveFocusIntoMenu();
      widget.onDrawerChanged?.call(true);
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _animationController.value = 1.0;
    } else {
      _animationController.forward();
    }
  }

  @override
  void close() {
    if (!_menuOpened && !_isDraggingMenu) {
      return;
    }
    final changed = _menuOpened;
    setState(() {
      _menuOpened = false;
      _isDraggingMenu = false;
    });
    if (changed) {
      _restoreFocus();
      widget.onDrawerChanged?.call(false);
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _animationController.value = 0.0;
    } else {
      _animationController.reverse();
    }
  }

  @override
  void toggle() => _menuOpened ? close() : open();

  @override
  void setPage(Widget page) {
    widget.controller?.page = page;
  }

  void _handleDragStart(
    DragStartDetails details,
    double screenWidth,
    bool left,
  ) {
    final x = details.localPosition.dx;
    final atEdge = left
        ? x <= widget.edgeDragWidth
        : x >= screenWidth - widget.edgeDragWidth;
    if (!_menuOpened && !atEdge) {
      return;
    }
    _animationController.stop();
    setState(() {
      _isDraggingMenu = true;
      _linearMotion = true;
    });
  }

  void _handleDragUpdate(DragUpdateDetails details, double width, bool left) {
    if (!_isDraggingMenu || width <= 0) {
      return;
    }
    final delta = details.primaryDelta ?? 0;
    _animationController.value += (left ? 1 : -1) * delta / width;
  }

  void _finishDrag(double velocity) {
    if (!_isDraggingMenu) {
      return;
    }
    final shouldOpen = velocity.abs() >= widget.minFlingVelocity
        ? velocity > 0
        : _animationController.value >= widget.dragThreshold;
    if (shouldOpen) {
      open();
    } else {
      close();
    }
  }

  List<ApDrawerItem> _getDrawerItems() {
    return List<ApDrawerItem>.of(widget.controller?.items ?? widget.items);
  }

  bool _opensFromLeft(BuildContext context) {
    final isLtr = Directionality.of(context) == TextDirection.ltr;
    return widget.direction == ApDrawerDirection.start ? isLtr : !isLtr;
  }

  /// Styles where a panel is laid over a page that stays in place.
  bool get _isOverlay => switch (widget.style) {
    ApDrawerStyle.none ||
    ApDrawerStyle.glass ||
    ApDrawerStyle.reveal ||
    ApDrawerStyle.liquid ||
    ApDrawerStyle.wipe => true,
    _ => false,
  };

  Alignment _contentAlignment(bool opensFromLeft) {
    switch (widget.style) {
      case ApDrawerStyle.slide:
      case ApDrawerStyle.parallax:
      case ApDrawerStyle.stack:
      case ApDrawerStyle.none:
      case ApDrawerStyle.glass:
      case ApDrawerStyle.reveal:
      case ApDrawerStyle.liquid:
      case ApDrawerStyle.wipe:
      case ApDrawerStyle.fold:
        return Alignment.center;
      case ApDrawerStyle.pivot:
        return opensFromLeft ? Alignment.bottomLeft : Alignment.bottomRight;
      case ApDrawerStyle.tilt:
      case ApDrawerStyle.cube:
      case ApDrawerStyle.door:
      case ApDrawerStyle.float:
        return opensFromLeft ? Alignment.centerLeft : Alignment.centerRight;
    }
  }

  Matrix4 _contentMatrix({
    required double progress,
    required double scale,
    required double drawerPixelWidth,
    required double sign,
  }) {
    final p = progress;
    if (widget.style == ApDrawerStyle.fold) {
      // The page follows the visible width of the folding menu exactly.
      return Matrix4.translationValues(
        sign * _foldWidth(drawerPixelWidth, p, widget.perspective),
        0,
        0,
      );
    }

    final dx = sign * drawerPixelWidth * p;

    if (widget.style == ApDrawerStyle.slide ||
        widget.style == ApDrawerStyle.parallax ||
        widget.style == ApDrawerStyle.stack ||
        _isOverlay) {
      return Matrix4.identity()
        ..scaleByDouble(scale, scale, 1, 1)
        ..translateByDouble(dx, 0, 0, 1);
    }

    if (widget.style == ApDrawerStyle.pivot) {
      // A 2D swing around the bottom corner nearest the menu.
      return Matrix4.translationValues(dx * 0.8, 0, 0)
          .multiplied(Matrix4.rotationZ(sign * 0.24 * p))
          .multiplied(Matrix4.diagonal3Values(scale, scale, 1));
    }

    final hinge = -sign;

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
      case ApDrawerStyle.wipe:
      case ApDrawerStyle.fold:
        break;
      case ApDrawerStyle.tilt:
        rotation.rotateY(hinge * 0.5 * p);
      case ApDrawerStyle.cube:
        // The far side of the page recedes, so the shared edge stays nearest.
        rotation.rotateY(hinge * _cubeAngle * p);
      case ApDrawerStyle.door:
        rotation.rotateY(hinge * 0.9 * p);
      case ApDrawerStyle.float:
        rotation
          ..rotateZ(hinge * 0.06 * p)
          ..rotateY(hinge * 0.3 * p);
    }

    final perspective = Matrix4.identity()..setEntry(3, 2, widget.perspective);

    return Matrix4.translationValues(dx, 0, 0)
        .multiplied(perspective)
        .multiplied(rotation)
        .multiplied(Matrix4.diagonal3Values(scale, scale, 1));
  }

  @override
  Widget build(BuildContext context) {
    final cachedPage = ExcludeFocus(
      excluding: _menuOpened && widget.disableContentTap,
      child: RepaintBoundary(
        child:
            widget.controller?.page ??
            widget.content ??
            const SizedBox.shrink(),
      ),
    );

    return _ApDrawerInherited(
      control: this,
      child: AnimatedBuilder(
        animation: _animationController,
        child: cachedPage,
        builder: (context, pageChild) {
          final screenWidth = MediaQuery.sizeOf(context).width;
          final drawerPixelWidth = screenWidth * _drawerWidth;
          final opensFromLeft = _opensFromLeft(context);
          final page = pageChild ?? const SizedBox.shrink();
          return CallbackShortcuts(
            bindings: <ShortcutActivator, VoidCallback>{
              if (_menuOpened)
                const SingleActivator(LogicalKeyboardKey.escape): close,
            },
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              excludeFromSemantics: true,
              dragStartBehavior: DragStartBehavior.down,
              onTapUp: _menuOpened && widget.disableContentTap
                  ? (details) {
                      final x = details.localPosition.dx;
                      final overContent = opensFromLeft
                          ? x >= drawerPixelWidth
                          : x <= screenWidth - drawerPixelWidth;
                      if (overContent) close();
                    }
                  : null,
              onHorizontalDragStart: widget.dragEnabled
                  ? (d) => _handleDragStart(d, screenWidth, opensFromLeft)
                  : null,
              onHorizontalDragUpdate: widget.dragEnabled
                  ? (d) => _handleDragUpdate(d, drawerPixelWidth, opensFromLeft)
                  : null,
              onHorizontalDragEnd: widget.dragEnabled
                  ? (d) => _finishDrag(
                      (opensFromLeft ? 1 : -1) * (d.primaryVelocity ?? 0),
                    )
                  : null,
              onHorizontalDragCancel: widget.dragEnabled
                  ? () => _finishDrag(0)
                  : null,
              child: Stack(
                children: _isOverlay
                    ? _overlayLayers(opensFromLeft, page)
                    : _transformLayers(opensFromLeft, drawerPixelWidth, page),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenu(bool opensFromLeft) {
    return ExcludeFocus(
      excluding: !_menuOpened,
      child: FocusScope(
        node: _menuScope,
        child: ExcludeSemantics(
          excluding: _animationController.value == 0,
          child: IgnorePointer(
            ignoring: !_menuOpened && !_isDraggingMenu,
            child: Semantics(
              container: true,
              label: widget.semanticLabel ?? 'Navigation menu',
              child: _ApDrawerMenu(
                animateItems:
                    widget.animateItems && widget.style != ApDrawerStyle.none,
                perspective: widget.perspective,
                progress: _isOverlay || widget.style == ApDrawerStyle.fold
                    ? _translationProgress
                    : _animationController.value,
                backdropColor: widget.backdropColor,
                scale: _currentScale,
                panelRadius: math.min(_borderRadius, 24.0),
                style: widget.style,
                centerScrollableItems: widget.centerScrollableItems,
                decoration: widget.decoration,
                footer: widget.footer,
                footerPinned: widget.footerPinned,
                headerPinned: widget.headerPinned,
                header: widget.header,
                items: _getDrawerItems(),
                opensFromLeft: opensFromLeft,
                padding: widget.menuPadding,
                scrollable: widget.scrollable,
                widthFactor: _drawerWidth,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// One card of the deck behind the page for [ApDrawerStyle.stack].
  Widget _ghostCard(
    int depth,
    double progress,
    double drawerPixelWidth,
    double sign,
  ) {
    final shrink = 1 - 0.06 * depth * progress;
    final matrix =
        Matrix4.translationValues(sign * 24.0 * depth * progress, 0, 0)
            .multiplied(
              _contentMatrix(
                progress: progress,
                scale: _currentScale,
                drawerPixelWidth: drawerPixelWidth,
                sign: sign,
              ),
            )
            .multiplied(Matrix4.diagonal3Values(shrink, shrink, 1));
    final shade = Color.alphaBlend(
      const Color(0xFF000000).withValues(alpha: 0.07 * depth),
      widget.contentColor,
    );

    return IgnorePointer(
      child: Transform(
        alignment: Alignment.center,
        transform: matrix,
        child: ClipRRect(
          borderRadius: _radiusAnimation.value ?? BorderRadius.zero,
          child: ColoredBox(color: shade, child: const SizedBox.expand()),
        ),
      ),
    );
  }

  /// Layers for the styles that move and rotate the page.
  List<Widget> _transformLayers(
    bool opensFromLeft,
    double drawerPixelWidth,
    Widget page,
  ) {
    final progress = _translationProgress;
    final sign = opensFromLeft ? 1.0 : -1.0;
    final isCube = widget.style == ApDrawerStyle.cube;
    final raised =
        widget.style == ApDrawerStyle.parallax ||
        widget.style == ApDrawerStyle.stack ||
        widget.style == ApDrawerStyle.pivot ||
        widget.style == ApDrawerStyle.fold;
    final radius = _radiusAnimation.value ?? BorderRadius.zero;

    Widget pageCard = ClipRRect(
      borderRadius: radius,
      child: ColoredBox(
        color: widget.contentColor,
        child: SizedBox.expand(
          child: isCube
              ? Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    page,
                    // Shade the face that turns away from the light.
                    IgnorePointer(
                      child: ColoredBox(
                        color: const Color(0xFF000000)
                            .withValues(alpha: 0.22 * progress),
                      ),
                    ),
                  ],
                )
              : page,
        ),
      ),
    );
    if (raised && progress > 0.001) {
      pageCard = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.28 * progress),
              blurRadius: 28,
            ),
          ],
        ),
        child: pageCard,
      );
    }

    return <Widget>[
      _buildMenu(opensFromLeft),
      if (widget.style == ApDrawerStyle.stack && progress > 0.001)
        for (var depth = 2; depth >= 1; depth--)
          _ghostCard(depth, progress, drawerPixelWidth, sign),
      Transform(
        alignment: _contentAlignment(opensFromLeft),
        transform: _contentMatrix(
          progress: progress,
          scale: _currentScale,
          drawerPixelWidth: drawerPixelWidth,
          sign: sign,
        ),
        child: AbsorbPointer(
          absorbing: _menuOpened && widget.disableContentTap,
          child: Stack(
            children: <Widget>[
              if (progress > 0.001)
                Column(
                  children: <Widget>[
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: widget.shadowColor,
                          borderRadius: BorderRadius.circular(
                            _shadowBorderRadius,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              Padding(
                padding: opensFromLeft
                    ? EdgeInsets.only(left: progress * _shadowOffset)
                    : EdgeInsets.only(right: progress * _shadowOffset),
                child: pageCard,
              ),
            ],
          ),
        ),
      ),
    ];
  }

  /// Layers for the styles that keep the page still and lay a panel over it.
  List<Widget> _overlayLayers(bool opensFromLeft, Widget page) {
    final p = _translationProgress;
    final content = ColoredBox(
      color: widget.contentColor,
      child: SizedBox.expand(child: page),
    );
    final scrimAlpha = switch (widget.style) {
      ApDrawerStyle.glass => 0.16,
      ApDrawerStyle.reveal => 0.32,
      ApDrawerStyle.liquid => 0.3,
      ApDrawerStyle.wipe => 0.3,
      _ => 0.4,
    };

    return <Widget>[
      Positioned.fill(
        child: AbsorbPointer(
          absorbing: _menuOpened && widget.disableContentTap,
          child: content,
        ),
      ),
      if (p > 0.001)
        Positioned.fill(
          child: IgnorePointer(
            child: ColoredBox(
              color: const Color(0xFF000000).withValues(alpha: scrimAlpha * p),
            ),
          ),
        ),
      Positioned.fill(child: _buildMenu(opensFromLeft)),
    ];
  }

  @override
  void dispose() {
    _detachController(widget.controller);
    _animationController.dispose();
    _menuScope.dispose();
    super.dispose();
  }
}

class _ApDrawerInherited extends InheritedWidget {
  const _ApDrawerInherited({required this.control, required super.child});

  final ApDrawerControl control;

  @override
  bool updateShouldNotify(_ApDrawerInherited oldWidget) => false;
}

class _ApDrawerMenu extends StatelessWidget {
  const _ApDrawerMenu({
    required this.animateItems,
    required this.centerScrollableItems,
    required this.footerPinned,
    required this.headerPinned,
    required this.items,
    required this.opensFromLeft,
    required this.perspective,
    required this.panelRadius,
    required this.progress,
    required this.scale,
    required this.scrollable,
    required this.style,
    required this.widthFactor,
    this.header,
    this.footer,
    this.decoration,
    this.padding,
    this.backdropColor,
  });

  final Color? backdropColor;
  final Widget? header;
  final Widget? footer;
  final List<ApDrawerItem> items;
  final BoxDecoration? decoration;
  final bool animateItems;
  final bool centerScrollableItems;
  final bool footerPinned;

  /// Keeps [header] fixed above the scrolling item list when enabled.
  final bool headerPinned;
  final bool opensFromLeft;
  final double perspective;
  final double panelRadius;
  final double progress;
  final double scale;
  final bool scrollable;
  final ApDrawerStyle style;
  final double widthFactor;
  final EdgeInsets? padding;

  double get _sign => opensFromLeft ? 1 : -1;

  Alignment get _innerEdge =>
      opensFromLeft ? Alignment.centerRight : Alignment.centerLeft;

  List<Widget> _rows() {
    if (!animateItems) return items;
    final n = items.length;
    return <Widget>[for (var i = 0; i < n; i++) _stagger(items[i], i, n)];
  }

  Widget _stagger(Widget child, int i, int n) {
    final begin = n <= 1 ? 0.0 : 0.3 * i / (n - 1);
    final local = Curves.easeOutCubic.transform(
      ((progress - begin) / 0.7).clamp(0.0, 1.0).toDouble(),
    );
    return Opacity(
      opacity: local,
      child: Transform.translate(
        offset: Offset(-_sign * 48 * (1 - local), 0),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.002)
            ..rotateX((1 - local) * 0.6),
          child: child,
        ),
      ),
    );
  }

  bool get _overlay =>
      style == ApDrawerStyle.none ||
      style == ApDrawerStyle.glass ||
      style == ApDrawerStyle.reveal ||
      style == ApDrawerStyle.liquid ||
      style == ApDrawerStyle.wipe;

  Widget _wrapPanel(Widget panel, double menuWidth) {
    if (style == ApDrawerStyle.slide || style == ApDrawerStyle.stack) {
      return panel;
    }

    final p = progress;
    final inv = 1 - p;

    if (style == ApDrawerStyle.parallax) {
      // The menu travels slower than the page, which sells the depth.
      return Transform.translate(
        offset: Offset(-_sign * menuWidth * 0.35 * inv, 0),
        child: panel,
      );
    }

    if (style == ApDrawerStyle.cube) {
      // The inner edge travels with the page, and the face unfolds around it.
      final m = Matrix4.translationValues(-_sign * menuWidth * inv, 0, 0)
          .multiplied(Matrix4.identity()..setEntry(3, 2, perspective))
          .multiplied(Matrix4.identity()..rotateY(_sign * _cubeAngle * inv))
          .multiplied(Matrix4.diagonal3Values(scale, scale, 1));
      return Opacity(
        opacity: (p * 3).clamp(0.0, 1.0).toDouble(),
        child: Transform(
          alignment: _innerEdge,
          transform: m,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              color: const Color(0xFF000000).withValues(alpha: 0.28 * inv),
            ),
            child: panel,
          ),
        ),
      );
    }

    final m = Matrix4.identity()..setEntry(3, 2, perspective);
    var alignment = Alignment.center;
    if (style == ApDrawerStyle.tilt ||
        style == ApDrawerStyle.float ||
        style == ApDrawerStyle.pivot) {
      m
        ..translateByDouble(-_sign * menuWidth * 0.3 * inv, 0, 0, 1)
        ..scaleByDouble(0.9 + 0.1 * p, 0.9 + 0.1 * p, 1, 1);
    } else if (style == ApDrawerStyle.door) {
      alignment = _innerEdge;
      m
        ..translateByDouble(-_sign * menuWidth * 0.15 * inv, 0, 0, 1)
        ..rotateY(_sign * inv * 0.5)
        ..scaleByDouble(0.92 + 0.08 * p, 0.92 + 0.08 * p, 1, 1);
    }

    return Opacity(
      opacity: (p * 1.6).clamp(0.0, 1.0).toDouble(),
      child: Transform(alignment: alignment, transform: m, child: panel),
    );
  }

  Widget _getMenu(List<Widget> rows) {
    if (scrollable) {
      if (headerPinned) {
        return Column(
          children: <Widget>[
            ?header,
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: <Widget>[
                  ...rows,
                  // Footer scrolls with the items unless it is pinned.
                  if (!footerPinned && footer != null) footer!,
                ],
              ),
            ),
            if (footerPinned && footer != null) footer!,
          ],
        );
      }
      if (centerScrollableItems) {
        return Column(
          children: <Widget>[
            ?header,
            Expanded(
              child: Center(
                child: ListView(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  children: rows,
                ),
              ),
            ),
            ?footer,
          ],
        );
      }
      if (footerPinned) {
        return Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                children: <Widget>[
                  ?header,
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: rows,
                  ),
                ],
              ),
            ),
            ?footer,
          ],
        );
      }
      return ListView(
        children: <Widget>[
          ?header,
          Column(mainAxisAlignment: MainAxisAlignment.center, children: rows),
          ?footer,
        ],
      );
    }
    return Column(
      children: <Widget>[
        ?header,
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: rows,
          ),
        ),
        ?footer,
      ],
    );
  }

  /// Swings the menu open as one sheet hinged on the screen edge.
  ///
  /// The widget tree is identical at every value of [p], so scroll position,
  /// keys, and keyboard focus survive the entire animation.
  Widget _foldPanel(
    Widget content,
    double menuWidth,
    double p,
    BoxDecoration base,
  ) {
    return SizedBox(
      width: menuWidth,
      child: Transform(
        alignment: opensFromLeft ? Alignment.centerLeft : Alignment.centerRight,
        transform: Matrix4.identity()
          ..setEntry(3, 2, perspective)
          ..rotateY(-_sign * (math.pi / 2) * (1 - p)),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: opensFromLeft
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              end: opensFromLeft ? Alignment.centerRight : Alignment.centerLeft,
              colors: <Color>[
                const Color(0xFF000000).withValues(alpha: 0.06 * (1 - p)),
                const Color(0xFF000000).withValues(alpha: 0.28 * (1 - p)),
              ],
            ),
          ),
          child: DecoratedBox(decoration: base, child: content),
        ),
      ),
    );
  }

  /// The panel used by the styles that sit above a page that does not move.
  Widget _overlayPanel(BuildContext context, Widget content, double menuWidth) {
    final p = progress.clamp(0.0, 1.0).toDouble();
    final r = Radius.circular(panelRadius);
    final radius = opensFromLeft
        ? BorderRadius.only(topRight: r, bottomRight: r)
        : BorderRadius.only(topLeft: r, bottomLeft: r);
    final base = decoration ?? const BoxDecoration(color: Color(0xFFFFFFFF));
    const white = Color(0xFFFFFFFF);
    const black = Color(0xFF000000);

    if (style == ApDrawerStyle.glass) {
      final tint = base.color ?? white;
      final dark = tint.computeLuminance() < 0.4;
      final sheen = Color.alphaBlend(
        white.withValues(alpha: dark ? 0.12 : 0.45),
        tint,
      );
      final cardRadius = BorderRadius.circular(panelRadius + 4);
      // A floating card inset from the screen edges, sliding in from outside.
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Transform.translate(
          offset: Offset(-_sign * menuWidth * (1 - p), 0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: cardRadius,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: black.withValues(alpha: 0.22 * p),
                  blurRadius: 36,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: cardRadius,
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(
                  sigmaX: 18 * p + 0.001,
                  sigmaY: 18 * p + 0.001,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: cardRadius,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        sheen.withValues(alpha: (dark ? 0.72 : 0.7) * p),
                        tint.withValues(alpha: (dark ? 0.6 : 0.5) * p),
                      ],
                    ),
                    border: Border.all(
                      color: white.withValues(alpha: (dark ? 0.16 : 0.55) * p),
                    ),
                  ),
                  child: Opacity(
                    opacity: Curves.easeIn.transform(p),
                    child: content,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (style == ApDrawerStyle.wipe) {
      return Stack(
        children: <Widget>[
          ClipPath(
            clipper: _WipeClipper(progress: p, opensFromLeft: opensFromLeft),
            child: DecoratedBox(
              decoration: base,
              child: Transform.translate(
                offset: Offset(-_sign * menuWidth * 0.08 * (1 - p), 0),
                child: content,
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _WipeEdgePainter(
                  progress: p,
                  opensFromLeft: opensFromLeft,
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (style == ApDrawerStyle.liquid) {
      return ClipPath(
        clipper: _LiquidClipper(progress: p, opensFromLeft: opensFromLeft),
        child: DecoratedBox(
          decoration: base,
          child: Transform.translate(
            offset: Offset(-_sign * menuWidth * 0.12 * (1 - p), 0),
            child: content,
          ),
        ),
      );
    }

    if (style == ApDrawerStyle.reveal) {
      final t = Curves.easeOutCubic.transform(p);
      return ClipPath(
        clipper: _CircleRevealClipper(
          center: Offset(opensFromLeft ? 36 : menuWidth - 36, 40),
          progress: t,
        ),
        child: DecoratedBox(
          decoration: base.copyWith(borderRadius: radius),
          child: content,
        ),
      );
    }

    // Classic drawer: the panel simply slides in over the page.
    return Transform.translate(
      offset: Offset(-_sign * menuWidth * (1 - p), 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: <BoxShadow>[
            BoxShadow(color: black.withValues(alpha: 0.25 * p), blurRadius: 24),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: DecoratedBox(decoration: base, child: content),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuWidth = MediaQuery.sizeOf(context).width * widthFactor;
    final inner = RepaintBoundary(
      child: Padding(
        padding: padding ?? const EdgeInsets.symmetric(vertical: 64),
        child: _getMenu(_rows()),
      ),
    );

    if (_overlay) {
      // Nothing of the panel may show while the drawer is closed.
      if (progress <= 0.001) {
        return const SizedBox.shrink();
      }
      return Align(
        alignment: opensFromLeft ? Alignment.centerLeft : Alignment.centerRight,
        child: SizedBox(
          width: menuWidth,
          child: Material(
            type: MaterialType.transparency,
            child: _overlayPanel(context, inner, menuWidth),
          ),
        ),
      );
    }

    if (style == ApDrawerStyle.fold) {
      final base = decoration ?? const BoxDecoration(color: Color(0xFFFFFFFF));
      return Material(
        type: MaterialType.transparency,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: backdropColor ?? base.color ?? const Color(0xFFFFFFFF),
          ),
          child: Align(
            alignment: opensFromLeft
                ? Alignment.centerLeft
                : Alignment.centerRight,
            child: _foldPanel(
              inner,
              menuWidth,
              progress.clamp(0.0, 1.0).toDouble(),
              base,
            ),
          ),
        ),
      );
    }

    final panel = FractionallySizedBox(widthFactor: widthFactor, child: inner);

    return Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: decoration ?? const BoxDecoration(),
        child: Align(
          alignment: opensFromLeft
              ? Alignment.centerLeft
              : Alignment.centerRight,
          child: _wrapPanel(panel, menuWidth),
        ),
      ),
    );
  }
}

/// Clips its child to a circle that grows from [center].
class _CircleRevealClipper extends CustomClipper<Path> {
  const _CircleRevealClipper({required this.center, required this.progress});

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
  bool shouldReclip(_CircleRevealClipper oldClipper) =>
      oldClipper.progress != progress || oldClipper.center != center;
}

/// Clips its child to a region whose leading edge bulges like a liquid drop
/// while it sweeps in, then settles into a straight edge.
class _LiquidClipper extends CustomClipper<Path> {
  const _LiquidClipper({required this.progress, required this.opensFromLeft});

  final double progress;
  final bool opensFromLeft;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final edge = w * (1 - progress);
    final bulge = w * 0.45 * math.sin(math.pi * progress);

    // Built for a panel on the right; mirrored for a panel on the left.
    final path = Path()
      ..moveTo(w, 0)
      ..lineTo(edge, 0)
      ..quadraticBezierTo(edge - 2 * bulge, h * 0.5, edge, h)
      ..lineTo(w, h)
      ..close();

    if (!opensFromLeft) {
      return path;
    }
    final mirror = Matrix4.identity()
      ..translateByDouble(w, 0, 0, 1)
      ..scaleByDouble(-1, 1, 1, 1);
    return path.transform(mirror.storage);
  }

  @override
  bool shouldReclip(_LiquidClipper oldClipper) =>
      oldClipper.progress != progress ||
      oldClipper.opensFromLeft != opensFromLeft;
}

/// The two ends of the diagonal edge of a wipe, as x offsets on a panel on the
/// right: [top] at y = 0 and [bottom] at the panel height.
({double top, double bottom}) _wipeEdge(double w, double h, double progress) {
  final skew = math.min(h * 0.3, w);
  final top = (w + skew) * (1 - progress);
  return (top: top, bottom: top - skew);
}

Matrix4 _mirrorX(double w) => Matrix4.identity()
  ..translateByDouble(w, 0, 0, 1)
  ..scaleByDouble(-1, 1, 1, 1);

/// Reveals its child through a diagonal edge that sweeps across it.
class _WipeClipper extends CustomClipper<Path> {
  const _WipeClipper({required this.progress, required this.opensFromLeft});

  final double progress;
  final bool opensFromLeft;

  @override
  Path getClip(Size size) {
    final edge = _wipeEdge(size.width, size.height, progress);
    final path = Path()
      ..moveTo(edge.top, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(edge.bottom, size.height)
      ..close();
    return opensFromLeft ? path.transform(_mirrorX(size.width).storage) : path;
  }

  @override
  bool shouldReclip(_WipeClipper oldClipper) =>
      oldClipper.progress != progress ||
      oldClipper.opensFromLeft != opensFromLeft;
}

/// Draws a soft highlight along the moving edge of a wipe.
class _WipeEdgePainter extends CustomPainter {
  const _WipeEdgePainter({required this.progress, required this.opensFromLeft});

  final double progress;
  final bool opensFromLeft;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) {
      return;
    }
    final edge = _wipeEdge(size.width, size.height, progress);
    var a = Offset(edge.top, 0);
    var b = Offset(edge.bottom, size.height);
    if (opensFromLeft) {
      a = Offset(size.width - a.dx, a.dy);
      b = Offset(size.width - b.dx, b.dy);
    }
    final fade = math.sin(math.pi * progress);
    canvas
      ..drawLine(
        a,
        b,
        Paint()
          ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.18 * fade)
          ..strokeWidth = 16
          ..strokeCap = StrokeCap.round,
      )
      ..drawLine(
        a,
        b,
        Paint()
          ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.7 * fade)
          ..strokeWidth = 2.5,
      );
  }

  @override
  bool shouldRepaint(_WipeEdgePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.opensFromLeft != opensFromLeft;
}

/// The visible width of the folding menu after perspective foreshortening. The
/// page is pushed aside by this amount.
double _foldWidth(double menuWidth, double progress, double perspective) {
  final theta = (math.pi / 2) * (1 - progress.clamp(0.0, 1.0).toDouble());
  final depth = 1 + perspective * menuWidth * math.sin(theta);
  return menuWidth * math.cos(theta) / depth;
}
