import 'package:ap_drawer/ap_drawer.dart';
import 'package:material_ui/material_ui.dart';

/// A network image with a quiet placeholder, so the demo needs no assets.
class NetImage extends StatelessWidget {
  /// Creates an image loaded from [url].
  const NetImage(this.url, {this.height, this.radius = 16, super.key});

  /// Where the image is loaded from.
  final String url;

  /// Fixed height of the image box.
  final double? height;

  /// Corner radius.
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    Widget placeholder([IconData? icon]) => Container(
      height: height,
      width: double.infinity,
      color: theme.tileHoverColor,
      alignment: Alignment.center,
      child: icon == null
          ? null
          : Icon(icon, color: theme.subtleTextColor, size: 28),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        url,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : placeholder(),
        errorBuilder: (_, _, _) => placeholder(Icons.image_outlined),
      ),
    );
  }
}
