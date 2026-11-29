import 'package:flutter/widgets.dart';

/// Colors, typography and shape values shared by every widget in `ap_drawer`.
///
/// Every value has a sensible default, so `const ApDrawerTheme()` works out of
/// the box. Use [copyWith] to white-label the package with your own brand, and
/// provide the result to a subtree with [ApDrawerThemeScope].
@immutable
class ApDrawerTheme {
  /// Creates a theme. All arguments are optional.
  const ApDrawerTheme({
    this.primaryColor = const Color(0xFF142B4D),
    this.accentColor = const Color(0xFFC9A24B),
    this.highlightColor = const Color(0xFF416CC1),
    this.pageBackground = const Color(0xFFFFFFFF),
    this.drawerBackground = const Color(0xFFFFFFFF),
    this.surfaceColor = const Color(0xFFFFFFFF),
    this.tileHoverColor = const Color(0xFFF0F4FA),
    this.selectedTileColor = const Color(0xFFF3F6FB),
    this.borderColor = const Color(0xFFE1E8F2),
    this.textColor = const Color(0xFF1B2B45),
    this.mutedTextColor = const Color(0xFF53647E),
    this.subtleTextColor = const Color(0xFF8995A5),
    this.dangerColor = const Color(0xFFDC4545),
    this.shadowColor = const Color(0xFF233B62),
    this.fontFamily,
    this.fontPackage,
    this.tileRadius = 12,
    this.panelRadius = 20,
    this.contentRadius = 28,
  });

  /// A dark variant of the default theme.
  const ApDrawerTheme.dark()
    : primaryColor = const Color(0xFF8FB3F2),
      accentColor = const Color(0xFFE0BC6A),
      highlightColor = const Color(0xFF6C93E0),
      pageBackground = const Color(0xFF0E1625),
      drawerBackground = const Color(0xFF111B2E),
      surfaceColor = const Color(0xFF16233A),
      tileHoverColor = const Color(0xFF1C2B46),
      selectedTileColor = const Color(0xFF203050),
      borderColor = const Color(0xFF263754),
      textColor = const Color(0xFFE8EEF9),
      mutedTextColor = const Color(0xFFA9B7CF),
      subtleTextColor = const Color(0xFF7C8BA6),
      dangerColor = const Color(0xFFFF7A7A),
      shadowColor = const Color(0xFF000000),
      fontFamily = null,
      fontPackage = null,
      tileRadius = 12,
      panelRadius = 20,
      contentRadius = 28;

  /// Brand color for strong text, selected icons and filled buttons.
  final Color primaryColor;

  /// Secondary brand color for small highlights such as icons and bullets.
  final Color accentColor;

  /// Color of the small bar next to section titles.
  final Color highlightColor;

  /// Background behind the page content.
  final Color pageBackground;

  /// Background of the drawer menu layer.
  final Color drawerBackground;

  /// Background of raised panels such as the drawer footer card.
  final Color surfaceColor;

  /// Background of icon containers and hovered tiles.
  final Color tileHoverColor;

  /// Background of a selected or expanded tile.
  final Color selectedTileColor;

  /// Color of borders and dividers.
  final Color borderColor;

  /// Default text color.
  final Color textColor;

  /// Color of secondary text and icons.
  final Color mutedTextColor;

  /// Color of the least prominent text, such as section captions.
  final Color subtleTextColor;

  /// Color of destructive actions and unread badges.
  final Color dangerColor;

  /// Base color from which soft shadows are derived.
  final Color shadowColor;

  /// Font family applied to every text style created by this theme.
  ///
  /// When `null`, the ambient font of your app is used. If the font is
  /// bundled in another package, also set [fontPackage].
  final String? fontFamily;

  /// Package that bundles [fontFamily], if any.
  final String? fontPackage;

  /// Corner radius of navigation tiles.
  final double tileRadius;

  /// Corner radius of raised panels.
  final double panelRadius;

  /// Corner radius of the page content while the drawer is open.
  final double contentRadius;

  /// A readable color to draw on top of [primaryColor], chosen by luminance so
  /// icons and text stay legible in both light and dark themes.
  Color get onPrimaryColor => primaryColor.computeLuminance() > 0.5
      ? const Color(0xFF0B1220)
      : const Color(0xFFFFFFFF);

  /// Returns the theme provided by the nearest [ApDrawerThemeScope], or the
  /// default theme when there is none.
  static ApDrawerTheme of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<ApDrawerThemeScope>()
            ?.theme ??
        const ApDrawerTheme();
  }

  /// Creates a [TextStyle] that uses this theme's [fontFamily].
  TextStyle textStyle({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? letterSpacing,
    double? height,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      package: fontPackage,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? textColor,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  /// Returns a copy of this theme with the given fields replaced.
  ApDrawerTheme copyWith({
    Color? primaryColor,
    Color? accentColor,
    Color? highlightColor,
    Color? pageBackground,
    Color? drawerBackground,
    Color? surfaceColor,
    Color? tileHoverColor,
    Color? selectedTileColor,
    Color? borderColor,
    Color? textColor,
    Color? mutedTextColor,
    Color? subtleTextColor,
    Color? dangerColor,
    Color? shadowColor,
    String? fontFamily,
    String? fontPackage,
    double? tileRadius,
    double? panelRadius,
    double? contentRadius,
  }) {
    return ApDrawerTheme(
      primaryColor: primaryColor ?? this.primaryColor,
      accentColor: accentColor ?? this.accentColor,
      highlightColor: highlightColor ?? this.highlightColor,
      pageBackground: pageBackground ?? this.pageBackground,
      drawerBackground: drawerBackground ?? this.drawerBackground,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      tileHoverColor: tileHoverColor ?? this.tileHoverColor,
      selectedTileColor: selectedTileColor ?? this.selectedTileColor,
      borderColor: borderColor ?? this.borderColor,
      textColor: textColor ?? this.textColor,
      mutedTextColor: mutedTextColor ?? this.mutedTextColor,
      subtleTextColor: subtleTextColor ?? this.subtleTextColor,
      dangerColor: dangerColor ?? this.dangerColor,
      shadowColor: shadowColor ?? this.shadowColor,
      fontFamily: fontFamily ?? this.fontFamily,
      fontPackage: fontPackage ?? this.fontPackage,
      tileRadius: tileRadius ?? this.tileRadius,
      panelRadius: panelRadius ?? this.panelRadius,
      contentRadius: contentRadius ?? this.contentRadius,
    );
  }
}

/// Provides an [ApDrawerTheme] to every `ap_drawer` widget below it.
class ApDrawerThemeScope extends InheritedWidget {
  /// Creates a scope that exposes [theme] to its descendants.
  const ApDrawerThemeScope({
    required this.theme,
    required super.child,
    super.key,
  });

  /// The theme made available to descendants.
  final ApDrawerTheme theme;

  @override
  bool updateShouldNotify(ApDrawerThemeScope oldWidget) =>
      !identical(theme, oldWidget.theme);
}
