import '../core/ap_drawer.dart';

/// Broad grouping for filtering [ApDrawerStyle] entries in pickers/galleries.
enum ApDrawerStyleCategory {
  /// Standard glide and overlay panels.
  classic('Classic'),

  /// Perspective 3D transitions.
  threeD('3D'),

  /// Depth and motion-driven transitions.
  motion('Motion'),

  /// Clipping, blur, and fluid visual reveals.
  creative('Creative');

  const ApDrawerStyleCategory(this.label);

  /// Human-readable category name.
  final String label;
}

/// Human-readable metadata for each [ApDrawerStyle].
extension ApDrawerStyleInfo on ApDrawerStyle {
  /// Short display name.
  String get label => switch (this) {
    ApDrawerStyle.none => 'Classic',
    ApDrawerStyle.slide => 'Slide',
    ApDrawerStyle.tilt => 'Tilt',
    ApDrawerStyle.cube => 'Cube',
    ApDrawerStyle.door => 'Door',
    ApDrawerStyle.float => 'Float',
    ApDrawerStyle.glass => 'Glass',
    ApDrawerStyle.reveal => 'Reveal',
    ApDrawerStyle.parallax => 'Parallax',
    ApDrawerStyle.stack => 'Stack',
    ApDrawerStyle.pivot => 'Pivot',
    ApDrawerStyle.liquid => 'Liquid',
    ApDrawerStyle.fold => 'Fold',
    ApDrawerStyle.wipe => 'Wipe',
  };

  /// Category used for grouping and filtering styles.
  ApDrawerStyleCategory get category => switch (this) {
    ApDrawerStyle.none || ApDrawerStyle.slide => ApDrawerStyleCategory.classic,
    ApDrawerStyle.tilt ||
    ApDrawerStyle.cube ||
    ApDrawerStyle.door ||
    ApDrawerStyle.fold => ApDrawerStyleCategory.threeD,
    ApDrawerStyle.float ||
    ApDrawerStyle.parallax ||
    ApDrawerStyle.stack ||
    ApDrawerStyle.pivot => ApDrawerStyleCategory.motion,
    ApDrawerStyle.glass ||
    ApDrawerStyle.liquid ||
    ApDrawerStyle.reveal ||
    ApDrawerStyle.wipe => ApDrawerStyleCategory.creative,
  };

  /// One-line description of the transition.
  String get description => switch (this) {
    ApDrawerStyle.none => 'Plain side panel over a dimmed page',
    ApDrawerStyle.slide => 'Page glides aside and shrinks slightly',
    ApDrawerStyle.tilt => 'Page leans back in perspective',
    ApDrawerStyle.cube => 'Page and menu turn like faces of a cube',
    ApDrawerStyle.door => 'Page swings open on a hinge',
    ApDrawerStyle.float => 'Page drifts away as a tilted card',
    ApDrawerStyle.glass => 'Frosted panel blurs the page behind it',
    ApDrawerStyle.reveal => 'Menu blooms open from the corner',
    ApDrawerStyle.parallax => 'Page pushes aside, menu glides in behind',
    ApDrawerStyle.stack => 'Page becomes a card on a stacked deck',
    ApDrawerStyle.pivot => 'Page swings away around its corner',
    ApDrawerStyle.liquid => 'Menu flows in with a liquid edge',
    ApDrawerStyle.fold =>
      'Menu swings open as a single hinged sheet in perspective',
    ApDrawerStyle.wipe => 'Menu is revealed by a diagonal sweeping mask',
  };

  /// The page scale that looks best for this style when the drawer is open.
  ///
  /// Styles that keep the page still return `1.0`.
  double get recommendedMinScale => switch (this) {
    ApDrawerStyle.none => 1.0,
    ApDrawerStyle.glass => 1.0,
    ApDrawerStyle.reveal => 1.0,
    ApDrawerStyle.liquid => 1.0,
    ApDrawerStyle.fold => 1.0,
    ApDrawerStyle.wipe => 1.0,
    ApDrawerStyle.parallax => 1.0,
    ApDrawerStyle.stack => 0.86,
    ApDrawerStyle.pivot => 0.88,
    ApDrawerStyle.slide => 0.94,
    ApDrawerStyle.tilt => 0.84,
    ApDrawerStyle.cube => 0.94,
    ApDrawerStyle.door => 0.9,
    ApDrawerStyle.float => 0.8,
  };

  /// Whether the page stays in place while a panel is laid over it.
  bool get isOverlay => switch (this) {
    ApDrawerStyle.none ||
    ApDrawerStyle.glass ||
    ApDrawerStyle.reveal ||
    ApDrawerStyle.liquid ||
    ApDrawerStyle.wipe => true,
    _ => false,
  };
}
