# Releasing `ap_drawer`

Publishing to pub.dev, creating a GitHub Release, and deploying the live web
demo are fully automated via GitHub Actions.

## One-time pub.dev setup

1. Open <https://pub.dev/packages/ap_drawer/admin>.
2. Under **Automated publishing**, enable **GitHub Actions**:
   - Repository: `Ankit342/ap_drawer`
   - Tag pattern: `v{{version}}`
   - Environment: `pub.dev` (create this environment in GitHub Settings → Environments)

## Cutting a release (e.g. `0.2.0`)

1. Bump `version:` in `pubspec.yaml`, add a `## 0.2.0` section in `CHANGELOG.md`,
   and update the version snippet in `README.md`.
2. Commit and push to `main` (this automatically deploys the GitHub Pages demo):

   ```bash
   git add -A
   git commit -m "Release v0.2.0"
   git push origin main
   ```

3. Tag the release and push the tag (this runs CI, creates the GitHub Release
   from `CHANGELOG.md`, and publishes to pub.dev via OIDC):

   ```bash
   git tag v0.2.0
   git push origin v0.2.0
   ```
