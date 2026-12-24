# Xcode project build plan

`nashi build <path>.xcodeproj [--plan] [--configuration debug|release] [--json]`
prints a JSON plan without compiling or resolving packages. The default output is
indented JSON. SwiftPM builds continue to produce their existing bundle output.

Plan fields:

- `project` and `source_root` are absolute paths. `configuration` is the name of
  the selected project and target configuration (`Debug` or `Release`).
- `project_build_settings` lists all inline settings from that project configuration.
- `package_dependencies` lists local package paths or remote repository URLs and
  their requirements.
- `targets` lists each project target, including its name, product type, source
  and resource paths relative to `source_root`, target dependencies by name,
  and package products with their package references when present. A product
  without a package reference is listed by product name alone.
- For each target, `target_build_settings` preserves all inline settings and
  `build_settings` overlays them on the project settings by key. Values retain
  their original plist structure, including conditional keys, variable references
  and `$(inherited)`. The plan performs no compiler-setting evaluation.
- `file_build_settings` preserves explicit build-file settings, including
  `COMPILER_FLAGS` and `ATTRIBUTES`, alongside the build phase and file path.
  For localized variant groups, the settings are listed for each localized
  resource path. For phases outside source and resource processing, a file
  retains its raw path and source-tree name, or its package product reference.
- `empty_asset_catalogs` identifies synchronized asset catalogs containing only
  root metadata, which have no assets to compile.

The format reader uses the official Swift toolchain's `plutil` to decode the
OpenStep property list. Project graph interpretation follows the checked-in
synthetic fixture and the pinned project `apps/clean-architecture-swiftui/src`
(`apps/PINS.json`). That project uses filesystem-synchronized groups, contains
36 Swift app sources, two nonempty app resources and a metadata-only preview
asset catalog. Its target and project settings are separate inline dictionaries.

The supported graph includes ordinary groups, explicit source and resource build
phases (including localized `PBXVariantGroup` resources expanded into their
individual child paths), and synchronized groups without membership or type overrides. Paths in
explicit phases must exist, with exact case; hidden entries may be explicitly
referenced. Synchronized traversal ignores hidden entries, treats directories
such as asset catalogs as resource units, and uses file suffixes to identify
source files. Synchronized membership exceptions, external configuration files,
other source-tree variables and cross-project target dependencies are unsupported
and diagnosed. For the selected project or target configuration, external files
are diagnosed for both `baseConfigurationReference` and the synchronized-folder
form (`baseConfigurationReferenceAnchor` and `baseConfigurationReferenceRelativePath`).
Either field of the synchronized-folder form also triggers a diagnostic when the
other field is missing. The plan describes the project graph. The directory
build entry point evaluates the supported settings and executes the build as
described below. `nashi run` accepts the same directory, with or without a
package manifest, and launches what was built.


`nashi build <directory>` selects the single Xcode project in the directory when
present, and otherwise a `project.yml` ([XcodeGenProject](XcodeGenProject.md)). It compiles the application target with the target compiler, using its
Swift language mode, optimization setting and compilation conditions. It processes
the application target's resources and generates its bundle metadata. Remote
package products are selected from the pinned app's package checkouts according
to `apps/PINS.json` (schema described in `tools/clone-apps`). A local package is read from its
path. A single Swift library
target without further dependencies, settings, plugins or resources is supported.
The package's manifest determines its sources and language mode. Compilation and
linking occur in a staging directory, and publication uses the same bundle
layout as SwiftPM app builds. Direct `.xcodeproj` arguments retain plan output.

The application compiler uses `-Onone` and `-O` as the Debug and Release defaults
when `SWIFT_OPTIMIZATION_LEVEL` is omitted. An explicit setting takes precedence.
For `SWIFT_ACTIVE_COMPILATION_CONDITIONS`, a target's `$(inherited)` expands to
the selected project configuration's conditions; at project level it expands
to an empty string. Other references use the merged build settings and fail
with a named diagnostic when undefined. The resulting whitespace-separated
conditions are passed individually to the Swift compiler.
For generated Info.plist files, `INFOPLIST_KEY_UIApplicationSceneManifest_Generation`
selects an empty scene manifest dictionary for `YES` and omits it for `NO`.
The presence of the dictionary opts into the scene lifecycle as described in
[SceneLifecycle](../UIKit/SceneLifecycle.md), D1. Remaining `INFOPLIST_KEY_*`
settings generate individual unsupported-setting diagnostics. This includes the
first app's launch screen, indirect input and device-specific orientation settings.

An application target may supply `INFOPLIST_FILE` with or without generated
metadata enabled. The build reads the named regular property-list file relative to the
source root (or at an absolute path). String values, including those inside
arrays and dictionaries, expand `$(SETTING)` and `${SETTING}` references using
the merged project and target settings. `TARGET_NAME`, `PRODUCT_NAME`,
`EXECUTABLE_NAME`, `SRCROOT`, `SOURCE_ROOT` and `PROJECT_DIR` are available from
the application target and project location. Nested references are resolved;
undefined and cyclic references fail with the setting name. The plist's other
values retain their original types, and version keys supplied only in the file
are preserved. The expanded dictionary is written to the staged bundle, leaving
the source plist unchanged. The existing minimal oracle scenario fixture and
the explicit plist build test exercise this supported build path.
When `GENERATE_INFOPLIST_FILE` is also `YES`, the build fills missing executable,
name and package type keys from the application product. The bundle identifier
and version settings take precedence when supplied, and their file values are
used otherwise. A missing identifier or version in both sources is diagnosed.
Supported generated `INFOPLIST_KEY_*` settings are then applied as above.

## Pinned application build verification

`./nashi build apps/clean-architecture-swiftui/src` exited successfully with
the pinned app revision `9eca97b8cfff96a14084b564b1fefd949c93d232` and its
EnvironmentOverrides dependency at `d0b763a678d254e51c74c48e83119bd063250ba3`.
Both source checkouts were unchanged. The Debug build produced
`.build/nashi/debug/CountriesSwiftUI.app/CountriesSwiftUI` under the app source
directory, an executable Linux ELF binary. The bundle includes Info.plist,
NashiAppIcons and the de, en and ja localization directories. The build reports
the unsupported generated Info.plist settings above as warnings.
