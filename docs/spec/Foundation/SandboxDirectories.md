<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/SandboxDirectories

Spec memo for the directory layout an iOS app sees in its sandbox (PROMPT.md §8 L2): the home
directory of the app (`NSHomeDirectory()`), the temporary directory (`NSTemporaryDirectory()`,
`FileManager.temporaryDirectory`, `URL.temporaryDirectory`), the search-path lookups
(`FileManager.urls(for:in:)`, `FileManager.url(for:in:appropriateFor:create:)`,
`URL.init(for:in:appropriateFor:create:)`, `NSSearchPathForDirectoriesInDomains(_:_:_:)`), the
static directory properties of `URL` (`documentsDirectory` and its siblings, `homeDirectory`,
`homeDirectory(forUser:)`, `currentDirectory()`), the app-group container
(`FileManager.containerURL(forSecurityApplicationGroupIdentifier:)`), and the user functions
around them (`NSHomeDirectoryForUser(_:)`, `NSUserName()`, `NSFullUserName()`,
`NSOpenStepRootDirectory()`).

Every statement under "Documented behavior" is an own-words summary of the cited page or of
Apple's official OSS; nothing is quoted. The U items describe the observations to make. The
answers below cite the public probes and their simulator goldens under
`conformance/goldens/Foundation/SandboxDirectories/`.

## Sources

