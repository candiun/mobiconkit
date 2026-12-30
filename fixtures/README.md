# Fixtures

Small projects and artifacts for the CLI smoke checks and tests.

- `android-app/`: Gradle wrapper marker, `app` module with `com.android.application`, an adaptive
  icon whose background is a color, foreground is a vector with a gradient and stroked path, plus
  a `<monochrome>` vector layer, and a legacy `mipmap-xxxhdpi` bitmap.
- `ios-app/`: `project.pbxproj` setting `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon`,
  an `AppIcon.appiconset` with iPhone/iPad/marketing and dark variant entries, and an XML `Info.plist`.
- `ios-composer-app/`: Xcode 26 Icon Composer bundle (`AppIcon.icon/icon.json` + `Assets/glyph.png`),
  with a solid `extended-srgb` fill and one layer.
- `ios-binary-app/`: a built `.app`-style folder with a binary `Info.plist` containing
  `CFBundleIcons` primary/alternate/ipad entries and loose `Icon-60@2x.png`, `Alt-60@2x.png` and
  `Icon-72@2x.png` files.

The PNGs are 1x1 transparent images; only their names and paths matter to mobiconkit.
