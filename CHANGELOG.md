# Changelog

## 0.2.0

- Documentation site has a Blood-style look, with a drop and Windows shortcut icon, and covers the 0.2.0 features.
- iOS reads Xcode 26 Icon Composer bundles (`<Name>.icon/icon.json` + Assets): background fill
  and ordered layer images.
- iOS reads binary and XML `Info.plist` files, `CFBundleIcons`/`CFBundlePrimaryIcon`,
  device-specific keys, and `CFBundleAlternateIcons`; conditional build settings are parsed.
- Android adaptive icons include optional `<monochrome>` layers in JSON.
- Built-artifact extraction: `mobiconkit app <path.app>` reads a built bundle's Info.plist and
  loose icons; `mobiconkit apk <file.apk> [--out <dir>]` uses `aapt2 dump badging` and extracts the
  chosen raster. Library helpers `app_bundle_icons`, `badging_icons`, `choose_badging_raster`.
- Bounded project reads: 50,000 files, 32 folder levels, 1 MiB metadata, 8 MiB bitmaps;
  symlinks skipped. `Files.open_paths` accepts a caller-provided file list (for example a git tree).
- CLI gains `--out`, version 0.2.0, and the `Process` capability for `apk`.

## 0.1.0

- Android launcher icon extraction from Gradle sources: manifest `icon`/`roundIcon`, source sets
  by variant, density ordering, `@color`/`@android:color`, adaptive icons, `bitmap`/`inset`/`shape`
  and vector drawables with gradients, group transforms and path paints.
- iOS app icon extraction from Xcode sources: `ASSETCATALOG_COMPILER_APPICON_NAME` in pbxproj and
  xcconfig, `.appiconset/Contents.json` ranking, XML `Info.plist` icon names and `@2x`/`~` variants.
- Library API (`mobiconkit`) with JSON matching FruitFeast's `IconCandidate` shape.
- CLI (`mobiconkit_cli`) with `android`, `ios`, `all`, `--variant`, `--module`, `--project`.
- Tests for pure parsers and in-memory project fixtures, plus CLI smoke fixtures.
