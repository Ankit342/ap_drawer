# Media for the README and pub.dev

Put your recordings here. The names below match the commented-out
**Showcase** section in the root `README.md` and the commented `screenshots:`
block in `pubspec.yaml`.

## `doc/gifs/` (animated, used in the README)

One short GIF per transition, named after the style:

`slide.gif` `tilt.gif` `cube.gif` `door.gif` `float.gif` `parallax.gif`
`stack.gif` `pivot.gif` `fold.gif` `glass.gif` `liquid.gif` `reveal.gif`
`wipe.gif` `none.gif` and `picker.gif` (the style picker page).

Tips: record a phone-sized window, 3–4 seconds covering open then close,
about 360 px wide, and keep each file under roughly 2 MB.

## `doc/screenshots/` (still images, shown on the pub.dev page)

Up to 10 images, each up to 4 MB (png, jpg, webp or gif). Then uncomment and
adjust the `screenshots:` block in `pubspec.yaml`.

## Videos

pub.dev cannot play video files inside a README. Upload videos to YouTube (or
similar) and link them from the README, or convert short clips to GIF.

## Before you publish

`dart pub publish --dry-run` checks that every image listed under
`screenshots:` exists.
