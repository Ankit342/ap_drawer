# Releasing ap_drawer

## One-time setup

1. Create the repository `Ankit342/ap_drawer` on GitHub (public, empty).
2. Push the code (see the root instructions you were given).
3. In the repository: **Settings → Pages → Source: GitHub Actions** so the web
   demo can deploy.
4. Publish version `0.1.0` **manually once**:
   `flutter pub publish --dry-run`, then `flutter pub publish`.
5. On pub.dev open the package → **Admin → Automated publishing → Enable
   publishing from GitHub Actions**:
   - Repository: `Ankit342/ap_drawer`
   - Tag pattern: `v{{version}}`
   - (Optional) require the GitHub environment `pub.dev`.

## Every later release

1. Change `version:` in `pubspec.yaml` and add a section to `CHANGELOG.md`.
2. Run `dart format .`, `flutter analyze` and `flutter test`.
3. Commit and push to `main`.
4. Tag and push the tag:

   ```bash
   git tag v0.1.1
   git push origin v0.1.1
   ```

The `Publish to pub.dev` workflow checks everything again and publishes. The
tag must match the version in `pubspec.yaml`.
