import 'package:ap_drawer/ap_drawer.dart';
import 'package:material_ui/material_ui.dart';

/// Ready-made brand palettes inspired by ankitpoddar.dev and white-labelling.
enum ShowcasePalette {
  /// Sleek cyan & indigo inspired by ankitpoddar.dev.
  midnight(
    'Midnight',
    ApDrawerTheme(
      primaryColor: Color(0xFF0EA5E9),
      accentColor: Color(0xFF818CF8),
      highlightColor: Color(0xFF38BDF8),
      pageBackground: Color(0xFFF8FAFC),
      drawerBackground: Color(0xFFFFFFFF),
      surfaceColor: Color(0xFFFFFFFF),
      tileHoverColor: Color(0xFFF0F9FF),
      selectedTileColor: Color(0xFFE0F2FE),
      borderColor: Color(0xFFE2E8F0),
      textColor: Color(0xFF0F172A),
      mutedTextColor: Color(0xFF475569),
      subtleTextColor: Color(0xFF64748B),
      shadowColor: Color(0xFF0F172A),
    ),
  ),

  /// The package default navy theme.
  navy('Navy', ApDrawerTheme()),

  /// A calm emerald brand.
  emerald(
    'Emerald',
    ApDrawerTheme(
      primaryColor: Color(0xFF0F5132),
      accentColor: Color(0xFFE9B949),
      highlightColor: Color(0xFF2E9E6B),
      tileHoverColor: Color(0xFFEFF7F2),
      selectedTileColor: Color(0xFFE6F3EB),
      borderColor: Color(0xFFD7E8DD),
      textColor: Color(0xFF12281D),
      mutedTextColor: Color(0xFF4B6A58),
      subtleTextColor: Color(0xFF86A394),
    ),
  ),

  /// A warm sunset crimson brand.
  sunset(
    'Sunset',
    ApDrawerTheme(
      primaryColor: Color(0xFF7A1F3D),
      accentColor: Color(0xFFF59E0B),
      highlightColor: Color(0xFFE0524B),
      tileHoverColor: Color(0xFFFBF0F2),
      selectedTileColor: Color(0xFFFBE9EE),
      borderColor: Color(0xFFF0DADF),
      textColor: Color(0xFF2B1220),
      mutedTextColor: Color(0xFF7A4A5C),
      subtleTextColor: Color(0xFFA98A96),
    ),
  );

  const ShowcasePalette(this.label, this.lightTheme);

  /// Display label shown in palette selectors.
  final String label;

  /// Light mode theme tokens for this palette.
  final ApDrawerTheme lightTheme;

  /// Dark mode theme tokens matching ankitpoddar.dev (#070a14 / #0f1526).
  ApDrawerTheme get darkTheme {
    final base = const ApDrawerTheme.dark().copyWith(
      pageBackground: const Color(0xFF070A14),
      drawerBackground: const Color(0xFF0D1222),
      surfaceColor: const Color(0xFF0F1526),
      tileHoverColor: const Color(0xFF18213A),
      selectedTileColor: const Color(0xFF1E293B),
      borderColor: const Color(0xFF1E293B),
      textColor: const Color(0xFFF8FAFC),
      mutedTextColor: const Color(0xFF94A3B8),
      subtleTextColor: const Color(0xFF64748B),
      shadowColor: const Color(0xFF020617),
    );
    return switch (this) {
      ShowcasePalette.midnight => base.copyWith(
        primaryColor: const Color(0xFF38BDF8),
        accentColor: const Color(0xFF818CF8),
        highlightColor: const Color(0xFF38BDF8),
      ),
      ShowcasePalette.navy => base.copyWith(
        primaryColor: const Color(0xFF8FB3F2),
        accentColor: const Color(0xFFE0BC6A),
        highlightColor: const Color(0xFF6C93E0),
      ),
      ShowcasePalette.emerald => base.copyWith(
        primaryColor: const Color(0xFF34D399),
        accentColor: const Color(0xFFFBBF24),
        highlightColor: const Color(0xFF34D399),
      ),
      ShowcasePalette.sunset => base.copyWith(
        primaryColor: const Color(0xFFFB7185),
        accentColor: const Color(0xFFFBBF24),
        highlightColor: const Color(0xFFFB7185),
      ),
    };
  }
}
