<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/Bundle

Spec memo for the class `Bundle` (Objective-C `NSBundle`): the main bundle, making a bundle from
a directory path, a file URL or a class, the identifier and the paths and URLs of the bundle and
of its standard subdirectories, the information property list (`infoDictionary`,
`localizedInfoDictionary`, `object(forInfoDictionaryKey:)`), the lookup of resources by name,
extension, subdirectory and localization (instance and class methods, URL and path forms), and
the localization members (`localizations`, `preferredLocalizations`, `developmentLocalization`,
`preferredLocalizations(from:)`, `preferredLocalizations(from:forPreferences:)`).

Every statement under "Documented behavior" is an own-words summary of the cited page; nothing is
quoted. "Unspecified: confirm with a probe" items name the inputs that make the possible answers
differ and what a probe records to tell them apart. Oracle answers are stated only under "Oracle
answers", each citing its golden `conformance/goldens/Foundation/Bundle/<name>.json` as
`[G:<name>]`; what no golden records stays under "Not probed".

## Sources

Fetched 2026-12-13, one page at a time, more than one second apart, as the page data the
documentation site renders (`https://developer.apple.com/tutorials/data/documentation/<path>.json`
for the page `https://developer.apple.com/documentation/<path>`). The exact URL of each member's
page is in `api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [B] | https://developer.apple.com/documentation/foundation/bundle (topics, inheritance, conformances) |
| [Main] | .../bundle/main |
| [Path] | .../bundle/init(path:) |
| [URL] | .../bundle/init(url:)-3n9rf and .../bundle/init(url:)-a2t0 (two pages, same Swift declaration) |
| [For] | .../bundle/init(for:) |
| [Id] | .../bundle/bundleidentifier |
| [BP] | .../bundle/bundlepath, .../bundle/bundleurl |
| [Dirs] | .../bundle/resourcepath, resourceurl, executablepath, executableurl, privateframeworkspath, privateframeworksurl, sharedframeworkspath, sharedframeworksurl, sharedsupportpath, sharedsupporturl, builtinpluginspath, builtinpluginsurl |
| [Aux] | .../bundle/path(forauxiliaryexecutable:), .../bundle/url(forauxiliaryexecutable:) |
| [Info] | .../bundle/infodictionary |
| [LInfo] | .../bundle/localizedinfodictionary |
| [Obj] | .../bundle/object(forinfodictionarykey:) |
| [U1] | .../bundle/url(forresource:withextension:) |
| [U2] | .../bundle/url(forresource:withextension:subdirectory:) |
| [U3] | .../bundle/url(forresource:withextension:subdirectory:localization:) |
| [Us2] | .../bundle/urls(forresourceswithextension:subdirectory:) |
| [Us3] | .../bundle/urls(forresourceswithextension:subdirectory:localization:) |
| [UC] | .../bundle/url(forresource:withextension:subdirectory:in:) |
| [UsC] | .../bundle/urls(forresourceswithextension:subdirectory:in:) |
| [P1] | .../bundle/path(forresource:oftype:) |
| [P2] | .../bundle/path(forresource:oftype:indirectory:)-swift.method |
| [P3] | .../bundle/path(forresource:oftype:indirectory:forlocalization:) |
| [Ps2] | .../bundle/paths(forresourcesoftype:indirectory:)-swift.method |
| [Ps3] | .../bundle/paths(forresourcesoftype:indirectory:forlocalization:) |
| [PC] | .../bundle/path(forresource:oftype:indirectory:)-swift.type.method |
| [PsC] | .../bundle/paths(forresourcesoftype:indirectory:)-swift.type.method |
| [Loc] | .../bundle/localizations |
| [PLoc] | .../bundle/preferredlocalizations |
| [Dev] | .../bundle/developmentlocalization |
| [PF] | .../bundle/preferredlocalizations(from:) |
| [PFP] | .../bundle/preferredlocalizations(from:forpreferences:) |
| [Search] | Bundle Programming Guide, "The Bundle Search Pattern": https://developer.apple.com/library/archive/documentation/CoreFoundation/Conceptual/CFBundles/AccessingaBundlesContents/AccessingaBundlesContents.html |
| [APFS] | Apple File System Reference, Directory Records, `j_drec_hashed_key_t`: https://developer.apple.com/support/downloads/Apple-File-System-Reference.pdf |
| [Types] | Bundle Programming Guide, bundle structures: https://developer.apple.com/library/archive/documentation/CoreFoundation/Conceptual/CFBundles/BundleTypes/BundleTypes.html |

(`...` stands for `https://developer.apple.com/documentation/foundation`.)

