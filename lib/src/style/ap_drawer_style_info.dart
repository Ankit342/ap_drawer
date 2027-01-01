import '../core/ap_drawer.dart';

/// Broad grouping for filtering [ApDrawerStyle] entries in pickers/galleries.
enum ApDrawerStyleCategory {
  /// Standard glide and overlay panels.
  classic('Classic'),

  /// Perspective 3D transitions.
  threeD('3D'),

  /// Web, macOS, and Windows desktop perspective transitions.
  desktop('Desktop'),

  /// Physics and motion-driven transitions.
  motion('Motion'),

  /// Blur, liquid, morph, and glass visual transitions.
  creative('Creative'),

  /// Geometric, iris, shutter, wipe, and mask reveals.
  reveal('Reveal');

  const ApDrawerStyleCategory(this.label);

  /// Human-readable category name.
  final String label;
}

/// Human-readable metadata for each [ApDrawerStyle].
extension ApDrawerStyleInfo on ApDrawerStyle {
  /// Short display name.
  String get label => switch (this) {
    // Classic (2)
    ApDrawerStyle.none => 'Classic',
    ApDrawerStyle.slide => 'Slide',
    // 3D (12)
    ApDrawerStyle.tilt => 'Tilt',
    ApDrawerStyle.cube => 'Cube',
    ApDrawerStyle.door => 'Door',
    ApDrawerStyle.fold => 'Fold',
    ApDrawerStyle.flip => 'Flip',
    ApDrawerStyle.carousel => 'Carousel',
    ApDrawerStyle.hinge => 'Hinge',
    ApDrawerStyle.bookOpen => 'Book Open',
    ApDrawerStyle.rotate => 'Rotate',
    ApDrawerStyle.swing => 'Swing',
    ApDrawerStyle.perspective => 'Perspective',
    ApDrawerStyle.pageTurn => 'Page Turn',
    // Desktop (8)
    ApDrawerStyle.macStage => 'macOS Stage',
    ApDrawerStyle.windowsFluent => 'Windows Fluent',
    ApDrawerStyle.webSplit => 'Web Split',
    ApDrawerStyle.browserTab => 'Browser Tab',
    ApDrawerStyle.dockZoom => 'Dock Zoom',
    ApDrawerStyle.aeroGlass => 'Aero Glass',
    ApDrawerStyle.sidebarSlide => 'Sidebar Slide',
    ApDrawerStyle.spotlightOverlay => 'Spotlight',
    // Motion (12)
    ApDrawerStyle.float => 'Float',
    ApDrawerStyle.parallax => 'Parallax',
    ApDrawerStyle.stack => 'Stack',
    ApDrawerStyle.pivot => 'Pivot',
    ApDrawerStyle.spring => 'Spring',
    ApDrawerStyle.zoomFade => 'Zoom Fade',
    ApDrawerStyle.drop => 'Drop',
    ApDrawerStyle.rise => 'Rise',
    ApDrawerStyle.elastic => 'Elastic',
    ApDrawerStyle.bounce => 'Bounce',
    ApDrawerStyle.overshoot => 'Overshoot',
    ApDrawerStyle.depth => 'Depth',
    // Creative (7)
    ApDrawerStyle.glass => 'Glass',
    ApDrawerStyle.liquid => 'Liquid',
    ApDrawerStyle.glassReveal => 'Glass Reveal',
    ApDrawerStyle.wave => 'Wave',
    ApDrawerStyle.ripple => 'Ripple',
    ApDrawerStyle.morph => 'Morph',
    ApDrawerStyle.depthBlur => 'Depth Blur',
    // Reveal (11)
    ApDrawerStyle.reveal => 'Reveal',
    ApDrawerStyle.wipe => 'Wipe',
    ApDrawerStyle.curtain => 'Curtain',
    ApDrawerStyle.shutter => 'Shutter',
    ApDrawerStyle.iris => 'Iris',
    ApDrawerStyle.splitReveal => 'Split Reveal',
    ApDrawerStyle.maskReveal => 'Diamond Mask',
    ApDrawerStyle.circleExpand => 'Circle Expand',
    ApDrawerStyle.diagonalReveal => 'Diagonal Sweep',
    ApDrawerStyle.verticalReveal => 'Vertical Roll',
    ApDrawerStyle.scanline => 'Scanline',
  };

