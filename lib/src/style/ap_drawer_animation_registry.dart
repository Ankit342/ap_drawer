import 'package:material_ui/material_ui.dart';

import 'ap_drawer_style_info.dart';

/// Describes the live geometry passed to an [ApDrawerCustomAnimation].
@immutable
class ApDrawerAnimationContext {
  /// Creates an animation frame snapshot.
  const ApDrawerAnimationContext({
    required this.progress,
    required this.scale,
    required this.drawerWidth,
    required this.screenWidth,
    required this.opensFromLeft,
    required this.perspective,
  });

  /// Normalized open progress (`0.0` closed to `1.0` open).
  final double progress;

  /// Current content scale factor.
  final double scale;

  /// Target revealed drawer width in logical pixels.
  final double drawerWidth;

  /// Available viewport width in logical pixels.
  final double screenWidth;

  /// Whether the drawer opens from the physical left edge.
  final bool opensFromLeft;

  /// Perspective matrix entry strength.
  final double perspective;

  /// Directional sign: `1.0` when opening from left, `-1.0` from right.
  double get sign => opensFromLeft ? 1.0 : -1.0;
}

/// Base contract for pluggable drawer transitions registered via
/// [ApDrawerAnimationRegistry] or passed to `ApDrawer.customAnimation`.
abstract class ApDrawerCustomAnimation {
  /// Creates a custom animation descriptor.
  const ApDrawerCustomAnimation();

  /// Unique identifier used for registry lookup.
  String get id;

  /// Display name shown in pickers or logs.
  String get label;

  /// One-line summary of the transition.
  String get description => 'Custom drawer transition';

  /// Category used by pickers and galleries.
  ApDrawerStyleCategory get category => ApDrawerStyleCategory.creative;

  /// Whether the menu overlays a stationary page instead of moving it.
  bool get isOverlay => false;

  /// Recommended minimum page scale while open.
  double get recommendedMinScale => isOverlay ? 1.0 : 0.9;

  /// Builds the transform applied to the main page card.
  Matrix4 buildPageTransform(ApDrawerAnimationContext frame) {
    if (isOverlay) {
      return Matrix4.identity();
    }
    return Matrix4.identity()
      ..scaleByDouble(frame.scale, frame.scale, 1, 1)
      ..translateByDouble(
        frame.sign * frame.drawerWidth * frame.progress,
        0,
        0,
        1,
      );
  }

  /// Wraps the menu panel widget for the current animation frame.
  Widget buildMenu(
    BuildContext context,
    ApDrawerAnimationContext frame,
    Widget menu,
  ) {
    if (isOverlay) {
      final offset = -frame.sign * frame.drawerWidth * (1 - frame.progress);
      return Transform.translate(offset: Offset(offset, 0), child: menu);
    }
    return menu;
  }
}

/// Global registry for user-supplied [ApDrawerCustomAnimation] transitions.
///
/// Register once during app startup and retrieve by [id] anywhere:
/// ```dart
/// ApDrawerAnimationRegistry.instance.register(const MySpinAnimation());
/// final anim = ApDrawerAnimationRegistry.instance.find('my_spin');
/// ```
class ApDrawerAnimationRegistry extends ChangeNotifier {
  ApDrawerAnimationRegistry._();

  /// Shared singleton registry instance.
  static final ApDrawerAnimationRegistry instance =
      ApDrawerAnimationRegistry._();

  final Map<String, ApDrawerCustomAnimation> _animations =
      <String, ApDrawerCustomAnimation>{};

  /// All currently registered custom animations.
  List<ApDrawerCustomAnimation> get registered =>
      List<ApDrawerCustomAnimation>.unmodifiable(_animations.values);

  /// Registers or replaces a custom animation by its [ApDrawerCustomAnimation.id].
  void register(ApDrawerCustomAnimation animation) {
    _animations[animation.id] = animation;
    notifyListeners();
  }

  /// Removes the custom animation with [id], returning `true` if it existed.
  bool unregister(String id) {
    final removed = _animations.remove(id) != null;
    if (removed) {
      notifyListeners();
    }
    return removed;
  }

  /// Finds a registered custom animation by [id], or `null` if absent.
  ApDrawerCustomAnimation? find(String id) => _animations[id];

  /// Removes all registered custom animations.
  void clear() {
    if (_animations.isEmpty) return;
    _animations.clear();
    notifyListeners();
  }
}