Apple's official OSS: swift-foundation (vendored under `ThirdParty/swift-foundation`) holds, outside
Apple's framework build, a `package` structure `Bundle` in
`Sources/FoundationEssentials/Bundle+Stub.swift` with `main`, an empty `localizations`, an empty
`infoDictionary` and a fallback `preferredLocalizations(from:forPreferences:)`. It is a placeholder
for swift-foundation's own use, invisible to app code, and says nothing about iOS behavior; this
memo takes no fact from it. Nashi's `Foundation` declares its own class, which shadows that name
inside the module.

## Scope

### The declarations

52 entries of `api-docs/Foundation.json` carry `"area": "Foundation/Bundle"`: the class (moved from
`Foundation/TypeIndex`, whose compile probe `Foundation/TypeIndex/compile_Bundle` it keeps), 43
members, and the eight conformances [B] lists (`CVarArg`, `CustomDebugStringConvertible`,
`CustomStringConvertible`, `Equatable`, `Hashable`, `NSObjectProtocol`, `Sendable`,
`SendableMetatype`); the first six come through `NSObject`, which `Bundle` inherits from.

Availability: the members whose type or argument is `URL` are from iOS 4.0 (macOS 10.6, Mac
Catalyst 13.1); all others from iOS 2.0. Nothing in the area is deprecated.

Two pages exist for `convenience init?(url:)` [URL]: one lists iOS, iPadOS, Mac Catalyst, macOS,
tvOS and watchOS, the other iOS, iPadOS, Mac Catalyst and visionOS. The single entry points at
the first and takes visionOS 1.0 from the second. The pages `init(URL:)` (two) and
`init(forClass:)` are older Swift spellings listed under "Initializers" without text; they are not
entries.

Two pairs share a name: `path(forResource:ofType:inDirectory:)` and
`paths(forResourcesOfType:inDirectory:)` each exist as an instance method (third argument: a
subdirectory, optional) and as a class method (third argument: the bundle's directory, not
optional). Each has its own entry.

### What Nashi declares

`Sources/Foundation/Bundle/Bundle.swift` declares `open class Bundle: NSObject` with the
Objective-C name `NSBundle`, the members above, and `extension Bundle: @unchecked Sendable {}`.
Bundle prepares a one-shot, thread-local replacement for its call to `NSObject.init()`.
The Objective-C initializer consumes it before resolving the interned instance.

### Not in this area

On [B] but not named by the goal of the item; none has an entry or a declaration:

- `allBundles`, `allFrameworks`, `init(identifier:)`: they answer from the set of bundles and
  frameworks the process has loaded or the system can find, which needs a model of the loaded
  frameworks first; a later item may add them.
- `appStoreReceiptURL`: tied to StoreKit receipts.
- Nib loading (`loadNibNamed(_:owner:options:)`, `loadNibNamed(_:owner:topLevelObjects:)`): UIKit.
- Image, sound and help resources (`urlForImageResource(_:)`, `pathForImageResource(_:)`,
  `image(forResource:)`, `path(forSoundResource:)`, `contextHelp(forKey:)`): macOS (AppKit) only.
- `localizedString(forKey:value:table:)` and `localizedString(forKey:value:table:localizations:)`:
  string tables belong with `NSLocalizedString` in an area of their own.
- On-demand resources (`setPreservationPriority(_:forTags:)`, `preservationPriority(forTag:)`).
- Class and code loading (`classNamed(_:)`, `principalClass`, `didLoadNotification`,
  `NSLoadedClasses`, `didLoadMessage`, `executableArchitectures`, `preflight()`, `load()`,
  `loadAndReturnError()`, `unload()`, `isLoaded`, the Mach-O architecture constants) and the
  `NSExecutable…Error` constants: dynamic loading of bundles is not supported on iOS [Types].

## Documented behavior

### Bundle layouts

- An iOS app bundle is flat: the executable, `Info.plist` and the nonlocalized resources sit at the
  top level of the `.app` directory, localized resources in `<language>.lproj` directories beside
  them; an iOS app bundle has no `Resources` directory [Types]. For an iOS bundle the top-level
  resource directory is the bundle directory itself [P2][Ps2][Us2].
- A macOS-style bundle has a `Contents` directory holding `Info.plist`, `MacOS` (executable),
  `Resources`, `Frameworks`, `PlugIns`, `SharedFrameworks` and `SharedSupport`; the `Contents`
  directory marks the modern layout [Types]. No page says how the class decides which layout a
  directory has (U-L1).
- The file name `Info.plist` is looked up case-sensitively [Types].

### The main bundle and creation

- `main` answers the bundle whose directory holds the running executable; for an app it gives
  access to the app's bundle directory [Main]. The Objective-C page notes it can be nil; the Swift
  declaration is not optional.
