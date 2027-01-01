import 'package:ap_drawer/ap_drawer.dart';
import 'package:material_ui/material_ui.dart';

import '../strings.dart';
import '../theme/showcase_theme.dart';

/// Holds every runtime setting shared across the showcase website.
class ShowcaseController extends ChangeNotifier {
  /// Languages offered by the language button.
  static const List<ApLanguage> languages = <ApLanguage>[
    ApLanguage.english,
    ApLanguage.spanish,
    ApLanguage.french,
    ApLanguage.arabic,
  ];

  /// The active drawer transition style, shared across every screen.
  final ApDrawerStyleController styles = ApDrawerStyleController(
    initial: ApDrawerStyle.cube,
  );

  bool _dark = true;
  bool _rtl = false;
  String _languageCode = 'en';
  int _unread = 3;
  ShowcasePalette _palette = ShowcasePalette.midnight;

  // Interactive drawer parameters used by both the shell and the Playground.
  ApDrawerDirection _direction = ApDrawerDirection.end;
  double _dragThreshold = 0.4;
  double _minFlingVelocity = 365;
  double _drawerWidthFraction = 0.72;
  int _animationDurationMs = 360;
  double _borderRadius = 28;
  bool _animateItems = true;
  bool _desktopRail = false;

  /// Whether dark theme is active.
  bool get dark => _dark;

  /// Whether right-to-left layout is active.
  bool get rtl => _rtl;

  /// Active language code.
  String get languageCode => _languageCode;

  /// Unread notification badge count.
  int get unread => _unread;

  /// Active brand palette.
  ShowcasePalette get palette => _palette;

  /// Logical side from which the drawer opens.
  ApDrawerDirection get direction => _direction;

  /// Drag progress threshold (0..1) to commit opening.
  double get dragThreshold => _dragThreshold;

  /// Minimum horizontal velocity (px/s) for a fling to override threshold.
  double get minFlingVelocity => _minFlingVelocity;

  /// Fraction of phone width used by playground previews.
  double get drawerWidthFraction => _drawerWidthFraction;

  /// Transition duration in milliseconds.
  int get animationDurationMs => _animationDurationMs;

  /// Content corner radius when drawer opens.
  double get borderRadius => _borderRadius;

  /// Whether drawer items stagger in on open.
  bool get animateItems => _animateItems;

  /// Whether the adaptive desktop sidebar rail activates at >= 1200 px.
  bool get desktopRail => _desktopRail;

  /// Resolved [ApDrawerTheme] for the active mode and palette.
  ApDrawerTheme get drawerTheme =>
      _dark ? _palette.darkTheme : _palette.lightTheme;

  /// Looks up a localized UI label.
  String t(String key) => translate(_languageCode, key);

  /// Updates dark mode.
  void setDark(bool value) {
    _dark = value;
    notifyListeners();
  }

  /// Updates RTL layout direction.
  void setRtl(bool value) {
    _rtl = value;
    notifyListeners();
  }

  /// Updates language (automatically turns on RTL for Arabic).
  void setLanguage(String code) {
    _languageCode = code;
    _rtl = code == 'ar';
    notifyListeners();
  }

  /// Cycles to the next supported language.
  void nextLanguage() {
    final index = languages.indexWhere((l) => l.code == _languageCode);
    setLanguage(languages[(index + 1) % languages.length].code);
  }

  /// Updates brand palette.
  void setPalette(ShowcasePalette value) {
    _palette = value;
    notifyListeners();
  }

  /// Updates unread count (clamped to >= 0).
  void setUnread(int value) {
    _unread = value < 0 ? 0 : value;
    notifyListeners();
  }

  /// Updates drawer direction (`start` or `end`).
  void setDirection(ApDrawerDirection value) {
    _direction = value;
    notifyListeners();
  }

  /// Updates custom drag threshold.
  void setDragThreshold(double value) {
    _dragThreshold = value.clamp(0.1, 0.9);
    notifyListeners();
  }

  /// Updates minimum fling velocity.
  void setMinFlingVelocity(double value) {
    _minFlingVelocity = value.clamp(100, 900);
    notifyListeners();
  }

  /// Updates drawer width fraction for previews.
  void setDrawerWidthFraction(double value) {
    _drawerWidthFraction = value.clamp(0.5, 0.85);
    notifyListeners();
  }

  /// Updates animation duration in ms.
  void setAnimationDurationMs(int value) {
    _animationDurationMs = value.clamp(150, 700);
    notifyListeners();
  }

  /// Updates content border radius.
  void setBorderRadius(double value) {
    _borderRadius = value.clamp(0, 40);
    notifyListeners();
  }

  /// Updates staggered item entrance flag.
  void setAnimateItems(bool value) {
    _animateItems = value;
    notifyListeners();
  }

  /// Enables or disables the adaptive desktop sidebar rail.
  void setDesktopRail(bool value) {
    _desktopRail = value;
    notifyListeners();
  }

  /// Restores playground controls to defaults.
  void resetPlayground() {
    _direction = ApDrawerDirection.end;
    _dragThreshold = 0.4;
    _minFlingVelocity = 365;
    _drawerWidthFraction = 0.72;
    _animationDurationMs = 360;
    _borderRadius = 28;
    _animateItems = true;
    styles.select(ApDrawerStyle.cube);
    notifyListeners();
  }

  @override
  void dispose() {
    styles.dispose();
    super.dispose();
  }
}

/// Provides [ShowcaseController] to the widget tree.
class ShowcaseScope extends InheritedNotifier<ShowcaseController> {
  /// Creates a scope for [controller].
  const ShowcaseScope({
    required ShowcaseController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  /// Reads the nearest [ShowcaseController] and subscribes to updates.
  static ShowcaseController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ShowcaseScope>();
    assert(scope != null, 'No ShowcaseScope found in the widget tree.');
    return scope!.notifier!;
  }
}