Fetched 2026-12-14, one page at a time, more than one second apart, as the page data the
documentation site renders (`https://developer.apple.com/tutorials/data/documentation/<path>.json`
for the page `https://developer.apple.com/documentation/<path>`). The exact URL of each entry's
page is in `api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [Urls] | https://developer.apple.com/documentation/foundation/filemanager/urls(for:in:) |
| [Url] | https://developer.apple.com/documentation/foundation/filemanager/url(for:in:appropriatefor:create:) |
| [Tmp] | https://developer.apple.com/documentation/foundation/filemanager/temporarydirectory |
| [Group] | https://developer.apple.com/documentation/foundation/filemanager/containerurl(forsecurityapplicationgroupidentifier:) |
| [Home] | https://developer.apple.com/documentation/foundation/nshomedirectory() |
| [HomeFor] | https://developer.apple.com/documentation/foundation/nshomedirectoryforuser(_:) |
| [User] | https://developer.apple.com/documentation/foundation/nsusername(), …/foundation/nsfullusername() |
| [Root] | https://developer.apple.com/documentation/foundation/nsopensteprootdirectory() |
| [Search] | https://developer.apple.com/documentation/foundation/nssearchpathfordirectoriesindomains(_:_:_:) |
| [Docs] | https://developer.apple.com/documentation/foundation/url/documentsdirectory (with its topic group "Accessing common directories") |
| [Trash] | https://developer.apple.com/documentation/foundation/url/trashdirectory |
| [UInit] | https://developer.apple.com/documentation/foundation/url/init(for:in:appropriatefor:create:) |
| [UHome] | https://developer.apple.com/documentation/foundation/url/homedirectory, …/url/homedirectory(foruser:) |
| [FSPG] | File System Programming Guide, "File System Basics": https://developer.apple.com/library/archive/documentation/FileManagement/Conceptual/FileSystemProgrammingGuide/FileSystemOverview/FileSystemOverview.html |
| [OSS] | Apple's swift-foundation at the commit pinned in `toolchain/PINS.json`, vendored under `ThirdParty/swift-foundation`: `Sources/FoundationEssentials/URL/URL.swift` (the extension of `URL` under `!NO_FILESYSTEM`), `Sources/FoundationEssentials/FileManager/FileManager+Directories.swift`, `Sources/FoundationEssentials/FileManager/SearchPaths/FileManager+SearchPaths.swift` and `FileManager+DarwinSearchPaths.swift`, `Sources/FoundationEssentials/String/String+Path.swift` (`temporaryDirectoryPath`). Upstream: https://github.com/swiftlang/swift-foundation |

The `SearchPathDirectory` and `SearchPathDomainMask` types, their cases and raw values, belong to
`docs/spec/Foundation/FileManager.md` (source D-sig there); this memo uses them.

## Entries of the area

`api-docs/Foundation.json`, area `Foundation/SandboxDirectories`:

- moved here from `Foundation/FileManager` (their compile probes stay where they are):
  `FileManager.urls(for:in:)`, `FileManager.url(for:in:appropriateFor:create:)`,
  `FileManager.temporaryDirectory`,
  `FileManager.containerURL(forSecurityApplicationGroupIdentifier:)`;
- moved here from `Foundation/ValueClasses`: `NSTemporaryDirectory()`;
- added: `NSHomeDirectory()`, `NSHomeDirectoryForUser(_:)`, `NSUserName()`, `NSFullUserName()`,
  `NSOpenStepRootDirectory()`, `NSSearchPathForDirectoriesInDomains(_:_:_:)`,
  `URL.init(for:in:appropriateFor:create:)`, `URL.currentDirectory()`, `URL.homeDirectory`,
  `URL.homeDirectory(forUser:)`, and the fourteen static properties `URL.applicationDirectory`,
  `applicationSupportDirectory`, `cachesDirectory`, `desktopDirectory`, `documentsDirectory`,
  `downloadsDirectory`, `libraryDirectory`, `moviesDirectory`, `musicDirectory`,
  `picturesDirectory`, `sharedPublicDirectory`, `temporaryDirectory`, `trashDirectory`,
  `userDirectory`. Each added entry points to its own compile probe in this area.

The public globals and URL directory properties added by Nashi live in
`Sources/Foundation/FileManager/SandboxDirectories.swift`. The vendored URL
search-directory initializer is built on the target and delegates to FileManager. The shared path model lives in
`Sources/Foundation/ValueTypes/Essentials/SandboxPaths.swift`, so the vendored FileManager
and URL and the Foundation globals can all use it.

Left out: `FileManager.homeDirectoryForCurrentUser` and `FileManager.homeDirectory(forUser:)` stay
in `Foundation/FileManager`: their pages list macOS only, so no iOS app calls them.

## Documented behavior

### The container ([FSPG], [Home])

- D1. On iOS the home directory that `NSHomeDirectory()` answers is the app's sandbox directory
  ([Home]); on macOS it is the sandbox directory only for a sandboxed app.
- D2. The installer gives an app a bundle container, which holds the signed, read-only `.app`
  bundle, and a data container for the app's and the user's data; more containers (iCloud) can be
  asked for at run time ([FSPG]).
- D3. The data container's documented subdirectories ([FSPG]): `Documents/` (user content, may be
  shown through file sharing, backed up), `Documents/Inbox/` (files other apps hand over; the app
  may read and delete them but not create or change them), `Library/` (app files that are not
  user content; everything below it except `Caches/` is backed up), `Library/Application
  Support/`, `Library/Caches/` (regenerable, not backed up, may be purged), `Library/Preferences/`
  (managed through `UserDefaults`, not written directly), and `tmp/` (short-lived, may be purged
  while the app is not running, not backed up).
- D4. The guide does not say which of these directories exist when the app first starts; it says
  an app that needs `Application Support` should create it.

### Search paths ([Urls], [Url], [Search], [UInit])

- D5. `urls(for:in:)` answers the URLs of a well-known directory in every domain of the mask,
  ordered by the domain constants: the user domain's first, the system domain's last ([Urls]).
- D6. `NSSearchPathForDirectoriesInDomains` answers path strings in the order to search them; with
  `expandTilde` true a leading `~` is expanded as `expandingTildeInPath` does, with false it is
  kept ([Search]). The directories it names need not exist; the page recommends the `FileManager`
  URL forms instead.
- D7. `url(for:in:appropriateFor:create:)` takes exactly one domain; `allDomainsMask` is not
  allowed. If the domain holds more than one match, the first is answered. `appropriateFor` is
  read only when the directory is `itemReplacementDirectory` and the domain is `userDomainMask`,
  and then only its volume matters; otherwise it is ignored ([Url]).
- D8. With `create` true the directory is created if missing; for `itemReplacementDirectory` it
  is always created, whatever `create` says. The page's macOS example of that temporary directory
  lies below `/private/var/folders/…/T/TemporaryItems/`; the caller should remove it when done
  ([Url]).
- D9. A directory that makes no sense in the domain (the page's example: `desktopDirectory` with
  `networkDomainMask`) raises an exception ([Url]). In Swift an Objective-C exception ends the
  process; see U12.
- D10. `URL(for:in:appropriateFor:create:)` has the same parameters and rules as the
  `FileManager` method, with `appropriateFor` defaulting to `nil` and `create` to `false`
  ([UInit]); [OSS] `URL.swift` forwards it to `FileManager.default.url(for:in:appropriateFor:create:)`.

### The URL properties ([Docs], [Trash], [UHome], [OSS])

- D11. `URL.documentsDirectory` is the documents directory; on iOS it lies inside the app's
  sandbox, and it corresponds to the search path of `.documentDirectory` ([Docs]). The page of
  `trashDirectory` says the same of the trash: inside the sandbox on iOS ([Trash]); its page lists
  no tvOS or watchOS, and [OSS] marks it unavailable there.
- D12. [OSS] `URL.swift`, framework build: `cachesDirectory`, `libraryDirectory`,
  `documentsDirectory`, `desktopDirectory`, `applicationSupportDirectory`, `downloadsDirectory`,
  `moviesDirectory`, `musicDirectory`, `picturesDirectory`, `sharedPublicDirectory` and
  `trashDirectory` take the first result of the matching search-path directory in the user
  domain; `applicationDirectory` and `userDirectory` take the first result in the **local**
  domain. Each is either `urls(for:in:).first!` or element 0 of
  `NSSearchPathForDirectoriesInDomains(…, true)` as a directory URL, so an empty result ends the
  process (see U9).
- D13. `URL.homeDirectory` is the current user's home, like the shell's `~/` ([UHome]); in [OSS]
  the framework build on iOS makes it a directory URL of `NSHomeDirectory()`.
  `URL.homeDirectory(forUser:)` answers a named user's home or `nil` ([UHome]); in [OSS] on iOS it
  is a directory URL of `NSHomeDirectoryForUser(user)`, `nil` where that is `nil`.
- D14. `URL.temporaryDirectory` in [OSS] is either a directory URL of `NSTemporaryDirectory()` or
  `FileManager.default.temporaryDirectory`. `URL.currentDirectory()` in [OSS] is a directory URL of
  `FileManager.default.currentDirectoryPath`.
- D15. `FileManager.temporaryDirectory` is the current user's temporary directory ([Tmp]); in
  [OSS] it is a directory URL of the temporary path, which on Darwin is the per-user temporary
  directory the C library reports (`confstr(_CS_DARWIN_USER_TEMP_DIR)`), with a trailing slash.

### Search paths in Apple's OSS ([OSS])

These describe the code of swift-foundation's framework build; how much of it the iOS simulator
runs is not documented, so each is also an unspecified point below.

- D16. On Darwin the search paths come from the C library's `sysdir` enumeration of the directory
  and the mask, after the mask is cut to the four public domains (and private ones); every path
  has its `~` expanded when asked and becomes a directory URL. `urls(for:in:)` and
  `url(for:in:appropriateFor:create:)` expand the tilde.
- D17. `url(for:in:appropriateFor:create:)`: with `systemDomainMask` it searches a private
  partitioned system domain and takes the **last** result; otherwise the first. No result throws
  `CocoaError(.fileReadUnknown)`. With `create` it creates the directory with intermediate
  directories, mode `0o700` in the user domain. `itemReplacementDirectory` with a URL in the user
  domain and `trashDirectory` with a URL go to private helpers.
- D18. `containerURL(forSecurityApplicationGroupIdentifier:)` asks the container system to create
  or look up the group's path and answers it as a directory file URL, or `nil`.

### App groups ([Group])

- D19. The identifier must equal one of the app's application-group entitlement strings; on iOS
  such identifiers start with `group.`. On iOS the method answers `nil` for an invalid identifier.
  The location of the directory is not promised; the system creates it on first use with only
  `Library/Caches` inside, and removes it when the last app of the group is deleted.

### Users ([HomeFor], [User], [Root])

- D20. `NSHomeDirectoryForUser(_:)` answers the named user's home path (optional; the page does
  not say when it is `nil`). `NSUserName()` answers the logon name, `NSFullUserName()` the full
  name, `NSOpenStepRootDirectory()` the root directory of the system. None of the pages says what
  an iOS app gets.

## Recording rule

Every value of this area is a path on the host. A probe records nothing that depends on the Mac,
the simulator device or the install: no user name, no device or container UUID, no absolute path.
Let `H` be `NSHomeDirectory()` as the probe sees it. A path `p` is recorded as

- `"~H"` when `p == H`, `"~H/<rest>"` when `p` starts with `H + "/"` (the rest as is, with a
  trailing slash kept if `p` has one);
- preserve `~` and `~/...` for unexpanded search paths;
- use `OUT:<RUNTIME>/...` for paths rooted at
  `*.simruntime/Contents/Resources/RuntimeRoot`, keeping every component relative to that
  anchor and masking the host-specific runtime installation prefix;
- use `OUT:/...` for other absolute paths outside the home, retaining every component;
  `OUT:/` represents the root itself. Outside the home, UUID components are replaced by
  `<UUID>` and components matching the current user's name by `<USER>`.

A URL is recorded as `isFileURL`, `hasDirectoryPath`, its `path` by the rule above, and whether
`absoluteString` equals `"file://"` + the percent-encoded `path` + (`"/"` when `hasDirectoryPath`). The
recorder encodes the path from its UTF-8 bytes independently of Foundation’s URL and
character-set APIs. The simulator rerun refreshed the 82 affected goldens with the same
recorded values.
The spelling check encodes the absolute path's UTF-8 bytes with uppercase percent escapes except
for the ASCII path characters. It escapes semicolon as documented in [OSS]
`Sources/FoundationEssentials/URL/URLComponents.swift`; the path grammar is in
`Sources/FoundationEssentials/URL/URLParser.swift`.
The shape of `H` itself is recorded as its last four components with UUIDs replaced, and the count
of components replaced; the probe also records whether `H` starts with `/` and ends with `/`.
`url_home_parent` records the final three components of the parent with UUIDs masked.
This compares the observed `Containers/Data/Application` suffix independent of the simulator's
account and installation prefix.

The oracle runs every probe three times in one container (`oracle/OracleHost/README.md`); the
container keeps what an earlier run wrote. A probe that creates a directory therefore records
nothing that depends on whether it existed before, removes what it created when it can, and the
listing of the container (U3) names only directories no probe of this area creates.

## Oracle questions and recording

The home and the temporary directory
- U1. The shape of `H`: does it start with `/`, end without `/`, and are its last four components
  `Containers`, `Data`, `Application`, `<UUID>` (the replaced-UUID count 1)? Any other answer (a
  different parent chain, no UUID) is told apart by the recorded components.
- U2. `NSTemporaryDirectory()`: is it `"~H/tmp/"` (with the trailing slash), `"~H/tmp"`, or
  `OUT:…` (a per-user directory outside the container, as on macOS)?
  `FileManager.default.temporaryDirectory` and `URL.temporaryDirectory`: the URL record of each,
  and whether each `path` equals `NSTemporaryDirectory()` with or without its trailing slash.
- U3. Which of `Documents`, `Library`, `Library/Caches`, `Library/Preferences`, `tmp`,
  `SystemData` exist below `H` as directories when the probe runs (one boolean each, by
  `fileExists(atPath:isDirectory:)`)? `Library/Application Support` is not asked here (U8 may
  create it).
- U4. `URL.homeDirectory`: its URL record; is its `path` `"~H"`?
- U5. `NSHomeDirectoryForUser(nil)`, `NSHomeDirectoryForUser(NSUserName())`,
  `NSHomeDirectoryForUser("")`, `NSHomeDirectoryForUser("nashi-no-such-user")`: `nil` or the
  recorded path of each. `URL.homeDirectory(forUser:)` with the last three names: `nil` or its URL
  record.
- U6. `NSUserName()` and `NSFullUserName()`: is each empty, equal to `"mobile"`, equal to
  `"root"`? (Three booleans each; the value itself is never recorded, as it may be the Mac's user.)
  `NSOpenStepRootDirectory()`: is it `"/"`, else the recorded path?

The search paths
- U7. For every `SearchPathDirectory` case available on iOS (`applicationDirectory`,
  `demoApplicationDirectory`, `developerApplicationDirectory`, `adminApplicationDirectory`,
  `libraryDirectory`, `developerDirectory`, `userDirectory`, `documentationDirectory`,
  `documentDirectory`, `coreServiceDirectory`, `autosavedInformationDirectory`,
  `desktopDirectory`, `cachesDirectory`, `applicationSupportDirectory`, `downloadsDirectory`,
  `inputMethodsDirectory`, `moviesDirectory`, `musicDirectory`, `picturesDirectory`,
  `printerDescriptionDirectory`, `sharedPublicDirectory`, `preferencePanesDirectory`,
  `itemReplacementDirectory`, `allApplicationsDirectory`, `allLibrariesDirectory`,
  `trashDirectory`) and each mask `userDomainMask`, `localDomainMask`, `networkDomainMask`,
  `systemDomainMask`, `allDomainsMask` and `[]`: the list `urls(for:in:)` answers (count and the
  URL record of each, in order). No rule of the documentation generates this table — which
  directories the user domain holds below `H`, under which names, and which domains are empty —
  so it must be recorded whole: every directory with every mask, one probe per directory so that
  a missing case stays one failing line. The public partial-mask probes record the ordered
  results for application, library, all applications, all libraries, and developer directories
  with local plus system, user plus network, user plus system, network plus system,
  and the explicit union of the four public domain bits. These cases distinguish
  the system result lists selected with and without the local bit, and compare the
  explicit four-bit union with the separate `allDomainsMask` case. The public paired-domain
  probes add local plus network for every directory, and user plus system and user plus local
  for the remaining directories.
- U8. `NSSearchPathForDirectoriesInDomains` over the same table, with `expandTilde` true and
  false: the recorded strings. With false in the user domain, is the answer `"~/Documents"`, the
  expanded path, or something else? With true, does every answer equal the `path` of the
  matching `urls(for:in:)` element (one boolean per element)?
- U9. Each of the fourteen `URL` static properties: its URL record, and whether it equals
  `urls(for:in:)` of the directory and domain D12 names, element 0. `userDirectory` and
  `applicationDirectory` use the local domain; if U7 finds that list empty, the property may end
  the process (D12), so each property gets its own probe (see "Crashes").
- U10. `url(for:in:appropriateFor:create:)` with `create` false and `appropriateFor` nil, for
  every directory of U7 in `userDomainMask`, `localDomainMask` and `systemDomainMask`: the URL
  record, or the thrown error as `NSError` (domain, code, sorted keys of `userInfo`, with
  `NSFilePath` values recorded by the rule above). In the user domain, is the answer element 0 of
  U7's list? In the system domain, the first or the last (D17)? Which directories throw, and with
  domain `NSCocoaErrorDomain` code 256 (D17) or another? `URL(for:in:)` with the same inputs:
  the same answer (one boolean each, or the error record when they differ).
- U11. `url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create:
  true)`: the URL record, whether the directory exists afterwards, and its
  `posixPermissions` (0o700 by D17 for a newly created directory, or another). The probe
  preserves any pre-existing directory and its contents, and removes a directory it created. With
  `create: true` for `documentDirectory` and `cachesDirectory`: the same record as with `false`?
- U12. `itemReplacementDirectory` in `userDomainMask` with `appropriateFor` a file URL below
  `~H/tmp/` and below `~H/Documents/`, `create` false: the parent of each result, relative to
  the home or another anchor from the recording rule, with UUIDs masked and digits replaced
  by `#`. The generated leaf is omitted. Each call records directory existence and whether
  the filesystem number agrees with that of the reference's parent, or null when either
  number is unavailable. Only equality is recorded. Both directories remain alive until
  the probe compares their paths for distinctness, then it removes them. With
  `appropriateFor` nil: URL record or error record.