- `init?(path:)` takes the full path of a directory; symbolic links in it must resolve [Path]. If a
  bundle for that path already exists, that object is answered instead of a new one; if the path
  does not exist or cannot be accessed, the answer is `nil` [Path].
- `init?(url:)` is the same for a file URL of a directory, with the same reuse of an existing
  object and `nil` for a missing or inaccessible directory [URL]. The second page phrases the
  failure as a URL that does not name an accessible bundle directory [URL].
- `init(for:)` answers the bundle that loaded the class, or the framework's bundle when the class
  is defined in a framework, or else the main bundle; an existing bundle object is reused [For].

### Information

- `bundleIdentifier` is the value of `CFBundleIdentifier` in the bundle's `Info.plist` [Id].
- `bundlePath` and `bundleURL` give the bundle directory as a full path and as a URL [BP].
- `resourcePath`/`resourceURL`, `executablePath`/`executableURL`, `privateFrameworksPath`/`URL`,
  `sharedFrameworksPath`/`URL`, `sharedSupportPath`/`URL`, `builtInPlugInsPath`/`URL` give the
  resource directory, the executable, and the subdirectories for private frameworks, shared
  frameworks, shared support files and plug-ins [Dirs]; all are optional and the pages warn that
  unusual or old layouts may have none [Dirs].
- `path(forAuxiliaryExecutable:)` and `url(forAuxiliaryExecutable:)` give the location of an
  executable with the given name inside the bundle [Aux].
- `infoDictionary` is built from `Info.plist`. Without that file it holds only private keys the
  class uses itself; the class may add keys of its own in any case [Info].
- `localizedInfoDictionary` holds the keys of the localized property list of the localization the
  user prefers, or of the best one the bundle has [LInfo].
- `object(forInfoDictionaryKey:)` answers the value of a key of `Info.plist`, the localized value
  when there is one, which is why the page recommends it over reading `infoDictionary` [Obj].

### Resource lookup

- Search order [Search]: the bundle first picks one localization for the whole lookup, the first
  of the user's preferred languages that has an `.lproj` directory, or else the development
  language. Then it looks in the nonlocalized resources, then the region-specific localization,
  then the language-only localization, then the development language (`CFBundleDevelopmentRegion`).
  A nonlocalized file wins over a localized one of the same name. Resource names are compared
  case-sensitively, even on a case-insensitive file system [Search].
- `path(forResource:ofType:)` looks in the nonlocalized resource directory and then at the top of
  the `.lproj` directories in the user's preference order; it does not descend into other
  subdirectories [P1]. A `nil` name answers the first file with the extension; a `nil` or empty
  extension means the file has no extension and the name must match exactly [P1][U1].
- With a subdirectory (`subdirectory:` / `inDirectory:`), the search covers that subdirectory of
  the resource directory and the same subdirectory of each `.lproj` directory [P2][Ps2][Us2]; a
  `nil` subdirectory means the top level [P2].
- `path(forResource:ofType:inDirectory:)` [P2] says that with a `nil` or empty extension it
  descends into subdirectories and with an extension it does not; its parameter text also says
  "all files" are answered for a `nil` extension. The other single-result pages read a `nil`
  extension as "no extension" (U-R7).
- The variants with a localization (`localization:` / `forLocalization:`) search the nonlocalized
  resources and only the `.lproj` directory of the named localization (its name without `.lproj`)
  [P3][Ps3][U3][Us3].
- The plural forms answer every matching file; a `nil` or empty extension answers every file of
  the subdirectory [Ps2][Us2][PsC][UsC]. `paths(…)` answers an empty array when nothing matches
  [Ps2]. `urls(forResourcesWithExtension:subdirectory:)` says it answers `nil` when no files are
  at the subdirectory with the extension and also that it answers an empty array when none
  match (U-R6) [Us2]; the localized and class forms say empty array [Us3][UsC].
- The class methods take the bundle's directory (`in bundleURL:` / `inDirectory bundlePath:`)
  instead of an instance and answer `nil` or an empty array when that directory does not exist or
  cannot be read [PC][PsC][UC][UsC].
- [U2]'s parameter text describes `subdirectory` as the bundle's top-level directory, which is
  the text of the class method; this memo reads it as a subdirectory, like the parameter label
  (U-R8 confirms). [U3] calls itself the equivalent of the plural method; it answers one URL.

### Localizations

- `localizations` lists the language IDs of all localizations in the bundle [Loc].
- `preferredLocalizations` lists the bundle's localizations ordered by the user's language
  preferences [PLoc].
- `developmentLocalization` is the value of `CFBundleDevelopmentRegion` [Dev].
- `preferredLocalizations(from:)` answers, from the given list and for the current user, only the
  localizations the bundle would take content from: usually one localization without region, or
  one with a region followed by its region-less fallback [PF].