  /// Category used for grouping and filtering styles.
  ApDrawerStyleCategory get category => switch (this) {
    ApDrawerStyle.none || ApDrawerStyle.slide => ApDrawerStyleCategory.classic,
    ApDrawerStyle.tilt ||
    ApDrawerStyle.cube ||
    ApDrawerStyle.door ||
    ApDrawerStyle.fold ||
    ApDrawerStyle.flip ||
    ApDrawerStyle.carousel ||
    ApDrawerStyle.hinge ||
    ApDrawerStyle.bookOpen ||
    ApDrawerStyle.rotate ||
    ApDrawerStyle.swing ||
    ApDrawerStyle.perspective ||
    ApDrawerStyle.pageTurn => ApDrawerStyleCategory.threeD,
    ApDrawerStyle.macStage ||
    ApDrawerStyle.windowsFluent ||
    ApDrawerStyle.webSplit ||
    ApDrawerStyle.browserTab ||
    ApDrawerStyle.dockZoom ||
    ApDrawerStyle.aeroGlass ||
    ApDrawerStyle.sidebarSlide ||
    ApDrawerStyle.spotlightOverlay => ApDrawerStyleCategory.desktop,
    ApDrawerStyle.float ||
    ApDrawerStyle.parallax ||
    ApDrawerStyle.stack ||
    ApDrawerStyle.pivot ||
    ApDrawerStyle.spring ||
    ApDrawerStyle.zoomFade ||
    ApDrawerStyle.drop ||
    ApDrawerStyle.rise ||
    ApDrawerStyle.elastic ||
    ApDrawerStyle.bounce ||
    ApDrawerStyle.overshoot ||
    ApDrawerStyle.depth => ApDrawerStyleCategory.motion,
    ApDrawerStyle.glass ||
    ApDrawerStyle.liquid ||
    ApDrawerStyle.glassReveal ||
    ApDrawerStyle.wave ||
    ApDrawerStyle.ripple ||
    ApDrawerStyle.morph ||
    ApDrawerStyle.depthBlur => ApDrawerStyleCategory.creative,
    ApDrawerStyle.reveal ||
    ApDrawerStyle.wipe ||
    ApDrawerStyle.curtain ||
    ApDrawerStyle.shutter ||
    ApDrawerStyle.iris ||
    ApDrawerStyle.splitReveal ||
    ApDrawerStyle.maskReveal ||
    ApDrawerStyle.circleExpand ||
    ApDrawerStyle.diagonalReveal ||
    ApDrawerStyle.verticalReveal ||
    ApDrawerStyle.scanline => ApDrawerStyleCategory.reveal,
  };

  /// One-line description of the transition.
  String get description => switch (this) {
    ApDrawerStyle.none => 'Plain side panel over a dimmed page',
    ApDrawerStyle.slide => 'Page glides aside and shrinks slightly',
    ApDrawerStyle.tilt => 'Page leans back in perspective',
    ApDrawerStyle.cube => 'Page and menu turn like faces of a cube',
    ApDrawerStyle.door => 'Page swings open on a hinge',
    ApDrawerStyle.fold =>
      'Menu swings open as a single hinged sheet in perspective',
    ApDrawerStyle.flip => 'Menu flips smoothly around its vertical axis',
    ApDrawerStyle.carousel => 'Page and menu orbit like carousel panels',
    ApDrawerStyle.hinge => 'Menu swings into place from a top corner hinge',
    ApDrawerStyle.bookOpen => 'Deep 3D book-opening spread with spine shading',
    ApDrawerStyle.rotate => 'Menu fans smoothly into view with rotation',
    ApDrawerStyle.swing => 'Natural pendulum swing anchored to the drawer edge',
    ApDrawerStyle.perspective =>
      'Deep vanishing-point 3D tilt across the viewport',
    ApDrawerStyle.pageTurn =>
      'Curling corner page-turn illusion revealing menu',
    ApDrawerStyle.macStage =>
      'macOS Stage Manager angled window beside the sidebar',
    ApDrawerStyle.windowsFluent =>
      'WinUI 3 translucent Fluent Mica floating panel',
    ApDrawerStyle.webSplit =>
      'Desktop split-pane push without shrinking page height',
    ApDrawerStyle.browserTab =>
      'Arc-style space card recedes while sidebar floats in',
    ApDrawerStyle.dockZoom =>
      'Deep Z-perspective zoom recession with edge shadow',
    ApDrawerStyle.aeroGlass =>
      'Layered translucent glass rim with dual-axis page tilt',
    ApDrawerStyle.sidebarSlide =>
      'Flat Linear/Slack desktop sidebar glide push',
    ApDrawerStyle.spotlightOverlay =>
      'macOS Spotlight frosted floating panel with subtle scale',
    ApDrawerStyle.float => 'Page drifts away as a tilted card',
    ApDrawerStyle.parallax => 'Page pushes aside, menu glides in behind',
    ApDrawerStyle.stack => 'Page becomes a card on a stacked deck',
    ApDrawerStyle.pivot => 'Page swings away around its corner',
    ApDrawerStyle.spring => 'Crisp physics-inspired glide with soft settle',
    ApDrawerStyle.zoomFade => 'Menu zooms and fades in as page pulls back',
    ApDrawerStyle.drop => 'Menu glides smoothly down from the top edge',
    ApDrawerStyle.rise => 'Menu rises smoothly up from the bottom edge',
    ApDrawerStyle.elastic => 'Playful elastic glide that settles cleanly',
    ApDrawerStyle.bounce => 'Subtle tactile bounce settle on drawer arrival',
    ApDrawerStyle.overshoot => 'Slides slightly past target then snaps home',
    ApDrawerStyle.depth => 'Multi-layer Z-depth push with recessed shading',
    ApDrawerStyle.glass => 'Frosted panel blurs the page behind it',
    ApDrawerStyle.liquid => 'Menu flows in with a liquid edge',
    ApDrawerStyle.glassReveal =>
      'Frosted translucent panel sweeps open cleanly',
    ApDrawerStyle.wave => 'Animated sinusoidal wave edge sweeps across menu',
    ApDrawerStyle.ripple => 'Expanding ripple ring unveils the menu overlay',
    ApDrawerStyle.morph => 'Morphs smoothly from compact pill to full panel',
    ApDrawerStyle.depthBlur => 'Progressive blur depth behind the drawer menu',
    ApDrawerStyle.reveal => 'Menu blooms open from the corner',
    ApDrawerStyle.wipe => 'Menu is revealed by a diagonal sweeping mask',
    ApDrawerStyle.curtain => 'Menu opens outward from the center like curtains',
    ApDrawerStyle.shutter => 'Multi-slat Venetian shutter reveal across menu',
    ApDrawerStyle.iris => 'Circular aperture expands from the panel center',
    ApDrawerStyle.splitReveal =>
      'Menu expands symmetrically from its horizontal midline',
    ApDrawerStyle.maskReveal => 'Animated geometric diamond clip reveal',
    ApDrawerStyle.circleExpand => 'Circular expansion anchored at drawer edge',
    ApDrawerStyle.diagonalReveal => 'Corner-to-corner diagonal sweeping mask',
    ApDrawerStyle.verticalReveal => 'Smooth top-to-bottom rolling panel reveal',
    ApDrawerStyle.scanline => 'Progressive horizontal scanline bars reveal',
  };