- U13. `url(for:in:appropriateFor:create:)` with `allDomainsMask`, with `[]`, and with
  `desktopDirectory` in `networkDomainMask`: an answer, a thrown error, or the end of the process
  (D7, D9). One probe per input (see "Crashes").

The app group
- U14. `containerURL(forSecurityApplicationGroupIdentifier:)` with `"group.com.example.nashi"`,
  with `""` and with `"com.example.nashi"` (no `group.` prefix), in the probe app, which has no
  application-group entitlement: `nil` (as D19 says for an invalid identifier), or a URL? For a URL:
  its record, the number of trailing components of `H` not shared with it, its components after
  the prefix it shares with `H` (UUIDs replaced), whether the directory exists, and whether
  `Library/Caches` exists in it. Whether a URL answers twice the same: one boolean.

Crashes
- The inputs of U9 (`userDirectory`, `applicationDirectory`) and of U13 may end the process on the
  simulator. Each is a probe of its own, so that a process end is the whole record of that probe
  and bounds nothing else. If the oracle's run ends the process, the memo will record only that the
  process ended, the precondition (the input) and the probe's name, and the probe is handled by
  the quarantine rules.

## Oracle answers

- U1. `home_shape` records an absolute home without a trailing slash and the suffix
  `Containers/Data/Application/<UUID>`. The whole path has **two** UUID components.