- `preferredLocalizations(from:forPreferences:)` does the same against a given list of BCP 47
  preferences, the user's own when that list is `nil`; when nothing preferred is available it
  answers one value of the given list [PFP].

## Means of observation

Probes make their bundles below a fresh directory of their own under
`FileManager.default.temporaryDirectory` (a UUID name), write `Info.plist` as XML property-list
text, resource files with fixed contents, `.lproj` directories and subdirectories, make the
bundle with `init(path:)` or `init(url:)`, and remove the directory at the end. They record:

- paths and URLs relative to the probe's own directory (the prefix differs between hosts), and
  separately whether a path equals the input string exactly;
- plural resource results both in the returned order and sorted, keeping a missing array
  distinguishable from an empty one;
- object identity (`===`) between two bundles, never an address or a `description` with one;
- for `Bundle.main` and `init(for:)`, compare identifiers reported by the running app's Bundle
  APIs, compare the executable's last path component with the launch argument's last component,
  and record the bundle layout relative to `bundlePath`.

## Ended the process

The Foundation/Bundle oracle run `001797231333244-2c09c96a` observed these terminations:

- The process ended when `Bundle(url:)` was given the non-file URL `https://example.com/x`.
  Precondition, as far as observed: the URL passed to `init(url:)` is a file URL. Bounding
  probes: `url_non_file` (records only that the input is not a file URL, `[G:url_non_file]`)
  and `url_file_directory` (a file URL of an existing directory makes a bundle,
  `[G:url_file_directory]`).
- The process ended in a probe that made `Bundle(path:)` on a directory whose `Info.plist` held
  the integer `42` under `CFBundleIdentifier` and then read `infoDictionary` and
  `bundleIdentifier`; the run does not tell which of the three calls ended it. Precondition, as
  far as observed: `CFBundleIdentifier`, when present, is a property-list string. Bounding
  probes: `info_identifier_number` (records only that the decoded fixture value is not a string,
  `[G:info_identifier_number]`) and `info_identifier_numeric_string` (the same digits as a
  string answer `"42"`, `[G:info_identifier_numeric_string]`). Not probed: which of the three
  calls ends the process. Any probe that settles it ends the oracle host's process, so it is
  not run; Nashi treats a non-string `CFBundleIdentifier` as outside the precondition.

### Probe coverage

Compile probes record the types and labels from the declarations above. Public behavior probes
exercise the open questions below. The protected set samples creation and reuse, class lookup,
flat layout and executable paths, plist parsing and localized overrides, resource lookup and
enumeration, and localization selection using alternate inputs to the same public cases.

The locale-dependent probes use the oracle host's pinned language and locale. The relative-path
probes temporarily enter their fixture directory and restore the previous working directory.
The fixture directory's unique name is never recorded.

## Oracle answers

Observed on the oracle host (simulator language English) in the area's runs; each statement
cites the golden that records it. Paths are given relative to the probe's fixture directory,
which holds `Sample.bundle` unless said otherwise; "found" means the path and the URL forms both
answer that file, the URL is a file URL whose `path` equals the path form and starts with
`bundlePath` followed by `/`.

### Creation and identity

- A-C1 `init(path:)` answers `nil` for a missing directory, a regular file and `""`; it answers a
  bundle for an existing directory with no `Info.plist` (then `bundleIdentifier` is `nil`,
  `infoDictionary` is empty and `localizations` is `[]`) [G:path_missing] [G:path_file]
  [G:path_empty_string] [G:path_empty_directory].
- A-C2 Relative paths are taken against the current directory: `"."` inside the bundle directory
  and `"Sample.bundle"` beside it both answer the bundle with an absolute `bundlePath`; a
  relative name that does not exist answers `nil` [G:path_relative_dot] [G:path_relative_name]
  [G:path_relative_missing].
- A-C3 Spellings `dir/`, `root//Sample.bundle`, `root/./Sample.bundle`,
  `root/sibling/../Sample.bundle` and a path through a symbolic link to `root` all answer the
  very bundle (`===`) made from the plain path, and its `bundlePath` is the plain path, not the
  input. Both `bundlePath` and `bundleURL.path` record `Sample.bundle` relative to the fixture
  [G:path_spelling_trailing_slash] [G:path_spelling_double_slash] [G:path_spelling_dot]
  [G:path_spelling_parent] [G:path_spelling_symlink].
- A-C4 Reuse: two `init(path:)`, `init(path:)` and `init(url:)`, and two `init(url:)` calls of
  one directory answer the same object; after the directory is removed and made again with a
  different `Info.plist`, `init(path:)` still answers the old object [G:reuse_initializers]
  [G:reuse_recreated_directory].
