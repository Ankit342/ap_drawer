import 'package:flutter/widgets.dart';

/// A language choice offered by the language button.
@immutable
class ApLanguage {
  /// Creates a language entry.
  const ApLanguage({
    required this.code,
    required this.name,
    this.flag = '',
    this.region = '',
  });

  /// English (United States).
  static const ApLanguage english = ApLanguage(
    code: 'en',
    name: 'English',
    flag: '🇺🇸',
    region: 'United States',
  );

  /// Spanish (Latin America).
  static const ApLanguage spanish = ApLanguage(
    code: 'es-419',
    name: 'Español',
    flag: '🇲🇽',
    region: 'Latinoamérica',
  );

  /// French (France).
  static const ApLanguage french = ApLanguage(
    code: 'fr',
    name: 'Français',
    flag: '🇫🇷',
    region: 'France',
  );

  /// Arabic, useful for demonstrating right-to-left layouts.
  static const ApLanguage arabic = ApLanguage(
    code: 'ar',
    name: 'العربية',
    flag: '🇸🇦',
    region: 'العالم العربي',
  );

  /// Machine-readable code, such as `en` or `es-419`.
  final String code;

  /// Name shown to the user, written in the language itself.
  final String name;

  /// Emoji flag displayed next to the name. May be empty.
  final String flag;

  /// Optional region description shown under the name in the picker.
  final String region;

  @override
  bool operator ==(Object other) => other is ApLanguage && other.code == code;

  @override
  int get hashCode => code.hashCode;
}