- U2. `temporary_string` records `~H/tmp/`. `manager_temporary` and `url_temporary`
  record directory file URLs with path `~H/tmp`.
- U3. `home_directories` finds all six directories. It leaves the initial state of
  `Library/Application Support` unspecified.
- U4. `url_home` records a directory file URL with path `~H`.
- U5. The `home_for_*` and `url_home_for_*` probes record the container home even for
  the unknown and empty names. The string form also returns home for nil.
- U6. `user_name` and `full_user_name` record empty strings. `openstep_root`
  records `/`.
- U7 and U8. The paired `urls_*` and `search_*` goldens give the full ordered table
  for the public directories, including the refreshed absolute outside paths. For example,
  `search_application` gives the system list rooted at `/Applications` and
  `/System/Cryptexes/App/System/Applications`, and its all-domain list includes the
  app and OS Cryptex paths in that order. User-domain results use a literal tilde when expansion is
  disabled. With expansion enabled the URL paths agree with the search strings.
  `search_allApplications`, `search_allLibraries` and `search_developer` show that
  the all-domains mask can select and order system results differently from the standalone
  system mask. With local and system selected together, `search_partial_application`,
  `search_partial_allApplications` and `search_partial_developer` record the
  shared paths once. `search_partial_allLibraries` records `/Developer` twice,
  and `search_partial_library` records the local library followed by the two
  system paths. With user and network selected together, all five partial-mask
  probes record the user paths followed by the network paths. The corresponding
  `urls_partial_*` probes agree with these ordered results. The five
  `search_system_combinations_*` probes, with matching `urls_system_combinations_*`
  probes, show that adding user or network alone to system preserves the standalone
  system list. With the explicit union of the four public bits, application and
  all-applications use their local-plus-system contribution, and developer omits
  the standalone system contribution. Library and all-libraries retain their
  standalone system contributions. The explicit union has its own records apart
  from `allDomainsMask`. The `search_paired_domains_*` and
  `urls_paired_domains_*` goldens give local plus network for all 26 directories,
  and user plus system and user plus local for the other 21 directories. Each
  recorded pair concatenates the two standalone lists in domain order. Together
  with the earlier system-combination goldens, this covers user plus system for
  every directory in U7. The paired-domain results for trash and item replacement
  are empty lists.