- A-C5 `init(url:)` with a file URL without the trailing slash makes the bundle, and its
  `bundleURL.absoluteString` ends in `/` [G:url_without_directory_marker]. A file URL of a
  regular file, and of a missing directory, answers `nil` [G:url_file] [G:url_missing].
- A-C6 `init(for:)`: a class of the probe app answers `Bundle.main` with the same identifier.
  `NSObject.self` answers a bundle distinct from `main` with a `nil` identifier; `NSString.self` answers a bundle that is not `main` with identifier
  `com.apple.Foundation`; a second call with the same class answers the same object
  [G:class_bundle_probe_class] [G:class_bundle_nsobject] [G:class_bundle_nsstring].
- A-C7 `Bundle.main === Bundle.main`, and `init(path: main.bundlePath)` and
  `init(url: main.bundleURL)` answer `main` [G:main_identity]. `main.bundleIdentifier` equals
  `infoDictionary["CFBundleIdentifier"]` and `object(forInfoDictionaryKey:)` of that key
  [G:main_info].

- A-C8 The class bundle for `AnyCancellable.self` has identifier `com.apple.combine`, and
  is distinct from both the main bundle and the Foundation bundle [G:class_bundle_anycancellable].
  The paths of the `NSObject` and `NSString` bundles are distinct and neither encloses the other
  [G:class_bundle_nsobject_path].
  On the Nashi target, a flat Swift framework library exports
  `_NashiBundleMetadata_<library>`, where `<library>` is the name between `lib` and `.so`.
  The function returns a static, NUL-terminated UTF-8 framework name with an optional
  identifier on the next line. A native library can instead install a framework directory
  adjacent to its image under the image file name plus `.framework`, including as a symlink.
- A-C9 The class bundle for `UIView.self` has identifier `com.apple.UIKitCore`
  [G:class_bundle_uikit_identifier]. Its probe imports UIKit and names `UIView`, which Nashi's
  UIKit declares only in M5; until then the probe does not compile on the target (see
  `docs/known-gaps.md`).

- A-C10 Two calls to the inherited path initializer on the same Bundle subclass and directory
  return the same object, with the subclass as its dynamic type [G:path_subclass_reuse].

### Paths

- A-L1 Flat layout (`Info.plist` at the top): `resourcePath` is `bundlePath` itself;
  `privateFrameworksPath`, `sharedFrameworksPath`, `sharedSupportPath` and `builtInPlugInsPath`
  are `bundlePath` plus `/Frameworks`, `/SharedFrameworks`, `/SharedSupport`, `/PlugIns`,
  answered whether or not those directories exist; each URL form is present and its `path`
  equals the path form; `bundleURL` is a file URL whose `path` equals `bundlePath`, and
  `bundlePath` equals the input path [G:layout_flat] [G:layout_flat_standard_directories].
- A-L2 With `Contents/Info.plist`: `infoDictionary` is read from `Contents/Info.plist`;
  `resourcePath` is `Contents/Resources` and the other four are under `Contents/` with the same
  names as in A-L1 [G:layout_contents].
- A-L3 `executablePath`/`executableURL`: `CFBundleExecutable` naming an existing file answers
  that file; naming a missing file answers `nil`; with the key absent, a file named like the
  bundle without its extension (`Sample`) is answered; with neither, `nil`
  [G:executable_present] [G:executable_missing] [G:executable_without_key] [G:layout_flat].
  `path(forAuxiliaryExecutable:)` and `url(forAuxiliaryExecutable:)` answer an existing file at
  the top of the bundle and `nil` for a missing name [G:executable_present]
  [G:executable_missing].
- A-L4 `Bundle.main`: `resourcePath` equals `bundlePath`. The last component of `executablePath`
  matches the last component of the app's launch argument. The four other paths are `/Frameworks`, `/SharedFrameworks`,
  `/SharedSupport`, `/PlugIns`; every URL form is present and agrees with its path [G:layout_main].

- A-L5 In the Contents layout both the executable named in the plist and the auxiliary executable
  are found below `Contents/MacOS` [G:executable_contents] [G:auxiliary_executable_contents].

### Information property list

- A-I1 `infoDictionary` keys are exactly the file's keys for an XML and for a binary plist with
  only `CFBundleIdentifier`; an empty plist dictionary, a missing `Info.plist` and a file that is
  not a property list all give an empty dictionary (not `nil`) and a `nil` identifier
  [G:info_identifier_only] [G:info_binary] [G:info_empty] [G:info_missing] [G:info_invalid].
