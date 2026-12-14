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
differ and what a probe records to tell them apart. No golden of this area exists when this memo
is written; nothing below is an oracle answer. All open questions are therefore under "Not
probed" until the oracle has run the area's probes.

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
Objective-C name `NSBundle`, every member above with the body `nashiUnimplemented("Bundle.<member>")`,
and `extension Bundle: @unchecked Sendable {}`.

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
- for `Bundle.main` and `init(for:)` only what the probe app fixes: the identifier, the relation
  of each path to `bundlePath` (the suffix after it), whether `infoDictionary` holds a key.

## Ended the process

The Foundation/Bundle oracle run `001797231333244-2c09c96a` observed these terminations:

- `Bundle(url:)` raised an invalid-argument exception when given `https://example.com/x`.
  The initializer has no existing bundle receiver and requires a file URL. The public probes
  check the input's file-URL status before calling the initializer and exercise a file URL for
  an existing directory named `x` under the temporary fixture.
- The identifier probe raised an invalid-argument exception while constructing or inspecting a
  `Bundle` for an existing `Sample.bundle` directory whose `Info.plist` contains only the
  integer `CFBundleIdentifier` value `42`. The probe called `Bundle(path:)` and then attempted
  to read `infoDictionary` and `bundleIdentifier`. The result does not isolate the call.
  When supplying `CFBundleIdentifier`, use a property-list string. The public probes verify
  the malformed value's type before constructing a bundle and read `bundleIdentifier` with the
  same digits supplied as a string.

### Probe coverage

Compile probes record the types and labels from the declarations above. Public behavior probes
exercise the open questions below. The protected set samples creation and reuse, class lookup,
flat layout and executable paths, plist parsing and localized overrides, resource lookup and
enumeration, and localization selection using alternate inputs to the same public cases.

The locale-dependent probes use the oracle host's pinned language and locale. The relative-path
probes temporarily enter their fixture directory and restore the previous working directory.
The fixture directory's unique name is never recorded.

## Awaiting oracle observations

Every item is "Unspecified: confirm with a probe".

### Creation

- U-C1 `init(path:)` on an existing directory with no `Info.plist` and no files: `nil`, or a
  bundle (then record `bundleIdentifier`, `infoDictionary` keys, `localizations`).
- U-C2 `init(path:)` on a regular file; on an empty string; on a relative path (`"."`, a name
  in the current directory): `nil` or a bundle, and if a bundle, its `bundlePath`.
- U-C3 Path spelling: `bundlePath` after a trailing `/`, a doubled `//`, a `.` or `..`
  component, and a symbolic-link component (the temporary directory itself may be reached through
  one): kept as given, standardized, or resolved. Whether the bundle from the spelled variant is
  `===` the one from the plain path.
- U-C4 Reuse: two `init(path:)` calls with the same path are `===` (documented; confirm); a
  bundle from `init(path:)` and one from `init(url:)` of the same directory are `===` or not;
  after the directory is removed and made again, a new call answers the old object or a new one.
- U-C5 With a file URL lacking the trailing slash: does `bundleURL.absoluteString` end in `/`?
  See “Ended the process” for non-file URLs.
- U-C6 `init(for:)` with a class defined in the probe app: `=== Bundle.main` (documented;
  confirm). With `NSObject.self` and `NSString.self`: `bundleIdentifier` of the answer, and whether
  it is `=== Bundle.main`.
- U-C7 `Bundle.main === Bundle.main`; `Bundle(path: Bundle.main.bundlePath) === Bundle.main`.

### Paths of a temporary bundle

- U-L1 Layout detection: for a flat directory (only `Info.plist` at the top) and for one with
  `Contents/Info.plist` and `Contents/Resources`, record `resourcePath`, `executablePath`,
  `privateFrameworksPath`, `sharedFrameworksPath`, `sharedSupportPath`, `builtInPlugInsPath`
  relative to `bundlePath` (or `nil`), and which `Info.plist` `infoDictionary` reads.
- U-L2 `executablePath` when `CFBundleExecutable` names a file that exists, one that does not, and
  when the key is absent: the path or `nil`. Same for `path(forAuxiliaryExecutable:)` with an
  existing and a missing name.
- U-L3 For `Bundle.main`: each of the paths above as the suffix after `bundlePath`
  (`""` for the bundle itself, `"/Frameworks"`, `"/SharedFrameworks"`, `"/SharedSupport"`,
  `"/PlugIns"` or anything else, or `nil`), and whether each URL's `path` equals its path form.

### Information property list

- U-I1 The keys of `infoDictionary` (sorted) for: a plist with only `CFBundleIdentifier`; an
  empty plist dictionary; no `Info.plist`; a file that is not a property list; a binary plist with
  the same content as an XML one. Tells apart `nil`, empty, the file's keys alone, and the file's
  keys plus added ones (record the added keys' names and, for string values, whether each is the
  bundle path or a fixed string).
- U-I2 `bundleIdentifier` when `CFBundleIdentifier` is absent, is an empty string, or is a
  string of digits: `nil`, `""`, or a nonempty string. See “Ended the process” for a numeric
  property-list value.
