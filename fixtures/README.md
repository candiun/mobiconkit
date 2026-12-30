# Fixtures

Small projects for the CLI smoke checks and tests.

- `android-app/` has a Gradle wrapper marker, an `app` module with `com.android.application`,
  an adaptive icon whose background is a color and foreground is a vector with a gradient and
  a stroked path, plus a legacy `mipmap-xxxhdpi` bitmap.
- `ios-app/` has a `project.pbxproj` setting `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon`,
  an `AppIcon.appiconset` with iPhone/iPad/marketing and dark variant entries, and an `Info.plist`.

The PNGs are 1x1 transparent images; only their names and paths matter to mobiconkit.