- U9. The `url_property_*` probes record directory URLs. In particular,
  `url_property_application` and `url_property_user` find nonempty local-domain
  results. The guarded trash lookup has no result, contrary to the iOS sandbox location
  described in D11. See “Ended the process”.
- U10. The `lookup_*` goldens record the single-directory lookup for each public
  directory in user, local and system domains. The initializer agrees. Missing paths
  give `NSCocoaErrorDomain` code 256 with empty user info. In the system domain,
  `lookup_allApplications` and `lookup_allLibraries` select neither endpoint of
  the corresponding URL arrays, consistent with the separate partitioned lookup in D17.
- U11. `create_applicationSupport` records mode 0700. `create_document` and
  `create_caches` record mode 0755 for the pre-existing directories and the same URLs
  as the non-creating lookups.
- U12. `lookup_itemReplacement` records code 256 when the reference is nil.
  `replacement_from_documents` and `replacement_from_temporary` record that two
  calls with `create: false` each create an existing directory directly below
  `~H/tmp`, on the reference volume, with different paths. The records do not
  specify the generated names or file permissions.
- U13. `lookup_document_allDomainsMask` returns the user document directory despite
  D7. `lookup_document_empty` and `lookup_desktop_networkDomainMask` throw code 256,
  with the latter contradicting the documented exception in D9.