- U-I3 Caching: read `infoDictionary`, rewrite `Info.plist` with another identifier, read again
  from the same object and from a new `init(path:)` of the same path.
- U-I4 `object(forInfoDictionaryKey:)` for a missing key (`nil` expected), and for a key that
  `en.lproj/InfoPlist.strings` (and another localization's) overrides: the localized or the plain
  value; `localizedInfoDictionary` in the same bundles: `nil`, the strings file's keys only, or
  merged with `Info.plist`.
- U-I5 The kind of value answered for plist strings, integers, reals, Booleans, dates, data,
  arrays and dictionaries (`type(of:)` name and value).

### Resource lookup

Each with a temporary bundle whose files are named in the probe:

- U-R1 Name with its extension and `nil` extension (`"a.txt"`, `nil`): found or `nil`. Extension
  with a leading dot (`"a"`, `".txt"`). Name with a slash (`"sub/a"`, `"txt"`).
- U-R2 Empty name `""` versus `nil` name with an extension.
- U-R3 Case: file `a.txt`, lookup `"A"`, `"txt"` and `"a"`, `"TXT"`: found or `nil`
  (the guide says case-sensitive; the oracle host's file system may not be).
- U-R4 `nil` name with two matching files: which one, recorded as its file name; and the order of
  the plural forms' results as answered.
- U-R5 Precedence: the same name at the top level and in `en.lproj`: which path; a file only in
  `fr.lproj` while `en.lproj` exists and the simulator prefers English: found or `nil`; a file only
  in `fr.lproj` with no other `.lproj`: found or `nil`; `Base.lproj` holding the file.
- U-R6 `urls(forResourcesWithExtension:subdirectory:)` when the subdirectory does not exist, and
  when it exists with no match: `nil` or `[]` in each case; same for the localized and class forms
  and for `paths(…)`.
- U-R7 `nil` extension: `path(forResource: nil, ofType: nil, inDirectory: "sub")` with
  `sub/x`, `sub/y.txt`, `sub/deep/z`: which file; `paths(forResourcesOfType: nil, inDirectory:
  "sub")`: whether `deep` itself, `deep/z`, and `y.txt` appear (recursion and "no extension"
  readings differ).
- U-R8 Subdirectory forms: `"sub"`, `"sub/"`, `"sub/deep"`, `"/sub"`, `"../outside"` (a file outside
  the bundle): found or `nil`.
- U-R9 A directory as the resource (`url(forResource: "sub", withExtension: nil)`): found (with or
  without a trailing slash in the URL) or `nil`. A symbolic link to a file as the resource.
- U-R10 Localization argument: `"fr"` with `fr.lproj` present and absent, `"Base"`, `"fr.lproj"`,
  `""`: which of the top-level and the localized file is answered.
- U-R11 Results' form: `url.isFileURL`, whether `url.path` equals the matching `path(…)` result,
  whether the prefix is the `bundlePath` spelling or a resolved one.
- U-R12 The class forms (`in:` / `inDirectory:`) give the same answers as the instance forms on the
  same directory, and answer `nil`/`[]` for a missing directory (documented; confirm).

### Localizations

- U-N1 `localizations` for a bundle with `en.lproj`, `fr.lproj`, `Base.lproj`, `pt-BR.lproj` and a
  `de.lproj` that is a file, not a directory: the array as answered; whether `Base` appears;
  whether `CFBundleLocalizations` in `Info.plist` adds entries; with no `.lproj` at all: `[]` or the
  development localization.
- U-N2 `developmentLocalization` with `CFBundleDevelopmentRegion` set to `"fr"`, set to `""`, and
  absent: `"fr"`, `""`, `nil`, or a default such as `"en"`.
- U-N3 `preferredLocalizations` of the bundles of U-N1 and of a bundle with only `fr.lproj` and
  `ja.lproj` under the oracle simulator's language settings.
- U-N4 `preferredLocalizations(from:forPreferences:)`: a table of `(available, preferences)` pairs
  whose answers tell exact matching, region fallback, script handling, case and separator
  normalization, and the no-match choice apart, for example: `(["en","fr","de"], ["fr"])`,
  `(["fr","fr-CA"], ["fr-CA"])`, `(["fr","fr-CA"], ["fr-FR"])`, `(["en","fr"], ["ja"])`,
  `(["fr","en"], ["ja"])`, `(["en","en-GB"], ["en-AU"])`, `(["zh-Hans","zh-Hant"], ["zh-TW"])`,
  `(["pt","pt-BR"], ["pt-PT"])`, `(["EN","fr"], ["en"])`, `(["en_GB","en"], ["en-GB"])`,
  `(["Base","fr"], ["en"])`, `([], ["en"])`, `(["en","fr"], [])`. The `nil` preferences case and
  `preferredLocalizations(from:)` with the same lists under the simulator's settings.
  The matching follows rules the probes are meant to reveal; if the answers show no rule across
  locales, the table of answers must be recorded whole.
