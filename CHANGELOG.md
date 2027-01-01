## 0.2.0

* **Fixed (#1):** Active `ApBottomBar` indicator pill now stays aligned with its matching tab in right-to-left (RTL) layouts across all transitions.
* **Fixed:** `ApDrawerStyle.fold` now animates as a single hinged 3D sheet (no two-piece split, no `GlobalKey` conflict, preserves scroll & focus state) and `ApDrawerShell` no longer tints a contrasting accent background behind it.
* **Fixed:** Off-screen menu items and covered page content can no longer steal keyboard focus.
* **Added:** Keyboard accessibility & focus management — opening moves focus into the drawer menu scope, `Tab` stays contained inside the menu, `Escape` closes the drawer, and focus returns to the trigger control.
* **Added:** Custom gesture controls — `dragThreshold` (default `0.4`) and `minFlingVelocity` (default `365 px/s`) on `ApDrawer`, `ApDrawerShell`, and `ApScaffold`, plus safe drag-to-close on open drawers.
* **Added:** `ApDrawerStyleCategory` grouping (`classic`, `threeD`, `motion`, `creative`) for filtering styles in pickers and galleries.
* **Added:** Optional `floating`, `showLabel`, `useSafeArea`, `elevation`, `animationDuration`, and `animationCurve` parameters on `ApBottomBar`.
* **Performance:** `RepaintBoundary` isolation on page, menu, and bottom bar; cached page subtree inside `AnimatedBuilder`; linear scale & translation release during drags; skipped off-screen shadow allocations while closed; and `MediaQuery.disableAnimationsOf` reduced-motion support.
* **Example & Demo:** Rebuilt the web showcase into a modular app (`screens/`, `state/`, `theme/`, `widgets/`) with live interactive mobile phone previews for all 14 styles, a Playground with copyable Dart code, an RTL Bottom Bar lab, dark Midnight Cyan theme inspired by `ankitpoddar.dev`, and Android/iOS runner directories.
* **CI/CD:** Upgraded GitHub Actions workflows for automated verification, GitHub Pages deployment, tag-based GitHub Releases, and OIDC pub.dev publishing.

## 0.1.0

* Initial release of `ap_drawer` by Ankit.
* Includes `ApDrawer` with 14 transition styles (`slide`, `tilt`, `cube`, `door`, `float`, `parallax`, `stack`, `pivot`, `fold`, `glass`, `liquid`, `reveal`, `wipe`, `none`).
* Ready-made `ApDrawerShell` and `ApScaffold` widgets for complete navigation layouts.
* Built-in `ApTopBar`, `ApBottomBar`, `ApLanguageButton`, `ApDrawerStylePicker`, `ApProfileHeader`, `ApDrawerFooter`, `ApNavTile`, `ApLogo`, and `ApSectionTitle`.
* Full theming support via `ApDrawerTheme` and `ApDrawerThemeScope`.
* Configurable safe areas via `ApSafeArea`.
* Support for right-to-left (RTL) layouts, web, and desktop.