- U14. `group_unentitled`, `group_empty`, and `group_no_prefix` all return nil
  on successive calls.

### Ended the process

The simulator exited when the probe read `URL.trashDirectory`, before the probe could
inspect the URL or derive its parent or child. This is a static getter on `URL.Type` with
no arguments. In the probe app, the user-domain trash lookup had no result, as recorded
by the oracle in `conformance/goldens/Foundation/SandboxDirectories/urls_trash.json`.
The precondition for reading this getter is a nonempty user-domain trash search result,
consistent with the first-element access in [OSS] (D12).

The public `url_trash_precondition` probe checks that lookup before reading the getter.
It also checks the nearest input with an available result, the caches directory in the
same domain. The public `url_property_caches` probe records the corresponding getter.

## Probe coverage

The public tables cover U7–U10. For partial masks, the public URL and string probes record
ordered results for the masks and directories listed in U7. The holdout exercises the same
search-path behavior across directory and mask inputs, initializer parity with a non-nil
reference for ordinary lookups, replacement-directory creation with a different reference parent, and unentitled app-group
lookup with different identifiers. Oracle feedback for this area is under
`conformance/goldens/_holdout/`.

`URL.currentDirectory()` is also checked after switching the process to known directories inside
the home and restoring its original working directory. The path mask preserves an unexpanded
leading tilde for U8 and replaces username components outside the home.

