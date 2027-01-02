## 0.2.3

* **Integrated our own [`ap_bottom_bar`](https://pub.dev/packages/ap_bottom_bar) package:** `ApBottomBar` in `ap_drawer` is now a thin theme-aware wrapper over the standalone zero-dependency `ap_bottom_bar` package — unlocking all **6 bar shapes** (`curvedNotch`, `convexBump`, `floatingPill`, `flatIndicator`, `spotlight`, `splitIsland`), **20 built-in style presets**, badges, disabled items, and custom `iconWidget` (SVG/Lottie/Image) support while keeping zero third-party UI dependencies.
* **Updated example Bottom Bar Lab** to interactively switch between all 6 shapes and 20 presets in both LTR and RTL.

## 0.2.2

* **Breaking-free upgrade — Zero third-party UI dependencies:** Replaced `curved_navigation_bar_pro` with a built-in, zero-dependency curved notched `ApBottomBar` built purely on `package:material_ui` — **completely removes the need for `MaterialUiCompatibilityBridge`** (0 analyzer errors, 0 deprecation infos!) and adds native RTL mirroring + per-tab `badgeCount`.
* **Added:** Imperative **`showApDrawer<T>()`** overlay API (`ApDrawerEdge`: `start`, `end`, `top`, `bottom`) — works from any `BuildContext` with no `Scaffold` required, supports frosted `backdropBlur`, drag-to-dismiss, `Escape` dismissal, stacked drawers, and returns `Future<T?>`.
* **Added:** Custom **`backdrop`** widget on `ApDrawer`, `ApDrawerShell`, and `ApScaffold` rendered behind transformed page cards (`cube`, `tilt`, `macStage`, `browserTab`, `dockZoom`, `slide`, etc.).
* **Added:** Horizontal **`OverscrollNotification` swipe handoff** (`enableOverscrollOpen`, default `true`) so nested horizontal `PageView`/`ListView` edges smoothly open the drawer.
* **Added:** Enterprise **`ApNavItem`** fields — `badge`, `badgeCount`, `enabled`, and `visible` (plus `badge` and `enabled` on `ApNavChild`), reflected in both the drawer menu and collapsed desktop rail.
* **Docs & SEO:** Added a **"Why `ap_drawer`?"** pub.dev comparison table, a **`go_router` / `StatefulShellRoute`** recipe, and ready-to-post launch drafts in `doc/LAUNCH_POSTS.md`.

## 0.2.1

* **Added:** **38 new drawer transitions** (now **52 total** across 6 categories: `classic`, `threeD`, `desktop`, `motion`, `creative`, `reveal`), surpassing `app_drawer`'s 49 with dedicated Desktop/Web/macOS/Windows perspectives:
  * **Desktop (8):** `macStage`, `windowsFluent`, `webSplit`, `browserTab`, `dockZoom`, `aeroGlass`, `sidebarSlide`, `spotlightOverlay`
  * **3D (12):** `tilt`, `cube`, `door`, `fold`, `flip`, `carousel`, `hinge`, `bookOpen`, `rotate`, `swing`, `perspective`, `pageTurn`
  * **Motion (12):** `float`, `parallax`, `stack`, `pivot`, `spring`, `zoomFade`, `drop`, `rise`, `elastic`, `bounce`, `overshoot`, `depth`
  * **Creative (7):** `glass`, `liquid`, `glassReveal`, `wave`, `ripple`, `morph`, `depthBlur`
  * **Reveal (11):** `reveal`, `wipe`, `curtain`, `shutter`, `iris`, `splitReveal`, `maskReveal`, `circleExpand`, `diagonalReveal`, `verticalReveal`, `scanline`
  * **Classic (2):** `slide`, `none`
* **Added:** **Adaptive Desktop Rail / Pinned Sidebar** (`enableDesktopRail`, `desktopBreakpoint`, `sidebarWidth`, `railWidth`, `initialRailCollapsed`, `toggleRail()`, `isRailCollapsed`) on `ApDrawerShell` and `ApScaffold`.
* **Added:** **Custom keyboard shortcut** (`toggleShortcut`, e.g. `Ctrl+B` / `Cmd+B`) on `ApDrawer`, `ApDrawerShell`, and `ApScaffold` (toggles drawer on mobile/tablet, collapses/expands rail on desktop).
* **Added:** **Custom `ApDrawerAnimationRegistry` plugin API** (`ApDrawerCustomAnimation`, `ApDrawerAnimationContext`, `ApDrawerAnimationRegistry.instance`, `ApDrawer.customAnimation`) so users can register and reuse custom transitions without forking.
* **Added:** `manageFocus` flag (default `true`) and `onTransitionProgress` (`ValueChanged<double>?`) callback on `ApDrawer`, `ApDrawerShell`, and `ApScaffold`.
* **Added:** Live **FPS / frame-timing badge** (`FpsBadge`) inside the Playground preview.
* **Fixed:** `ApDrawerStylePreview` for `fold` now renders the single hinged sheet instead of the legacy split-panel preview.
* **Fixed:** `README.md` now uses absolute `raw.githubusercontent.com` URLs so all screenshots render inline on **both GitHub and pub.dev**.
* **Improved:** Interactive `PhonePreview` mini-app inside `example/` — tap the menu icon, tap the hero card, tap Play, switch between 4 mini-app tabs (`Home`, `Messages`, `Analytics`, `Settings`), and toggle the Adaptive Desktop Rail & live FPS badge.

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
