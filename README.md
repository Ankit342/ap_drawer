<div align="center">

# `ap_drawer`

**Animated side drawer for Flutter with 52 GPU-friendly transitions, adaptive desktop rail, custom animation registry, keyboard shortcuts, interactive mobile previews, RTL-aligned bottom navigation, and focus accessibility.**

[![Pub Version](https://img.shields.io/pub/v/ap_drawer?logo=dart&color=38bdf8)](https://pub.dev/packages/ap_drawer)
[![Pub Points](https://img.shields.io/pub/points/ap_drawer?color=34d399)](https://pub.dev/packages/ap_drawer/score)
[![CI](https://github.com/Ankit342/ap_drawer/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/Ankit342/ap_drawer/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/github/license/Ankit342/ap_drawer?color=818cf8)](https://github.com/Ankit342/ap_drawer/blob/main/LICENSE)

**[▶ Live Interactive Demo](https://ankit342.github.io/ap_drawer/)** · **[📦 pub.dev](https://pub.dev/packages/ap_drawer)** · **[🐛 Issue Tracker](https://github.com/Ankit342/ap_drawer/issues)** · **[🌐 ankitpoddar.dev](https://ankitpoddar.dev)**

Created and maintained by **Ankit Poddar** ([@Ankit342](https://github.com/Ankit342)).

</div>

---

## Why `ap_drawer`?

Highest pub.dev quality score (`160/160`) with **zero third-party UI dependencies**, **52 transitions**, and full desktop/mobile/web coverage:

| Feature | `ap_drawer` | `flutter_advanced_drawer` | `anydrawer` | `nova_drawer` | `flutter_slider_drawer` |
|---|:---:|:---:|:---:|:---:|:---:|
| **Pub Points** | **160/160** 🏆 | 150/160 | 150/160 | 140/160 | 150/160 |
| **3rd-party UI Deps** | **0** | 0 | 0 | 3 | 0 |
| **Built-in Transitions** | **52** | 1 | 1 | few | 1 |
| **Desktop Rail / Pinned Sidebar** | ✅ | ❌ | ❌ | ❌ | ❌ |
| **Imperative `showApDrawer<T>()` (4 edges)** | ✅ | ❌ | ✅ | ❌ | ❌ |
| **Custom Animation Registry** | ✅ | ❌ | ❌ | ❌ | ❌ |
| **Keyboard Shortcuts + Focus Return** | ✅ | partial | Escape | ❌ | ❌ |
| **RTL-Aligned Curved Bottom Bar** | ✅ (built-in) | ❌ | ❌ | ❌ | ❌ |
| **Overscroll Swipe Handoff** | ✅ | ❌ | ❌ | ❌ | ❌ |
| **Decoupled `material_ui` (0 warnings)** | ✅ | legacy | legacy | legacy | legacy |

---

## Visual Showcase (`v0.2.2`)

Every screenshot below was captured directly from the live `ap_drawer` v0.2.0 web showcase.

| Midnight Dark Overview | Light Theme Overview |
| :---: | :---: |
| ![Overview Dark](https://raw.githubusercontent.com/Ankit342/ap_drawer/main/doc/screenshots/overview_dark.png) | ![Overview Light](https://raw.githubusercontent.com/Ankit342/ap_drawer/main/doc/screenshots/overview_light.png) |

| 3D `cube` Drawer Open | Single-Sheet `fold` Fixed |
| :---: | :---: |
| ![Cube Drawer Open](https://raw.githubusercontent.com/Ankit342/ap_drawer/main/doc/screenshots/drawer_cube.png) | ![Fold Drawer Open](https://raw.githubusercontent.com/Ankit342/ap_drawer/main/doc/screenshots/drawer_fold.png) |

| 14 Live Mobile Phone Previews | Interactive Playground |
| :---: | :---: |
| ![Styles Gallery](https://raw.githubusercontent.com/Ankit342/ap_drawer/main/doc/screenshots/styles_gallery.png) | ![Drawer Playground](https://raw.githubusercontent.com/Ankit342/ap_drawer/main/doc/screenshots/playground.png) |

### Evidence: GitHub Issue #1 Fixed (RTL Bottom Bar Alignment)

Previously in RTL layouts, the raised active indicator pill inverted relative to the active route. Both items and indices are now mirrored so the pill stays locked onto its matching destination across every transition:

| RTL · `Home` Active (index `0`, right) | RTL · `Styles` Active (index `2`, left) |
| :---: | :---: |
| ![RTL Bottom Bar Home](https://raw.githubusercontent.com/Ankit342/ap_drawer/main/doc/screenshots/bottom_bar_rtl_home.png) | ![RTL Bottom Bar Styles](https://raw.githubusercontent.com/Ankit342/ap_drawer/main/doc/screenshots/bottom_bar_rtl_styles.png) |

### Responsive Mobile Layout (`390×844`)

<p align="center">
  <img src="https://raw.githubusercontent.com/Ankit342/ap_drawer/main/doc/screenshots/mobile_overview.png" alt="Mobile Overview 390x844" width="280" />
</p>

---

## What's New in `v0.2.0` — Before vs. Now

Here is how common tasks worked in `0.1.0` compared to what you can now do in `0.2.0`:

### 1. Custom Drag Thresholds, Fling Velocity & Drag-to-Close

**Before (`0.1.0`):** Fixed `0.4` drag threshold, no fling velocity override, and dragging an open drawer closed wasn't handled consistently.

**Now (`0.2.0`):** Configure `dragThreshold` and `minFlingVelocity` directly on `ApDrawer`, `ApDrawerShell`, or `ApScaffold`. Releasing mid-drag keeps both translation and scale smooth and linear—no snapping or jumping.

```dart
// v0.2.0: full gesture control across ApDrawer, ApDrawerShell, and ApScaffold
ApScaffold(
  dragEnabled: true,
  dragThreshold: 0.25,       // 25% drag commits opening (default: 0.4)
  minFlingVelocity: 450,     // fast flick overrides threshold (default: 365 px/s)
  animationDuration: const Duration(milliseconds: 360),
  style: ApDrawerStyle.cube,
  navItems: navItems,
  body: const HomePage(),
)
```

### 2. `fold` Style: Single Hinged 3D Sheet (No Split / No Accent Tint)

**Before (`0.1.0`):** `fold` drew two separate copies of the menu in a `Row` while animating (which broke `GlobalKey`s inside menu items, reset scroll/focus state, and exposed a contrasting `theme.accentColor` stripe behind the folds inside `ApDrawerShell`).

**Now (`0.2.0`):** `fold` renders as **one continuous hinged 3D sheet** with a subtle directional sheen and clean backdrop—the widget tree stays identical at every animation frame, so `GlobalKey`s, scroll positions, and keyboard focus all survive seamlessly.

```dart
// v0.2.0: GlobalKeys inside menu items now work safely with fold!
ApDrawer(
  style: ApDrawerStyle.fold,
  items: <ApDrawerItem>[
    ApDrawerItem(
      key: myItemGlobalKey, // ✅ Safe in v0.2.0!
      text: const Text('Dashboard'),
      onPressed: () {},
    ),
  ],
  content: const HomePage(),
)
```

### 3. Keyboard Accessibility & Focus Restoration (Web & Desktop)

**Before (`0.1.0`):** Off-screen menu items or covered page content could retain keyboard focus; pressing `Escape` did not return focus to the button that opened the drawer.

**Now (`0.2.0`):** Built-in focus management moves focus into the drawer's `FocusScope` on open, traps `Tab` traversal inside the menu, excludes covered page content (`ExcludeFocus`), closes on `Escape`, and automatically restores focus to the trigger control. Covered by automated widget tests in [`test/ap_accessibility_test.dart`](test/ap_accessibility_test.dart).

```dart
// Works automatically with zero extra setup:
// 1. Focus trigger button → press Enter to open
// 2. Focus moves inside the drawer menu; Tab cycles within menu items
// 3. Covered page content is excluded from focus traversal
// 4. Press Escape → drawer closes & focus returns to the trigger button
```

### 4. RTL-Aligned & More Customizable `ApBottomBar`

**Before (`0.1.0`):** In RTL layouts, the raised active pill appeared on the wrong side (Issue #1). Floating mode, labels, safe-area padding, elevation, and animation timing were hardcoded.

**Now (`0.2.0`):** RTL mirroring keeps the indicator locked over its exact destination, and every key visual parameter is now optional & configurable:

```dart
Directionality(
  textDirection: TextDirection.rtl,
  child: ApBottomBar(
    currentIndex: index,
    onTap: (i) => setState(() => index = i),
    floating: true,                                    // override responsive dock mode
    showLabel: true,                                   // show or hide tab labels
    useSafeArea: true,                                 // reserve bottom insets
    cornerRadius: 24,
    elevation: 6,
    animationDuration: const Duration(milliseconds: 360),
    animationCurve: Curves.easeInOutCubic,
    items: items,
  ),
)
```

### 5. Style Category Filtering (`ApDrawerStyleCategory`)

**Now (`0.2.1`):** Every `ApDrawerStyle` exposes `.category` (`classic`, `threeD`, **`desktop`**, `motion`, `creative`, **`reveal`**) alongside `.label`, `.description`, `.recommendedMinScale`, and `.isOverlay` for building filterable galleries and pickers.

```dart
final desktopStyles = ApDrawerStyle.values
    .where((s) => s.category == ApDrawerStyleCategory.desktop)
    .toList(); // 8 web, macOS, and Windows perspective styles
```

### 6. Adaptive Desktop Rail, Keyboard Shortcut & Custom Registry (`v0.2.1`)

```dart
// Register your own reusable transition without forking ap_drawer
class MyTiltAnimation extends ApDrawerCustomAnimation {
  const MyTiltAnimation();
  @override String get id => 'my_tilt';
  @override String get label => 'My Tilt';
  @override bool get isOverlay => false;
}

ApDrawerAnimationRegistry.instance.register(const MyTiltAnimation());

// Pin a collapsible sidebar on wide screens (>= 1200 px) + Ctrl+B toggle
ApScaffold(
  enableDesktopRail: true,
  desktopBreakpoint: 1200,
  sidebarWidth: 260,
  railWidth: 76,
  toggleShortcut: const SingleActivator(LogicalKeyboardKey.keyB, control: true),
  customAnimation: ApDrawerAnimationRegistry.instance.find('my_tilt'),
  manageFocus: true, // set false for embedded previews
  onTransitionProgress: (p) => debugPrint('Progress: ${(p * 100).round()}%'),
  navItems: navItems,
  body: const HomePage(),
)
```

### 7. Smooth 60/120 FPS & Reduced Motion

- `RepaintBoundary` isolation around page, menu, and bottom bar.
- Cached page subtree inside `AnimatedBuilder` so the page doesn't rebuild per animation frame.
- Zero off-screen shadow or ghost-card allocations when the drawer is closed.
- Respects `MediaQuery.disableAnimationsOf(context)` for instant transitions when reduced motion is enabled.

---

## Contents

- [Visual Showcase (`v0.2.0`)](#visual-showcase-v020)
- [What's New in `v0.2.0` — Before vs. Now](#whats-new-in-v020--before-vs-now)
- [Requirements](#requirements)
- [Installation](#installation)
- [Quick Start](#quick-start)
- [14 Transitions](#14-transitions)
- [Building Blocks](#building-blocks)
- [Using `ApDrawerShell`](#using-apdrawershell)
- [Using `ApDrawer` Directly](#using-apdrawer-directly)
- [Menu Items & Expandable Groups](#menu-items--expandable-groups)
- [Letting Users Choose the Transition](#letting-users-choose-the-transition)
- [Theming & White-Labelling](#theming--white-labelling)
- [Safe Areas](#safe-areas)
- [Right-to-Left & Languages](#right-to-left--languages)
- [Controlling the Drawer from Code](#controlling-the-drawer-from-code)
- [Important Notes (`material_ui`)](#important-notes-material_ui)
- [Example App](#example-app)
- [API Overview](#api-overview)
- [Credits & License](#credits--license)

---

## Requirements

- Flutter **3.47** or newer (Dart **3.13** or newer).
- Built on the decoupled `material_ui` package (`package:material_ui/material_ui.dart`) with zero legacy `package:flutter/material.dart` imports in `ap_drawer`.
- Runs on **Android**, **iOS**, and **Web** (with full runner projects inside `example/`).

## Installation

```bash
flutter pub add ap_drawer
```

Or add manually in `pubspec.yaml`:

```yaml
dependencies:
  ap_drawer: ^0.2.3
  material_ui: ^1.11.1
```

```dart
import 'package:ap_drawer/ap_drawer.dart';
import 'package:material_ui/material_ui.dart';
```

## Quick Start

`ApScaffold` gives you a complete responsive screen with a top bar, drawer, and optional bottom bar in just a few lines:

```dart
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ApScaffold(
      logo: const ApLogo(),
      style: ApDrawerStyle.cube,
      dragEnabled: true,
      dragThreshold: 0.35,
      navItems: <ApNavItem>[
        ApNavItem(
          id: 'home',
          title: 'Home',
          icon: Icons.home_rounded,
          onTap: () => Navigator.pushNamed(context, '/home'),
        ),
        ApNavItem(
          id: 'settings',
          title: 'Settings',
          icon: Icons.settings_outlined,
          onTap: () => Navigator.pushNamed(context, '/settings'),
        ),
      ],
      selectedNavId: 'home',
      drawerHeader: const ApProfileHeader(
        name: 'Alex Morgan',
        subtitle: 'alex@example.com',
      ),
      drawerFooter: ApDrawerFooter(
        onLogout: () {},
        versionText: 'Version 1.0.0',
      ),
      body: const Center(child: Text('Hello, ap_drawer!')),
    );
  }
}
```

## 52 Transitions

Set one with `style:` (for example `ApDrawerStyle.macStage` or `ApDrawerStyle.windowsFluent`).

| Style | Category | Kind | What it does |
|---|---|---|---|
| `slide` | Classic | Moves the page | Page glides aside and shrinks slightly. |
| `none` | Classic | Overlay | Classic side panel over a dimmed page. |
| `tilt` | 3D | Moves the page | Page leans back in perspective. |
| `cube` | 3D | Moves the page | Page and menu turn like two faces of a cube sharing one edge. |
| `door` | 3D | Moves the page | Page swings open on a hinge. |
| `fold` | 3D | Moves the page | Menu swings open as a single hinged sheet in perspective. |
| `flip` | 3D | Moves the page | Menu flips smoothly around its vertical axis. |
| `carousel` | 3D | Moves the page | Page and menu orbit like carousel panels. |
| `hinge` | 3D | Moves the page | Menu swings into place from a top corner hinge. |
| `bookOpen` | 3D | Moves the page | Deep 3D book-opening spread with spine shading. |
| `rotate` | 3D | Moves the page | Menu fans smoothly into view with rotation. |
| `swing` | 3D | Moves the page | Natural pendulum swing anchored to the drawer edge. |
| `perspective` | 3D | Moves the page | Deep vanishing-point 3D tilt across the viewport. |
| `pageTurn` | 3D | Moves the page | Curling corner page-turn illusion revealing menu. |
| `macStage` | Desktop | Moves the page | macOS Stage Manager angled window beside the sidebar. |
| `windowsFluent` | Desktop | Overlay | WinUI 3 translucent Fluent Mica floating panel. |
| `webSplit` | Desktop | Moves the page | Desktop split-pane push without shrinking page height. |
| `browserTab` | Desktop | Moves the page | Arc-style space card recedes while sidebar floats in. |
| `dockZoom` | Desktop | Moves the page | Deep Z-perspective zoom recession with edge shadow. |
| `aeroGlass` | Desktop | Moves the page | Layered translucent glass rim with dual-axis page tilt. |
| `sidebarSlide` | Desktop | Moves the page | Flat Linear/Slack desktop sidebar glide push. |
| `spotlightOverlay` | Desktop | Overlay | macOS Spotlight frosted floating panel with subtle scale. |
| `float` | Motion | Moves the page | Page drifts away as a tilted card. |
| `parallax` | Motion | Moves the page | Page pushes aside while the menu glides in behind more slowly. |
| `stack` | Motion | Moves the page | Page becomes a card on top of a stacked deck. |
| `pivot` | Motion | Moves the page | Page swings away around its bottom corner. |
| `spring` | Motion | Moves the page | Crisp physics-inspired glide with soft settle. |
| `zoomFade` | Motion | Moves the page | Menu zooms and fades in as page pulls back. |
| `drop` | Motion | Overlay | Menu glides smoothly down from the top edge. |
| `rise` | Motion | Overlay | Menu rises smoothly up from the bottom edge. |
| `elastic` | Motion | Moves the page | Playful elastic glide that settles cleanly. |
| `bounce` | Motion | Moves the page | Subtle tactile bounce settle on drawer arrival. |
| `overshoot` | Motion | Moves the page | Slides slightly past target then snaps home. |
| `depth` | Motion | Moves the page | Multi-layer Z-depth push with recessed shading. |
| `glass` | Creative | Overlay | Frosted-glass panel blurs what is behind it. |
| `liquid` | Creative | Overlay | Menu flows in with a liquid curved edge that settles flat. |
| `glassReveal` | Creative | Overlay | Frosted translucent panel sweeps open cleanly. |
| `wave` | Creative | Overlay | Animated sinusoidal wave edge sweeps across menu. |
| `ripple` | Creative | Overlay | Expanding ripple ring unveils the menu overlay. |
| `morph` | Creative | Overlay | Morphs smoothly from compact pill to full panel. |
| `depthBlur` | Creative | Overlay | Progressive blur depth behind the drawer menu. |
| `reveal` | Reveal | Overlay | Menu blooms open in a circle from the corner. |
| `wipe` | Reveal | Overlay | Menu is revealed by a diagonal mask sweeping across it. |
| `curtain` | Reveal | Overlay | Menu opens outward from the center like theater curtains. |
| `shutter` | Reveal | Overlay | Multi-slat Venetian shutter reveal across the menu. |
| `iris` | Reveal | Overlay | Circular aperture expands from the panel center. |
| `splitReveal` | Reveal | Overlay | Menu expands symmetrically from its horizontal midline. |
| `maskReveal` | Reveal | Overlay | Animated geometric diamond clip reveal. |
| `circleExpand` | Reveal | Overlay | Circular expansion anchored at drawer edge. |
| `diagonalReveal` | Reveal | Overlay | Corner-to-corner diagonal sweeping mask. |
| `verticalReveal` | Reveal | Overlay | Smooth top-to-bottom rolling panel reveal. |
| `scanline` | Reveal | Overlay | Progressive horizontal scanline bars reveal. |

## Building Blocks

Everything is exported from `package:ap_drawer/ap_drawer.dart`.

| Widget | Purpose |
|---|---|
| `ApScaffold` | Complete page: top bar, body, bottom bar, and drawer. |
| `ApDrawerShell` | Wraps any existing page in the drawer built from `ApNavItem`s. |
| `ApDrawer` | Low-level drawer widget for full control. |
| `ApTopBar` / `ApShellTopBar` | App bar with logo, actions, and morphing menu button. |
| `ApTopBarAction` | Square icon button with optional unread badge (`badgeCount`). |
| `ApMenuButton` | Animated menu button that morphs into a close icon. |
| `ApLanguageButton` | Language chooser with popup menu (`compact` mode for phones). |
| `ApBottomBar` | RTL-aligned animated curved bottom navigation bar. |
| `ApNavTile` / `ApExpandableNavTile` | Plain and expandable navigation rows. |
| `ApProfileHeader` | User card with network avatar and initials fallback. |
| `ApDrawerFooter` | Footer card with action button and version label. |
| `ApSectionTitle` | Small caption with an accent bar. |
| `ApLogo` | Painted logo mark and themed wordmark. |
| `ApDrawerStylePicker` | Grid of animated previews to pick a transition. |
| `ApDrawerStylePreview` | Looping miniature preview of a single transition. |

## Using `ApDrawerShell`

Already have a `Scaffold`? Wrap it in `ApDrawerShell`:

```dart
ApDrawerShell(
  items: navItems,
  style: ApDrawerStyle.parallax,
  dragEnabled: true,
  dragThreshold: 0.35,
  minFlingVelocity: 400,
  header: const ApProfileHeader(name: 'Alex Morgan'),
  footer: ApDrawerFooter(onLogout: signOut),
  sectionTitle: 'Navigation',
  selectedId: 'home',
  content: Scaffold(
    appBar: const ApShellTopBar(logo: ApLogo()),
    body: const MyPage(),
  ),
);
```

## Using `ApDrawer` Directly

For full control, pair `ApDrawer` with an `ApDrawerController`:

```dart
final controller = ApDrawerController(
  initialPage: const HomePage(),
  items: <ApDrawerItem>[
    ApDrawerItem.withPage(
      alias: 'home',
      icon: const Icon(Icons.home),
      text: const Text('Home'),
      page: const HomePage(),
    ),
    ApDrawerItem.withPage(
      alias: 'settings',
      icon: const Icon(Icons.settings),
      text: const Text('Settings'),
      page: const SettingsPage(),
    ),
  ],
);

Widget build(BuildContext context) {
  return Scaffold(
    body: ApDrawer(
      controller: controller,
      style: ApDrawerStyle.glass,
      direction: ApDrawerDirection.end,
      dragThreshold: 0.3,
      minFlingVelocity: 365,
    ),
  );
}
```

Open, close, or toggle from any descendant:

```dart
ApDrawer.of(context)?.toggle();
```

## Menu Items & Expandable Groups

```dart
ApNavItem(
  id: 'services',
  title: 'Services',
  icon: Icons.account_balance_rounded,
  children: <ApNavChild>[
    ApNavChild(title: 'Federal', onTap: () {}),
    ApNavChild(title: 'Civilian', onTap: () {}),
  ],
);
```

## Letting Users Choose the Transition

```dart
final styles = ApDrawerStyleController(
  initial: ApDrawerStyle.cube,
  onChanged: (style) => save(style.name),
);

styles.restore(savedName);
ApScaffold(styleController: styles, /* ... */);
ApDrawerStylePicker(controller: styles);
```

## Theming & White-Labelling

```dart
ApDrawerThemeScope(
  theme: const ApDrawerTheme(
    primaryColor: Color(0xFF0EA5E9),
    accentColor: Color(0xFF818CF8),
    highlightColor: Color(0xFF38BDF8),
    fontFamily: 'Inter',
  ),
  child: MyApp(),
);
```

`ApDrawerTheme()` works out of the box, `ApDrawerTheme.dark()` provides a dark theme, and `copyWith` lets you customize any token. `onPrimaryColor` automatically picks legible foreground contrast.

## Safe Areas

```dart
ApScaffold(
  menuSafeArea: const ApSafeArea.all(),   // or .standard / .none()
  // ...
);
```

## Right-to-Left & Languages

`ApDrawerDirection.start` opens from the left in LTR and from the right in RTL (`ApDrawerDirection.end` does the opposite). `ApLanguage` includes `english`, `spanish`, `french`, and `arabic` presets out of the box.

## Controlling the Drawer from Code

```dart
final shell = ApDrawerShell.of(context);
shell.openDrawer();
shell.toggleDrawer();
await shell.closeDrawer();

shell.isDrawerOpen;
shell.isOpenNotifier;
```

## Imperative `showApDrawer<T>()` (No `Scaffold` Required)

Open a drawer overlay from **any** `BuildContext`, from any of the **4 edges** (`start`, `end`, `top`, `bottom`), with frosted backdrop blur, drag-to-dismiss, `Escape` dismissal, stacked drawers, and a typed `Future<T?>` result:

```dart
final choice = await showApDrawer<String>(
  context: context,
  edge: ApDrawerEdge.bottom, // start | end | top | bottom
  backdropBlur: 6,
  builder: (ctx) => Column(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      ListTile(
        title: const Text('Option A'),
        onTap: () => Navigator.of(ctx).pop('A'),
      ),
      ListTile(
        title: const Text('Option B'),
        onTap: () => Navigator.of(ctx).pop('B'),
      ),
    ],
  ),
);
```

## `go_router` Integration Recipe (`StatefulShellRoute`)

Sync `ApScaffold.selectedNavId` directly with `go_router`'s active branch:

```dart
final router = GoRouter(
  routes: <RouteBase>[
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => ApScaffold(
        enableDesktopRail: true,
        toggleShortcut: const SingleActivator(
          LogicalKeyboardKey.keyB,
          control: true,
        ),
        selectedNavId: switch (shell.currentIndex) {
          0 => 'home',
          1 => 'explore',
          _ => 'settings',
        },
        navItems: <ApNavItem>[
          ApNavItem(
            id: 'home',
            title: 'Home',
            icon: Icons.home_rounded,
            onTap: () => shell.goBranch(0),
          ),
          ApNavItem(
            id: 'explore',
            title: 'Explore',
            icon: Icons.explore_rounded,
            badge: 'NEW',
            onTap: () => shell.goBranch(1),
          ),
          ApNavItem(
            id: 'settings',
            title: 'Settings',
            icon: Icons.settings_outlined,
            badgeCount: unreadCount,
            onTap: () => shell.goBranch(2),
          ),
        ],
        body: shell,
      ),
      branches: <StatefulShellBranch>[/* ... */],
    ),
  ],
);
```

## Important Notes (`material_ui`)

As of **`v0.2.2`**, `ap_drawer` has **zero third-party UI dependencies** — `ApBottomBar` is built natively on `package:material_ui`, so you **no longer need `MaterialUiCompatibilityBridge`**!

## Example App

A full interactive showcase lives in [`example/`](example) with Android, iOS, and Web runner projects:

```bash
cd example
flutter pub get
flutter run -d chrome   # or android / ios
```

The showcase is structured cleanly into `screens/`, `state/`, `theme/`, and `widgets/`:
- **Overview** — Hero menubar showcase with live phone preview, install command, and v0.2.0 highlights.
- **Styles** — Searchable, category-filtered gallery of 14 live interactive mobile phone previews.
- **Playground** — Live sliders for `dragThreshold`, `minFlingVelocity`, width, duration, radius, RTL/LTR, and palettes with copyable Dart code.
- **Bottom Bar** — Dedicated RTL lab proving Issue #1 is resolved.
- **Settings** — Dark/light theme, brand palettes, language selector (`EN`, `ES`, `FR`, `AR`), and badge counter.

## API Overview

| Area | Main types |
|---|---|
| Drawer core | `ApDrawer`, `ApDrawerController`, `ApDrawerItem`, `ApDrawerControl`, `ApDrawerDirection` |
| Transitions | `ApDrawerStyle`, `ApDrawerStyleCategory`, `ApDrawerStyleController`, `ApDrawerStyleInfo`, `ApDrawerStylePicker`, `ApDrawerStylePreview` |
| App shell | `ApScaffold`, `ApDrawerShell`, `ApShellTopBar` |
| Menu data | `ApNavItem`, `ApNavChild`, `ApExpandableState`, `ApSafeArea` |
| Widgets | `ApTopBar`, `ApTopBarAction`, `ApMenuButton`, `ApBottomBar`, `ApBottomBarItem`, `ApLanguageButton`, `ApLanguage`, `ApNavTile`, `ApExpandableNavTile`, `ApNavIconBox`, `ApProfileHeader`, `ApDrawerFooter`, `ApSectionTitle`, `ApLogo` |
| Theming | `ApDrawerTheme`, `ApDrawerThemeScope` |

## Credits & License

- Built and maintained by **[Ankit Poddar](https://ankitpoddar.dev)** ([@Ankit342](https://github.com/Ankit342)).
- Animated bottom bar powered by our own zero-dependency companion package **[`ap_bottom_bar`](https://pub.dev/packages/ap_bottom_bar)** (6 shapes, 20 presets, native RTL).
- Released under the [MIT License](LICENSE).