  /// The page scale that looks best for this style when the drawer is open.
  ///
  /// Styles that keep the page still return `1.0`.
  double get recommendedMinScale => switch (this) {
    ApDrawerStyle.none ||
    ApDrawerStyle.glass ||
    ApDrawerStyle.glassReveal ||
    ApDrawerStyle.windowsFluent ||
    ApDrawerStyle.spotlightOverlay ||
    ApDrawerStyle.webSplit ||
    ApDrawerStyle.sidebarSlide ||
    ApDrawerStyle.reveal ||
    ApDrawerStyle.liquid ||
    ApDrawerStyle.wave ||
    ApDrawerStyle.ripple ||
    ApDrawerStyle.morph ||
    ApDrawerStyle.depthBlur ||
    ApDrawerStyle.fold ||
    ApDrawerStyle.wipe ||
    ApDrawerStyle.drop ||
    ApDrawerStyle.rise ||
    ApDrawerStyle.curtain ||
    ApDrawerStyle.shutter ||
    ApDrawerStyle.iris ||
    ApDrawerStyle.splitReveal ||
    ApDrawerStyle.maskReveal ||
    ApDrawerStyle.circleExpand ||
    ApDrawerStyle.diagonalReveal ||
    ApDrawerStyle.verticalReveal ||
    ApDrawerStyle.scanline ||
    ApDrawerStyle.parallax => 1.0,
    ApDrawerStyle.slide ||
    ApDrawerStyle.cube ||
    ApDrawerStyle.flip ||
    ApDrawerStyle.overshoot => 0.94,
    ApDrawerStyle.spring ||
    ApDrawerStyle.carousel ||
    ApDrawerStyle.elastic ||
    ApDrawerStyle.bounce => 0.92,
    ApDrawerStyle.door ||
    ApDrawerStyle.hinge ||
    ApDrawerStyle.bookOpen ||
    ApDrawerStyle.rotate ||
    ApDrawerStyle.swing ||
    ApDrawerStyle.aeroGlass => 0.9,
    ApDrawerStyle.pivot || ApDrawerStyle.zoomFade => 0.88,
    ApDrawerStyle.stack ||
    ApDrawerStyle.macStage ||
    ApDrawerStyle.pageTurn ||
    ApDrawerStyle.depth => 0.86,
    ApDrawerStyle.tilt ||
    ApDrawerStyle.browserTab ||
    ApDrawerStyle.dockZoom ||
    ApDrawerStyle.perspective => 0.84,
    ApDrawerStyle.float => 0.8,
  };

  /// Whether the page stays in place while a panel is laid over it.
  bool get isOverlay => switch (this) {
    ApDrawerStyle.none ||
    ApDrawerStyle.glass ||
    ApDrawerStyle.glassReveal ||
    ApDrawerStyle.windowsFluent ||
    ApDrawerStyle.spotlightOverlay ||
    ApDrawerStyle.reveal ||
    ApDrawerStyle.liquid ||
    ApDrawerStyle.wave ||
    ApDrawerStyle.ripple ||
    ApDrawerStyle.morph ||
    ApDrawerStyle.depthBlur ||
    ApDrawerStyle.wipe ||
    ApDrawerStyle.drop ||
    ApDrawerStyle.rise ||
    ApDrawerStyle.curtain ||
    ApDrawerStyle.shutter ||
    ApDrawerStyle.iris ||
    ApDrawerStyle.splitReveal ||
    ApDrawerStyle.maskReveal ||
    ApDrawerStyle.circleExpand ||
    ApDrawerStyle.diagonalReveal ||
    ApDrawerStyle.verticalReveal ||
    ApDrawerStyle.scanline => true,
    _ => false,
  };
}
