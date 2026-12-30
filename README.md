# mobiconkit

App icon candidates for Android and iOS projects, in pure [Blood](https://blood-lang.org).

Given a project folder, mobiconkit finds the icon a launcher would show without running Gradle,
Xcode or aapt. It reads project sources, returns paths relative to the project root, and prints
JSON that is easy to consume from a Blood program, a shell script, or a Bun/Node process.

- [Documentation site](https://mobiconkit.bloodpkgs.org)
- [Repository](https://github.com/candiun/mobiconkit)
- MIT License

Blood is pre-alpha and changes between releases. This workspace pins `0.0.28` in
`workspace.blood` and its manifests, and depends on the official `xml` package pinned in
`package.lock`.

## Install

Use it as a Blood library:

```sh
blood pkg add github:candiun/mobiconkit@v0.2.0 --path core --name mobiconkit --caps Fs
```

`--name mobiconkit` gives the package the name its `namespace` uses; `--caps Fs` grants the
filesystem access its project walker declares.

Build the CLI:

```sh
git clone https://github.com/candiun/mobiconkit
cd mobiconkit
blood build mobiconkit_cli.main --release -o mobiconkit
./mobiconkit --help
```

The CLI is also attached to releases. To use a newer commit between releases, pass
`--rev <full-sha>` in place of the tag.

## CLI

```sh
mobiconkit android <project> [--variant <name>] [--module <name>]
mobiconkit ios <project> [--project <xcode-project-path>]
mobiconkit all <project> [options for both]
mobiconkit app <path.app>
mobiconkit apk <file.apk> [--out <dir>]
mobiconkit --version
mobiconkit --help
```

Options:

| Option | Applies to | Meaning |
| --- | --- | --- |
| `--variant <name>` | Android, all | Build variant or flavor, such as `debug`, `freeRelease`. Sets source set order like Android Gradle does |
| `--module <name>` | Android, all | Gradle module name, such as `app` or `feature/login`. Default: first module whose `build.gradle(.kts)` uses `com.android.application` |
| `--project <path>` | iOS, all | Xcode project folder to prefer when several projects set an app icon name |
| `--out <dir>` | apk | Extract the chosen raster icon from the APK into this folder |

Output is always JSON on stdout. Errors go to stderr and exit with status `1`; bad usage exits
with `2`.

### Android

```sh
./mobiconkit android fixtures/android-app
```

```json
{
  "platform": "android",
  "root": "fixtures/android-app",
  "variant": "debug",
  "modulePath": "android/app/",
  "icons": [
    {
      "background": "#112233ff",
      "foreground": {
        "width": 108.0,
        "height": 108.0,
        "paths": [
          {
            "d": "M54,10 L98,98 L10,98 Z",
            "fill": {
              "type": "linear",
              "x1": 10.0, "y1": 10.0, "x2": 98.0, "y2": 98.0,
              "stops": [
                { "offset": 0.0, "color": "#ffffffff" },
                { "offset": 1.0, "color": "#112233ff" }
              ]
            },
            "transform": "translate(2.0 3.0)"
          },
          { "d": "M0,0 L10,10", "stroke": "#112233ff", "strokeWidth": 2.0, "strokeLineCap": "round" }
        ]
      }
    },
    "android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png",
    "android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_round.png"
  ]
}
```

### iOS

```sh
./mobiconkit ios fixtures/ios-app
```

```json
{
  "platform": "ios",
  "root": "fixtures/ios-app",
  "icons": [
    "ios/App/Assets.xcassets/AppIcon.appiconset/icon-1024.png",
    "ios/App/Assets.xcassets/AppIcon.appiconset/icon-60@3x.png",
    "ios/App/Assets.xcassets/AppIcon.appiconset/icon-60@2x.png",
    "ios/App/Assets.xcassets/AppIcon.appiconset/icon-20@3x.png",
    "ios/App/Assets.xcassets/AppIcon.appiconset/icon-20@2x.png",
    "ios/App/Assets.xcassets/AppIcon.appiconset/icon-76@2x.png"
  ]
}
```

### Both platforms

```sh
./mobiconkit all fixtures/android-app
```

Prints `{"platform":"all","root":"...","android":[...],"ios":[...]}`.

## JSON format

Android `icons` items are the `IconCandidate` shape used by FruitFeast:

- a string: a raster path relative to the project root, or
- `{ "background": <Layer>, "foreground": <Layer> }`.

A `<Layer>` is one of:

- a string: a CSS color (`#rrggbbaa`) or a raster path,
- a vector object `{ "width", "height", "paths": [ ... ] }`.

Adaptive candidates may carry `"monochrome"` with a third layer for Android 13+ themed icons.
Xcode 26 Icon Composer bundles produce `{ "composer": { "fill": "#rrggbbaa", "layers": ["path", ...] } }`
where `fill` is the background color (or `null`) and `layers` are bottom-to-top asset images.

Each vector path has:

| Field | Type | Notes |
| --- | --- | --- |
| `d` | string | SVG path data from `android:pathData` |
| `fill`, `stroke` | string or gradient | CSS color or `{type, ...}` gradient |
| `strokeWidth`, `fillAlpha`, `strokeAlpha` | number | Omitted when not set |
| `strokeLineCap`, `strokeLineJoin` | string | `butt`, `round`, `square`; `miter`, `round`, `bevel` |
| `fillRule` | string | `evenodd` or `nonzero` |
| `transform` | string | SVG transform from `<group>` tags |

A gradient has `type: "linear"` with `x1`, `y1`, `x2`, `y2`, or `type: "radial"` with `cx`,
`cy`, `radius`, and a `stops` array of `{offset, color}`.

iOS `icons` items are raster paths relative to the project root, best candidate first, at most 8.

All paths are relative to the project root and never host paths, so results can be cached by
revision or compared between machines.

## Library

```blood
namespace app

pub fn example() needs { std.sys.Fs } fails { mobiconkit.Error } {
    let android = mobiconkit.android_icons("android", "debug", .None)?
    let json = mobiconkit.candidates_json(android)
    let ios = mobiconkit.ios_icons(".", .Some("ios/App.xcodeproj"))?

    let android_report = mobiconkit.android_report_json("android", "debug", .None)?
    let ios_report = mobiconkit.ios_report_json(".", .None)?
    let all_report = mobiconkit.all_report_json(".", "debug", .None, .None)?
    let _ = (json, ios, android_report, ios_report, all_report)
}
```

Public API (`namespace mobiconkit`):

| Item | Purpose |
| --- | --- |
| `AndroidProject.open(root, variant, module)` | Walk the project, pick the Gradle app module and source sets |
| `AndroidProject.icons(project)` | Return `Vec<IconCandidate>` |
| `android_icons(root, variant, module)` | Open and extract in one call |
| `IosProject.open(root)` | Walk the project |
| `IosProject.icons(project, xcode_project)` | Return ranked raster paths |
| `ios_icons(root, xcode_project)` | Open and extract in one call |
| `android_report_json`, `ios_report_json`, `all_report_json` | Ready-to-print report objects |
| `candidates_json`, `candidate_json`, `layer_json`, `vector_json`, `paint_json`, `strings_json` | Serialize the data model to JSON |
| `android_color`, `resource_ref`, `manifest_icon_refs`, `adaptive_refs`, `parse_colors`, `source_sets`, `badging_icons`, `choose_badging_raster` | Pure Android helpers, testable without a filesystem |
| `catalog_paths`, `setting_names_pbxproj`, `setting_names_xcconfig`, `plist_icons`, `parse_plist`, `parse_composer`, `composer_color` | Pure iOS helpers (XML and binary plists, Icon Composer) |
| `app_bundle_icons`, `app_report_json` | Built `.app` bundle extraction (loose icons named by binary or XML Info.plist) |
| `Files.open_paths(root, paths)` | Build a bounded file index from a caller-provided list, such as a git tree |

The data model is in `core/types.blood`: `IconCandidate`, `Layer`, `Vector`, `VectorPath`, `Paint`,
`GradientStop`. Functions that read files declare `needs { std.sys.Fs }`, so tests can swap in
`std.sys.MemFs`.

## How it resolves

Android:

1. Finds the leading `android/` folder when `gradlew` or `settings.gradle(.kts)` is there.
2. Finds the app module: `--module`, or the first `build.gradle(.kts)` with
   `com.android.application`, preferring `app`.
3. Orders source sets by variant: `freeRelease` tries `freeRelease`, `free`, `release`, `main`.
4. Reads `android:icon` and `android:roundIcon` from `AndroidManifest.xml`, falling back to
   `@mipmap/ic_launcher`.
5. Resolves colors from literals, `@android:color/*` and `@color/*` in `res/values*`.
6. Resolves densities from highest (`xxxhdpi`) to lowest for `mipmap` and `drawable`.
7. Parses adaptive icons (`background`/`foreground`/`monochrome` attributes or child tags),
   `bitmap`, `inset`, `shape` and `vector` drawables, including `aapt:attr` linear and radial
   gradients, path paints, alpha, caps/joins, fill type and `<group>` transforms.

iOS:

1. Reads `ASSETCATALOG_COMPILER_APPICON_NAME` from `project.pbxproj` and `.xcconfig` files
   (including conditional keys such as `[sdk=iphoneos*]`), plus `CFBundleIconName`,
   `CFBundleIconFile`, `CFBundleIconFiles`, `CFBundleIcons`/`CFBundlePrimaryIcon`,
   device-specific keys and `CFBundleAlternateIcons` from XML or binary `Info.plist` files.
2. Reads Xcode 26 Icon Composer bundles (`<Name>.icon/icon.json` + `Assets/*`), which supersede
   asset catalogs: background fill and ordered layer images.
3. Ranks `.appiconset/Contents.json` entries by idiom, platform, size and scale, skipping `mac`,
   `watch` and dark/tinted appearance variants.
4. Adds bitmaps from the chosen app icon set, then falls back to any raster in that set.
5. Resolves `Info.plist` icon names in the plist's folder, including `@2x`/`@3x` and `~` variants.

## Limits

- Source commands read project files only. `mobiconkit app` reads a built `.app` bundle's Info.plist
  and loose icon bitmaps; compiled `Assets.car` is not unpacked.
- `mobiconkit apk` requires `aapt2` (Android SDK build-tools or `AAPT2=/path/to/aapt2`) and `unzip`;
  it resolves icon paths and extracts the highest-density raster, skipping adaptive XML entries.
  It does not compose vector drawables from a compiled APK.
- Project walks are bounded: 50,000 files, 32 folder levels, 1 MiB metadata per file, 8 MiB bitmaps
  per file; symlinks are skipped. `Files.open_paths` lets callers supply their own bounded list.
- Android parses the highest-density XML resource for a name; complex resource qualifiers beyond
  density and source sets are not modeled.
- Android vector support covers what launcher icons use: paths, groups, fills, strokes, gradients
  through `aapt:attr`, and standard path attributes. Nested vector references and theme attributes
  are not resolved.
- iOS picks the `Contents.json` entries and paths; it does not verify image dimensions or decode
  the bitmaps.
- Hidden/generated folders skipped while walking: `.git`, `node_modules`, `Pods`, `build`,
  `.gradle`, `DerivedData`.

## Development

```sh
blood check
blood lint
blood test
blood build mobiconkit_cli.main --release -o ./mobiconkit
sh scripts/smoke.sh ./mobiconkit
```

Tests live next to the code in `core/*_tests.blood`. Parser tests are pure; project tests use
`std.sys.MemFs`. `fixtures/` holds Gradle and Xcode projects, an Icon Composer bundle, and a built
`.app`-style folder with a binary Info.plist for CLI smoke checks.

Layout:

```text
workspace.blood       workspace of the library and CLI
core/                 library package (mobiconkit)
cli/                  CLI package (mobiconkit_cli)
fixtures/             sample projects for smoke checks
docs/                 GitHub Pages documentation
```

## License

MIT, see [LICENSE](LICENSE).
