# `ap_drawer` Launch Posts & SEO Kit

## Recommended GitHub Repo Settings

- **Description:**
  `Zero-dep animated Flutter drawer with 52 transitions, adaptive desktop rail, showApDrawer<T>() 4-edge overlay, custom registry, RTL bottom bar & keyboard focus a11y.`
- **Topics (copy into GitHub → About → Topics):**
  `flutter`, `drawer`, `side-menu`, `navigation`, `sidebar`, `animation`, `flutter-web`, `rtl`, `accessibility`, `dart`, `material-ui`, `macos`, `windows`

---

## Reddit (`r/FlutterDev`) Post Draft

**Title:** I built `ap_drawer` — a zero-dependency Flutter drawer with 52 transitions, adaptive desktop rail, `showApDrawer<T>()`, and 160/160 pub points

**Body:**
Hey everyone! I just released **`ap_drawer v0.2.2`** on pub.dev and wanted to share what went into it.

- **52 built-in transitions** across Classic, 3D (`cube`, `fold`, `flip`, `bookOpen`, `carousel`), **Desktop/Web/macOS/Windows** (`macStage`, `windowsFluent`, `webSplit`, `browserTab`, `dockZoom`, `aeroGlass`), Motion, Creative, and Reveal.
- **Zero third-party UI dependencies** — pure `package:material_ui` (even the curved RTL-aligned bottom bar is built-in, no compatibility bridge needed!).
- **Adaptive Desktop Rail** — auto-pins a collapsible sidebar on wide screens (`>= 1200px`) with `Ctrl+B` / custom `toggleShortcut`.
- **`showApDrawer<T>()`** — imperative 4-edge overlay (`start`, `end`, `top`, `bottom`) with optional backdrop blur and typed `Future<T?>` return value, no `Scaffold` required.
- **Custom `ApDrawerAnimationRegistry`** — plug in your own `Matrix4`/clip transitions without forking.
- **Keyboard focus trap + `Escape` focus return** + `dragThreshold` / `minFlingVelocity` + horizontal `OverscrollNotification` handoff.
- **160/160 pub points**, 108+ widget tests.

Live interactive demo (with 52 mini-app phone previews + Playground + FPS badge):
https://ankit342.github.io/ap_drawer/

pub.dev: https://pub.dev/packages/ap_drawer
GitHub: https://github.com/Ankit342/ap_drawer

Feedback and PRs welcome — let me know which transition or desktop shell feature you'd want next!

---

## Dev.to / Medium Title Ideas
1. *"Building a Zero-Dependency Flutter Drawer with 52 Transitions (Alternative to `flutter_advanced_drawer`)"*
2. *"Flutter Navigation Beyond Mobile: Adaptive Desktop Rails, macOS Stage Perspective & Focus-Trapped Drawers"*
3. *"How We Fixed RTL Curved Bottom Navigation and Hit 160/160 Pub Points in `ap_drawer`"*

---

## Short Blurb for `ankitpoddar.dev`
> **`ap_drawer` (`160/160` Pub Points · Zero Deps)** — Open-source Flutter navigation package featuring 52 GPU-friendly transitions (including macOS Stage, Windows Fluent & Web Split), adaptive desktop rail, imperative 4-edge `showApDrawer<T>()`, RTL-aligned curved bottom bar, and full keyboard accessibility.
> Links: [pub.dev](https://pub.dev/packages/ap_drawer) · [Live Demo](https://ankit342.github.io/ap_drawer/) · [GitHub](https://github.com/Ankit342/ap_drawer)
