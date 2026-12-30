# Changelog

## 0.1.0

- Android launcher icon extraction from Gradle sources: manifest `icon`/`roundIcon`, source sets
  by variant, density ordering, `@color`/`@android:color`, adaptive icons, `bitmap`/`inset`/`shape`
  and vector drawables with gradients, group transforms and path paints.
- iOS app icon extraction from Xcode sources: `ASSETCATALOG_COMPILER_APPICON_NAME` in pbxproj and
  xcconfig, `.appiconset/Contents.json` ranking, XML `Info.plist` icon names and `@2x`/`~` variants.
- Library API (`mobiconkit`) with JSON matching FruitFeast's `IconCandidate` shape.
- CLI (`mobiconkit_cli`) with `android`, `ios`, `all`, `--variant`, `--module`, `--project`.
- Tests for pure parsers and in-memory project fixtures, plus CLI smoke fixtures.
