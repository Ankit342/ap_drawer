# ap_drawer showcase

A runnable demo of everything in the
[`ap_drawer`](https://github.com/Ankit342/ap_drawer) package, created by
**Ankit** ([@Ankit342](https://github.com/Ankit342)). It uses only mock data
and network images, and its layout adapts from phones to wide desktop
browsers.

**[▶ Live demo](https://ankit342.github.io/ap_drawer/)**

## Run

```bash
flutter pub get
flutter create . --platforms=web   # once, if the web folder is missing
flutter run -d chrome
```

## Things to try

- Open the menu with the button, by dragging from the edge, or close it with
  `Esc` on desktop.
- Try all fourteen transitions on the **Menu styles** page; the choice applies
  instantly.
- Change the brand palette, switch to dark mode, or pick Arabic to see a
  right-to-left layout.
- Resize the browser window: the top bar, grids and the bottom dock adapt, and
  the dock floats on wide screens.

## Credits

The animated bottom bar uses the
[`curved_navigation_bar_pro`](https://pub.dev/packages/curved_navigation_bar_pro)
package.