- A-I2 `bundleIdentifier` is `""` for an empty-string value and `"42"` for the string `"42"`
  [G:info_identifier_empty] [G:info_identifier_numeric_string].
- A-I3 After `Info.plist` is rewritten, the same object and a new `init(path:)` (which answers
  the same object, A-C4) both still answer the old identifier [G:info_cache].
- A-I4 With `en.lproj/InfoPlist.strings` and `fr.lproj/InfoPlist.strings` overriding a key:
  `infoDictionary` keeps the plain value, `object(forInfoDictionaryKey:)` answers the English
  value, `localizedInfoDictionary` holds only the strings file's keys; without strings files
  `localizedInfoDictionary` is `nil`; a missing key answers `nil` [G:info_localized]
  [G:info_plain].
- A-I5 Values read through `object(forInfoDictionaryKey:)` include the string `sample`, the
  integer `17`, the real `2.5`, the Boolean `true`, the date 120 seconds after the reference
  date, the bytes `[0, 3, 255]`, the array `["one", "two"]`, and the dictionary
  `["field": "value"]`. Serializing the numeric values to an XML property list records their
  kinds as `integer`, `real`, and `boolean`, respectively [G:info_value_kinds].

### Resource lookup

Instance forms, unlocalized (`url(forResource:withExtension:[subdirectory:])`, `path(…)`):

- A-R1 Found: name+extension (`a`,`txt`); name with the extension and `nil` extension
  (`a.txt`,`nil`); extension with a leading dot (`a`,`.txt`); name with a slash (`sub/a`,`txt`)
  answers `sub/a.txt` [G:resource_explicit_extension] [G:resource_extension_in_name]
  [G:resource_leading_dot_extension] [G:resource_slash_in_name].
- A-R2 Name `""` with `txt` finds `a.txt` like a `nil` name; with `a.txt` and `b.txt`, a `nil`
  name answers `b.txt`; `nil` name and `nil` extension answer `nil`; extension `""` with files
  `a` and `a.txt` answers `a` [G:resource_empty_name] [G:resource_nil_name]
  [G:resource_nil_name_and_extension] [G:resource_empty_extension].
- A-R3 Case-sensitive: `A`/`txt` and `a`/`TXT` answer `nil` for `a.txt`; a missing name answers
  `nil` [G:resource_name_case] [G:resource_extension_case] [G:resource_missing_name].
- A-R4 Precedence: a top-level file wins over `en.lproj`; a file only in `Base.lproj` is found
  there; a file only in `fr.lproj` is not found, whether `en.lproj` exists or `fr.lproj` is the
  only localization (development region `en`) [G:resource_global_precedence]
  [G:resource_base_language] [G:resource_other_language] [G:resource_sole_language]. With the
  development region `fr` and only `fr.lproj/a.txt`, it is found [G:resource_class_development].
- A-R5 Subdirectory: `sub` and `sub/` answer `sub/a.txt` (no doubled slash); `/sub` answers the
  path with `//sub/a.txt` after the bundle path; `sub/deep` answers the nested file;
  `../outside` answers `nil` though the file exists; the top-level forms without the
  subdirectory answer `nil` in all these [G:resource_subdirectory]
  [G:resource_subdirectory_trailing_slash] [G:resource_subdirectory_leading_slash]
  [G:resource_subdirectory_nested] [G:resource_subdirectory_parent].
- A-R6 A directory is a resource: `sub`/`nil` answers `sub`, and its URL's `absoluteString`
  ends in `/`; a symbolic link `link.txt` is answered at the link's own path, not its target
  [G:resource_directory_entry] [G:resource_symbolic_link].

Localized forms (`…localization:` / `…forLocalization:`):

- A-R7 `"fr"` with `fr.lproj/a.txt` answers it; `"fr"` with only `en.lproj/a.txt` answers `nil`;
  `"fr"` with `fr.lproj/sub/a.txt` and subdirectory `sub` answers it; `"fr"` with a top-level
  `a.txt` and `fr.lproj/a.txt` answers the top-level file; `"Base"` answers `Base.lproj/a.txt`;
  `""`, `"fr.lproj"` and `nil` answer `nil` with files only in `en.lproj` and `fr.lproj`
  [G:resource_localized_present] [G:resource_localized_absent]
  [G:resource_localized_subdirectory] [G:resource_localized_global_precedence]
  [G:resource_localized_base] [G:resource_localized_empty] [G:resource_localized_with_suffix]
  [G:resource_localized_nil].

Plural forms:

- A-R8 Top-level `z.txt`, `a.txt`, `b.txt`, `ignored.dat` (created in that order), extension
  `txt`: every plural form (instance URL/path, localized with `nil`, class URL/path) answers the
  three `.txt` files in the order `z`, `b`, `a` [G:resources_ordered_matches].
