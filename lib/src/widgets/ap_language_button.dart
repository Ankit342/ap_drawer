import 'package:material_ui/material_ui.dart';

import '../models/ap_language.dart';
import '../theme/ap_drawer_theme.dart';

/// A compact button that opens a menu for choosing a language.
///
/// The widget is stateless and has no dependency on a localization solution:
/// it reports the selected [ApLanguage.code] through [onChanged].
class ApLanguageButton extends StatelessWidget {
  /// Creates a language button.
  const ApLanguageButton({
    required this.languages,
    required this.currentCode,
    required this.onChanged,
    this.isLoading = false,
    this.menuTitle = 'SELECT LANGUAGE',
    this.compact = false,
    super.key,
  });

  /// The languages offered in the menu. Must not be empty.
  final List<ApLanguage> languages;

  /// The [ApLanguage.code] of the active language.
  final String currentCode;

  /// Called with the chosen code when the user picks a different language.
  final ValueChanged<String> onChanged;

  /// Replaces the arrow with a progress indicator and disables the button.
  final bool isLoading;

  /// Caption shown at the top of the menu.
  final String menuTitle;

  /// Shows only the flag (or the short code when there is no flag), which
  /// saves space on narrow screens.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    assert(languages.isNotEmpty, 'languages must not be empty');
    final theme = ApDrawerTheme.of(context);
    final selected = languages.firstWhere(
      (language) => language.code == currentCode,
      orElse: () => languages.first,
    );
    final radius = BorderRadius.circular(14);
    final showText = !compact || selected.flag.isEmpty;

    return Builder(
      builder: (buttonContext) {
        return Material(
          color: theme.tileHoverColor,
          borderRadius: radius,
          child: InkWell(
            onTap: isLoading
                ? null
                : () => _showPicker(buttonContext, theme, selected),
            borderRadius: radius,
            child: Container(
              height: 42,
              padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 11),
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: theme.borderColor),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (selected.flag.isNotEmpty)
                    Text(selected.flag, style: const TextStyle(fontSize: 17)),
                  if (selected.flag.isNotEmpty && showText)
                    const SizedBox(width: 7),
                  if (showText)
                    Text(
                      compact
                          ? selected.code.split('-').first.toUpperCase()
                          : selected.name,
                      style: theme.textStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: theme.primaryColor,
                        letterSpacing: 0.4,
                      ),
                    ),
                  const SizedBox(width: 5),
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: isLoading
                        ? CircularProgressIndicator(
                            strokeWidth: 1.7,
                            color: theme.accentColor,
                          )
                        : Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 19,
                            color: theme.accentColor,
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showPicker(
    BuildContext buttonContext,
    ApDrawerTheme theme,
    ApLanguage selected,
  ) {
    final button = buttonContext.findRenderObject()! as RenderBox;
    final overlay =
        Navigator.of(buttonContext).overlay!.context.findRenderObject()!
            as RenderBox;
    final buttonRect =
        button.localToGlobal(Offset.zero, ancestor: overlay) & button.size;
    final position = RelativeRect.fromRect(
      buttonRect,
      Offset.zero & overlay.size,
    );

    showMenu<String>(
      context: buttonContext,
      position: position,
      elevation: 10,
      color: theme.surfaceColor,
      constraints: const BoxConstraints(minWidth: 205, maxWidth: 240),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: BorderSide(color: theme.borderColor),
      ),
      items: <PopupMenuEntry<String>>[
        PopupMenuItem<String>(
          enabled: false,
          height: 38,
          child: Text(
            menuTitle,
            style: theme.textStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: theme.mutedTextColor,
              letterSpacing: 1.2,
            ),
          ),
        ),
        for (final language in languages)
          PopupMenuItem<String>(
            value: language.code,
            height: 62,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            child: _LanguageRow(
              language: language,
              selected: language.code == selected.code,
              theme: theme,
            ),
          ),
      ],
    ).then((code) {
      if (code != null && code != selected.code) {
        onChanged(code);
      }
    });
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.language,
    required this.selected,
    required this.theme,
  });

  final ApLanguage language;
  final bool selected;
  final ApDrawerTheme theme;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? theme.selectedTileColor : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: selected
              ? theme.accentColor.withValues(alpha: 0.35)
              : Colors.transparent,
        ),
      ),
      child: Row(
        children: <Widget>[
          if (language.flag.isNotEmpty) ...<Widget>[
            Container(
              width: 39,
              height: 39,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.surfaceColor,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: theme.borderColor),
              ),
              child: Text(language.flag, style: const TextStyle(fontSize: 21)),
            ),
            const SizedBox(width: 11),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  language.name,
                  style: theme.textStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: theme.primaryColor,
                  ),
                ),
                if (language.region.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    language.region,
                    style: theme.textStyle(
                      fontSize: 9,
                      color: theme.mutedTextColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (selected)
            Icon(
              Icons.check_circle_rounded,
              size: 18,
              color: theme.accentColor,
            ),
        ],
      ),
    );
  }
}
