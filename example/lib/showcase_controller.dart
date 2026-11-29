import 'package:ap_drawer/ap_drawer.dart';
import 'package:material_ui/material_ui.dart';

import 'strings.dart';

/// Ready-made brand palettes that demonstrate white-labelling.
enum ShowcasePalette {
  /// The package default.
  navy('Navy', ApDrawerTheme()),

  /// A green brand.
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

  /// A warm red brand.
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

  const ShowcasePalette(this.label, this.theme);

  /// Name displayed in the settings page.
  final String label;

  /// The light theme of this palette.
  final ApDrawerTheme theme;
}

/// Holds every setting the demo can change at runtime.
class ShowcaseController extends ChangeNotifier {
  /// Languages offered by the language button.
  static const List<ApLanguage> languages = <ApLanguage>[
    ApLanguage.english,
    ApLanguage.spanish,
    ApLanguage.french,
    ApLanguage.arabic,
  ];

  /// The drawer transition, shared by every page.
  final ApDrawerStyleController styles = ApDrawerStyleController();

  bool _dark = false;
  bool _rtl = false;
  String _languageCode = 'en';
  int _unread = 3;
  ShowcasePalette _palette = ShowcasePalette.navy;

  /// Whether the dark theme is active.
  bool get dark => _dark;

  /// Whether the layout is mirrored for right-to-left languages.
  bool get rtl => _rtl;

  /// The [ApLanguage.code] of the active language.
  String get languageCode => _languageCode;

  /// Number shown in the notification badge.
  int get unread => _unread;

  /// The active brand palette.
  ShowcasePalette get palette => _palette;

  /// The package theme derived from the dark flag and the palette.
  ApDrawerTheme get drawerTheme {
    if (!_dark) {
      return _palette.theme;
    }
    return const ApDrawerTheme.dark().copyWith(
      accentColor: _palette.theme.accentColor,
      highlightColor: _palette.theme.highlightColor,
    );
  }

  /// Translates [key] into the active language.
  String t(String key) => translate(_languageCode, key);

  /// Switches between the light and dark themes.
  void setDark(bool value) {
    _dark = value;
    notifyListeners();
  }

  /// Forces the layout direction.
  void setRtl(bool value) {
    _rtl = value;
    notifyListeners();
  }

  /// Changes the language. Arabic automatically enables right-to-left.
  void setLanguage(String code) {
    _languageCode = code;
    _rtl = code == 'ar';
    notifyListeners();
  }

  /// Picks the next language in [languages].
  void nextLanguage() {
    final index = languages.indexWhere((l) => l.code == _languageCode);
    setLanguage(languages[(index + 1) % languages.length].code);
  }

  /// Changes the brand palette.
  void setPalette(ShowcasePalette value) {
    _palette = value;
    notifyListeners();
  }

  /// Sets the badge count, never below zero.
  void setUnread(int value) {
    _unread = value < 0 ? 0 : value;
    notifyListeners();
  }

  @override
  void dispose() {
    styles.dispose();
    super.dispose();
  }
}

/// Gives every widget below it access to the [ShowcaseController].
class ShowcaseScope extends InheritedNotifier<ShowcaseController> {
  /// Creates a scope for [controller].
  const ShowcaseScope({
    required ShowcaseController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  /// Returns the controller and rebuilds the caller when it changes.
  static ShowcaseController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ShowcaseScope>();
    assert(scope != null, 'No ShowcaseScope found in the widget tree.');
    return scope!.notifier!;
  }
}