- A-R9 In `sub` holding `x`, `y.txt` and `deep/z`, extension `nil` and `""` both answer `deep`,
  `y.txt`, `x` in that order (the directory `deep` itself, not its contents; no recursion)
  [G:resources_nil_extension] [G:resources_empty_extension].
- A-R10 With `a.txt`, `en.lproj/b.txt`, `fr.lproj/c.txt`: the unlocalized forms answer `a.txt`
  and `en.lproj/b.txt`; the forms with `"fr"` answer `a.txt` and `fr.lproj/c.txt`
  [G:resources_explicit_localization].
- A-R11 No match answers `[]` (not `nil`): an existing subdirectory without the extension, a
  missing subdirectory, in all instance and localized forms and in the class URL form
  [G:resources_missing_extension] [G:resources_missing_subdirectory].

Class forms (`in:` / `inDirectory:`):

- A-R12 On an existing bundle directory the class URL and path forms answer as the instance forms
  [G:resource_class_present] [G:resource_class_absent] [G:resource_class_development]. On a
  missing directory the single forms answer `nil`, `urls(forResourcesWithExtension:subdirectory:in:)`
  answers `nil`, and `paths(forResourcesOfType:inDirectory:)` answers `[]`
  [G:resource_class_missing_directory].

### Localizations

- A-N1 `localizations` takes one entry per `.lproj` name (a file named `de.lproj` counts) plus the
  development region when no `.lproj` exists (`["fr"]`), `[]` when `CFBundleDevelopmentRegion`
  is `""` and none exists; `Base` is listed; `CFBundleLocalizations` entries come first in the
  answer, followed by the directory names, with a duplicate kept (`fr` twice)
  [G:localizations_directories] [G:localizations_declared_languages]
  [G:localizations_no_directories] [G:localizations_empty_development].
  Recorded orders: directories `en`,`fr`,`Base`,`pt-BR`,`de` (made in that order) answer
  `de, en, Base, pt-BR, fr`; with `CFBundleLocalizations` `["ja","fr","it"]` the answer is
  `ja, fr, it, de, en, Base, pt-BR, fr`; `fr`,`ja` answer `ja, fr`
  [G:localizations_absent_development].
- A-N2 `developmentLocalization`: `"fr"` when set to `"fr"`; `nil` when set to `""` and when
  absent [G:localizations_directories] [G:localizations_empty_development]
  [G:localizations_absent_development].
- A-N3 `preferredLocalizations`: `["en"]` for the bundles of A-N1 that hold `en`, and for the one
  with no localization and an empty development region; `["fr"]` for the one with only the
  development region `fr`; `["ja"]` for the bundle with `fr.lproj` and `ja.lproj` and no
  development region [G:localizations_directories] [G:localizations_declared_languages]
  [G:localizations_empty_development] [G:localizations_no_directories]
  [G:localizations_absent_development].
- A-N4 `preferredLocalizations(from:forPreferences:)` (explicit) and `preferredLocalizations(from:)`
  (current; the `nil`-preferences form answered the same in every row):

  | available | preferences | explicit | current / nil |
  |---|---|---|---|
  | en, fr, de | fr | fr | en |
  | fr, fr-CA | fr-CA | fr-CA, fr | fr |
  | fr, fr-CA | fr-FR | fr | fr |
  | en, fr | ja | en | en |
  | fr, en | ja | en | en |
  | en, en-GB | en-AU | en-GB, en | en |
  | zh-Hans, zh-Hant | zh-TW | zh-Hant | zh-Hans |
  | pt, pt-BR | pt-PT | pt | pt |
  | EN, fr | en | EN | EN |
  | en_GB, en | en-GB | en_GB, en | en |
  | Base, fr | en | Base | Base |
  | (empty) | en | en | en |
  | en, fr | (empty) | en | en |
  | fr, en, en-GB | nil | en | en |

  Sources: [G:preferred_exact] [G:preferred_exact_region] [G:preferred_region_fallback]
  [G:preferred_no_match] [G:preferred_no_match_reversed] [G:preferred_alternate_region]
  [G:preferred_script] [G:preferred_portuguese_region] [G:preferred_case]
  [G:preferred_separator] [G:preferred_base] [G:preferred_empty_available]
  [G:preferred_empty_preferences] [G:preferred_nil_preferences]. These rows show region
  fallback to the region-less entry, case-insensitive and `_`/`-`-insensitive matching that
  answers the entry as spelled in `available`, `en` when nothing matches even if `en` is not
  listed first (and when `available` is empty), and `Base` standing in for a missing `en`.
  The table records the observed rows. Nashi uses ICU-backed language parents and likely scripts
  for regional and script fallback.