## Not probed

- Cross-volume replacement-directory behavior (U12) needs a reference on another
  mounted volume. A non-file reference such as an HTTPS URL needs a separate
  probe of the returned result, thrown error or process exit. Both routes are
  unimplemented on the target until observed.

- What `Documents/Inbox` holds and the rule that the app may not create files there (D3): it needs
  another app to hand over a file. Settled by: a document handed in by `open-url` or a share, which
  the probe host cannot make.
- Purging of `tmp/` and `Library/Caches/` and backup exclusion (D3): settled only by device
  storage pressure and a backup, which no probe makes.
- An app group the app is entitled to (D19): the probe app's signing has no group entitlement.
  Settled by: a probe app built with `com.apple.security.application-groups` naming
  `group.<id>`, recording U14's fields for that identifier.
- `trashDirectory` with a non-nil `appropriateFor` URL (D17) is unimplemented
  on the target for every domain and either `create` value. U7 and U10 record
  the plain lookups. A probe using a reference inside the sandbox can record
  the returned URL, error or process exit for the separate trash route.
- Directory values outside the U7 table are unimplemented for all masks,
  including the empty mask. An oracle probe of an unnamed
  `SearchPathDirectory(rawValue:)` can record the list or process exit, and the
  outcome of the single-result lookup if it returns. The inherited macOS-only
  `applicationScriptsDirectory` has no iOS record.
- Partial masks outside the U7 table are unimplemented. Examples include user
  plus local plus system for any directory and user plus local for the five
  directories in the earlier system-combination table. Probes of these pairs
  and triples should record the URL list and both string lists in order.
- For a supported partial mask, a single-result lookup selects the first
  enumerated path following D17. The partial-mask probes record enumeration.
  A single-result probe can compare the selected path and error with the
  enumeration for `allLibrariesDirectory` in local plus system and the
  explicit four-bit union, with `create: false`.
- Creation outside the data container is unimplemented pending an oracle record.
  A probe can request creation for a local- or system-domain path and record the
  error, resulting URL or process exit.

## Notes for the target

- The Foundation lookup APIs share the data container identified by the absolute
  `NASHI_DATA_CONTAINER` path when supplied. Foundation leaves this directory on
  disk after exit. Standalone processes without this setting use a disposable
  container below the platform temporary root.
- For a prebuilt Nashi executable, run `nashi install <app-id> <executable>`
  from its workspace. Installation creates a private data directory under the
  workspace's `.nashi/apps/` using the case-sensitive app ID. A repeat install
  of the same executable under that ID keeps the directory.
- `nashi run <app-id>` starts a new session and supplies the installed app's
  absolute data path as `NASHI_DATA_CONTAINER`. Repeat the command to start a
  fresh process with the same data. Use `--wait` to wait for process exit.
  `nashi fs path` reports the latest session's container. Use
  `nashi fs path --session <id>` for a particular session or
  `nashi fs path --app <app-id>` to inspect an installation before launch.
- The system and network path table uses the components and ordering in the
  refreshed `search_*`, `urls_*` and `lookup_*` goldens.
- Nashi has no application-group entitlements. All app-group lookup requests
  follow the unentitled behavior recorded in U14.

## Target conformance

With the paired-domain goldens, `make conform FILTER=Foundation/SandboxDirectories`
reported 251/251 public probes and 10/10 regression cases passing on the Nashi
target.

In a configured-container smoke check, the target passed `home_directories`
and `home_shape` in separate launches using the same `NASHI_DATA_CONTAINER`.
Files written to Documents and Library/Preferences between launches remained
readable after the second launch exited.

After the unrecorded-directory guard, the target again passed 251/251 public
probes and 10/10 regression cases. A target-only smoke check verified the
unimplemented diagnostic on all three lookup APIs for two unrecorded raw
values across nine masks. The three system-domain trash controls still
returned the recorded empty results or file-read error.
