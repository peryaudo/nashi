# XcodeGen project descriptions

`nashi build <directory>` builds an app described by `<directory>/project.yml` when the
directory holds no `.xcodeproj`; `nashi run` accepts the same directory. The description is read
into the plan of [XcodeProjReader](XcodeProjReader.md), which `nashi build <directory> --plan`
(or `nashi build <file>.yml`) prints. It is built as an Xcode project is. Reading writes nothing
into the source tree; the plists XcodeGen would generate are composed in memory.

Source: XcodeGen's project specification,
<https://github.com/yonaskolb/XcodeGen/blob/master/Docs/ProjectSpec.md> (read 2026-12-23), and for
`.xcconfig` files
<https://developer.apple.com/documentation/xcode/adding-a-build-configuration-file-to-your-project>.

## Parser

YAML (and so JSON) is read by the system's PyYAML, imported only when a description is read
(ADR-0319). Without it the build names the package `python3-yaml`. It reads YAML 1.1: unquoted
`yes`, `no`, `on` and `off` are booleans; in settings a boolean becomes `YES` or `NO` and a number
keeps its written text. A repeated key stops the build.

## Followed

- `include`, in order, under the including spec: dictionaries merge, lists append, `:REPLACE`
  replaces; `relativePaths` and `enable`. `${NAME}` takes the environment variable when set.
- `targetTemplates` and `schemeTemplates`, nested, with `templateAttributes`, `${target_name}`
  and `${scheme_name}`; platform lists with `${platform}`, `platformPrefix` and `platformSuffix`.
- `configs` (default `Debug` and `Release`). `--configuration` takes the configuration named
  `Debug` or `Release` when it has that type, else the first of the type by name.
- `settings` as a map, or `groups`, `base` and `configs` in that order; `settingGroups`.
  A `configs` key that equals a configuration's name, ignoring case, applies to it alone,
  otherwise to each configuration containing it.
- `configFiles` with `#include` and `#include?` (a missing required include warns), `//`
  comments, `config` and `sdk` conditions (the SDK is `iphonesimulator`). Lowest first: project
  file, project settings, target file, target settings; `$(inherited)` takes the level below,
  and `$()` is empty.
- `settingPresets`, `bundleIdPrefix`, `developmentLanguage`, `deploymentTarget`,
  `defaultSourceDirectoryType`, `fileTypes`, `disabledValidations`. A target's iOS deployment
  target also applies when its platform is `auto` and its `supportedDestinations` include iOS.
- `sources`: `excludes`, `includes` (globs relative to the source, `**` across directories),
  `type` (`file`, `group`, `folder`, `syncedFolder` with `explicitFolders`), `optional`,
  destination filters, and `buildPhase` as `sources`, `resources`, `headers`, `none` or
  `copyFiles` to `resources` or `wrapper` with a `subpath`. Without one, the suffix decides:
  Swift and C-family files are sources, headers are headers, `.entitlements`, `.xcconfig`,
  `.xctestplan` and `.docc` go nowhere, `Info.plist` never enters a phase, the rest are resources.
  A file's own entry outranks its directory's. Hidden files are skipped.
- `info`: `CFBundleIdentifier`, `CFBundleInfoDictionaryVersion`, `CFBundleExecutable` (not for
  bundles), `CFBundleName`, `CFBundleDevelopmentRegion`, `CFBundleShortVersionString`,
  `CFBundleVersion` and `CFBundlePackageType`, under its `properties`. It is used unless the
  spec's settings make `INFOPLIST_FILE` name another file than `path`. Without `info` and the
  setting, the first `Info.plist` in the sources.
- `packages` (local `path`, or `url`/`github` with one version requirement) and `localPackages`;
  `dependencies` on targets and package `product`/`products`, with platform filters. A local
  package is built as [XcodeProjReader](XcodeProjReader.md) says of a package: one Swift library
  target without dependencies, settings, plugins or resources. A remote one needs a pinned app.
- `schemes`, `schemeTemplates` and target `scheme` (`configVariants` makes
  `<target> <variant>`): build types as names, lists, `all`, `none`, `testing`, `indexing`;
  test targets as names, `name`, `target`, `local`, `package` or `project`; environment variables
  as a map or list; each action's `config` defaulted to the debug configuration (`run`, `test`,
  `analyze`) or release (`profile`, `archive`). `nashi build` runs no scheme.

For the oracle's recording, `harness/xcodegen_project.py` writes an Xcode project from the same
reading (ADR-0326, `oracle/README.md`, "XcodeGen descriptions"). There, unlike in `nashi build`,
a source path or configuration file that the description names and the directory lacks is left
out and listed. `nashi build --plan --leave-out-missing` prints that reading, with the list as
`missing`; a plan states the path of a generated Info.plist as `info_path`.

## Unknown and unsupported keys

A key the specification does not document is ignored with a warning, as XcodeGen ignores it;
keys beginning `x-` are silent. These stop the build with their name, since they change what is
built and Nashi does not carry them out: `preGenCommand`, `postGenCommand`, `aggregateTargets`,
`buildToolPlugins`, the three build script lists, `buildRules`, `legacy`, `traits`,
`compilerFlags` and `attributes` of sources and file types, `framework`, `carthage` and `bundle`
dependencies, references into another project, a dependency's `copy` or `link: false`, other copy
destinations, brace patterns, and `arch` or SDK-version conditions.

Without effect on the bundle: keys that only arrange the Xcode project or concern signing
(`entitlements` sets `CODE_SIGN_ENTITLEMENTS` and nothing is signed), `resourceTags` (warned),
and `sdk` dependencies (warned; Nashi links its modules itself).

## Not probed

The specification does not state these; each takes the narrow choice named.

- The settings of `settingPresets`: only `DEBUG`, `-Onone` and `-O` by configuration type and the
  target's `PRODUCT_NAME`. `SWIFT_VERSION` is 5.0 below every level when nothing sets it.
- The values of the generated plist keys: build-setting references, `6.0` for the dictionary
  version, `1.0` and `1` for the versions; properties that name `$(MARKETING_VERSION)` replace them.
- The order of configurations and scheme `config` defaults: by name.
- A matching conditional setting wins over an unconditional one of its level whatever the order.
- `TEST_HOST` is not set, and `TEST_TARGET_NAME` is the first target dependency of a UI test.
- `include`'s `enable` from an unset variable is false.