### Additional oracle answers

- A-R13 When English is preferred and the development language is English, an entry only in
  `en-GB.lproj` or only in `pt-BR.lproj` is absent [G:resource_english_region]
  [G:resource_unrelated_region].
- A-R14 A directory without an information plist still participates in plural class lookups.
  The class URL forms also find an entry in an existing requested subdirectory
  [G:resource_class_without_plist] [G:resource_class_subdirectory].
- A-R15 Both creation orders in each fixture produce identical output order for ten names.
  The nil-name single lookup returns the first entry in the plural result
  [G:localizations_creation_order] [G:resources_creation_order].
- A-N5 With available `fr, en` and preferences `ja, fr`, the result is `fr`. With available
  `zh-Hans, zh-Hant`, `zh-Hant-HK` selects `zh-Hant`. With available `fr, de` and preference
  `ja`, the result is `fr` [G:preferred_second_language] [G:preferred_script_region]
  [G:preferred_no_match_without_english].

- A-L6 An empty `Contents` directory beside the root `Info.plist` selects the Contents
  layout. The root plist key is absent and the resource path is `Contents/Resources`
  [G:layout_empty_contents].
- A-I6 Rewriting `Info.plist` after construction and before the first dictionary read
  makes that read return the new value [G:info_first_read_after_rewrite]. A-I3 records
  that subsequent reads keep the cached contents.
- A-R16 Named and plural lookup return a symbolic link entry whose target was removed
  [G:resource_dangling_link].
- A-R17 Implicit plural lookup returns the global, English and Base copies of the same name
  in that order, omitting the German development copy. Explicit French lookup returns
  the global and French copies
  [G:resources_duplicate_localized_names]. Implicit lookup finds a file present only in
  the selected localization, while explicit nil localization returns an empty array
  [G:resources_nil_localization_without_global].
- A-R18 The enumeration fixture returns `itemd4fzb11e61.txt`, `sentinel.txt`,
  `item44cz127690.txt` [G:resources_colliding_names]. These names have distinct keys
  under Nashi's ordering. The accent fixture returns eagle, Éclair, étage and Étoile
  in that order, with combining accents in the returned URL path components
  [G:resources_accent_normalization]. Nashi uses the on-disk spelling for the returned
  Linux paths so that those paths can be used to open the enumerated entries.
- A-R19 Two lowercase ASCII filenames with equal directory keys are returned in the same
  order for both creation orders. The name made of 32 `a` characters followed by `.txt`
  comes first, consistent with Nashi's UTF-8 lexicographic tie-break
  [G:resources_equal_key_order].
- A-R20 For two filenames with the same case-folded directory key (`0x0538ab`),
  the uppercase `Z` name comes before the lowercase `a` name in both creation orders
  [G:resources_equal_key_case_order]. Raw UTF-8 order gives that result for this
  pair. Case-folded order would put the `a` name first.
- A-R21 The equal-key pair beginning with composed `é` and `fö` is returned in that order
  for both creation orders. Both returned names use decomposed UTF-8 bytes
  [G:resources_equal_key_unicode_order]. This pair distinguishes decomposed ordering
  from ordering by the original composed spellings.
- A-R22 With English preferred, an English directory containing a `.dat` file and a French
  development directory containing the only `.txt` file, preferred localizations remain
  English. Both single and plural `.txt` lookups find the French file
  [G:resources_development_fallback]. A-R17 records a plural lookup where earlier
  search locations supply matches and the development copy is omitted.
- A-N6 With available English variants `en-GB` and `en-NZ`, preference `en-AU` yields
  `en-GB` even when the available array is reversed [G:preferred_region_tie].
- A-N7 With available `es-PE` and `es-CO`, preference `es-EC` yields the first of
  those two variants in each offered order [G:preferred_spanish_region_tie].

Nashi models hashed directory entry ordering using the filename hash in [APFS].
It canonically decomposes and case-folds filenames before taking the low 22 bits of
CRC-32C over their little-endian UTF-32 representation. For equal hashes it compares
canonical decompositions by case-preserving UTF-8 bytes. A-R19 through A-R21
record orders consistent with that tie-break for their filename pairs. Nashi uses
the original bytes to break any remaining ties between canonically equivalent
Linux directory entries.

## Not probed

Every item is "Unspecified: confirm with a probe".

- UIKit class bundle reuse. Compare the objects returned by two calls to
  `Bundle(for: UIView.self)` using identity.

- Localized information and implicit resource and localization matching with French as the
  first user preference. The oracle configuration pins English.
- Regional ordering beyond A-N6 and A-N7. Compare two sibling variants with their
  parent also available and reverse the order of the offered variants.
