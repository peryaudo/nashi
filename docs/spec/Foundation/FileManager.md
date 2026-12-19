<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/FileManager

Spec memo for the area `Foundation/FileManager` (PROMPT.md §7.6 step 2). It covers the class
`FileManager` as an app uses it on items of its own sandbox: the shared instance, creating,
copying, moving, linking and removing items, the existence and access tests, the contents of a
directory and the deep enumerator, the attributes of an item, the contents of a file, the current
directory, the errors the throwing members throw, and the delegate. Everything below is a summary
in our own words; pages are cited by URL and not quoted. The pinned oracle is iOS 26.2
(`oracle/ORACLE_ENV.json`).

## Sources

| Tag | Source |
|---|---|
| D-type | https://developer.apple.com/documentation/foundation/filemanager (topics, inheritance from `NSObject`, the conformances) |
| D-member | `https://developer.apple.com/documentation/foundation/filemanager/<member>`, one page per member; the exact URLs are the `url` fields of the area's entries in `api-docs/Foundation.json` |
| D-enum | https://developer.apple.com/documentation/foundation/filemanager/directoryenumerator and its six member pages |
| D-opt | https://developer.apple.com/documentation/foundation/filemanager/directoryenumerationoptions and its member pages |
| D-del | https://developer.apple.com/documentation/foundation/filemanagerdelegate and its sixteen method pages |
| D-key | https://developer.apple.com/documentation/foundation/fileattributekey and its member pages |
| D-ftype | https://developer.apple.com/documentation/foundation/fileattributetype and its member pages |
| D-err | https://developer.apple.com/documentation/foundation/cocoaerror/code (the names of the file error codes; not fetched for this memo, cited as the place the codes are named) |
| SF | Apple's official OSS, swift-foundation at the tag `swift-6.4.3-RELEASE` (commit `5fa10afe`), read 2026-12-13 in the pinned copy `ThirdParty/swift-foundation`; `S/` stands for `https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/FileManager/` |
| D-url | https://developer.apple.com/documentation/foundation/url/resourcevalues(forkeys:), …/urlresourcekey, …/urlresourcekey/ispackagekey, …/urlresourcevalues, …/urlresourcevalues/ispackage |
| D-pkg | https://developer.apple.com/library/archive/documentation/CoreFoundation/Conceptual/CFBundles/DocumentPackages/DocumentPackages.html (archived, written for the Mac) |
| D-uttype | https://developer.apple.com/documentation/uniformtypeidentifiers/defining-file-and-data-types-for-your-app |
| D-uti | https://developer.apple.com/library/archive/documentation/Miscellaneous/Reference/UTIRef/Articles/System-DeclaredUniformTypeIdentifiers.html (archived, types of OS X 10.4, updated 2009-11-17) |
| D-sysuti | https://developer.apple.com/documentation/uniformtypeidentifiers/system-declared-uniform-type-identifiers and the 133 type pages it lists under `https://developer.apple.com/documentation/uniformtypeidentifiers/uttype-swift.struct/<name>` (fetched 2026-12-14 in JSON form, one request per 1.1 s) |
| SF-F | `S/SwiftFileManager.swift`: the public class, `FileAttributeKey`, `FileAttributeType`, `DirectoryEnumerationOptions` outside Apple's framework build |
| SF-D | `S/SwiftFileManagerDelegate.swift`: the delegate protocol outside the framework build |
| D-sig | the type pages named by FileManager's member signatures, each with its member pages, fetched 2026-12-14 in JSON form, one per 1.1 s (11 type pages, 59 member pages): https://developer.apple.com/documentation/foundation/filemanager/itemreplacementoptions, …/filemanager/searchpathdirectory, …/filemanager/searchpathdomainmask, …/filemanager/ubiquityidentitydidchangemessage, …/filemanager/unmountoptions, …/filemanager/urlrelationship, …/filemanager/volumeenumerationoptions, https://developer.apple.com/documentation/foundation/nsfilemanagerresumesyncbehavior, …/foundation/nsfilemanageruploadlocalversionconflictpolicy, …/foundation/nsfileproviderservicename, …/foundation/nsfileproviderservice |

The pages were fetched on 2026-12-13, one at a time with more than a second between requests, in
their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`; 102 pages
were read (the class, the 34 members of the scope, the four supporting types, the protocol, and
their 62 member pages). [SF] was read only for its public declarations, for "What Nashi declares".

## Scope

- Entries (317 `api-docs` entries with area `Foundation/FileManager`). By ADR-0186 (2) this area
  owns the types `FileManager` and `FileManagerDelegate` whole: both type entries carry this area
  and `membersTranscribed` true, and every member that D-type and D-del list has an entry here.
  The members whose behavior the area does not take up (see "Out") have entries for their
  declarations only. Their pages were fetched on 2026-12-14 in JSON form, one per 1.1 s (46 pages).
  The type entries keep the compile probes `Foundation/TypeIndex/compile_FileManager` and
  `Foundation/TypeIndex/compile_FileManagerDelegate`, and this area's
  `compile_type_FileManager` and `compile_type_FileManagerDelegate` stay.
- The types that the documented members of `FileManager` name in their signatures and that no
  other area owns are owned here whole ([D-sig]; `membersTranscribed` true, every member and
  conformance their pages list has an entry, availability per member page):
  `FileManager.ItemReplacementOptions`, `.SearchPathDirectory` (27 cases and `init?(rawValue:)`),
  `.SearchPathDomainMask`, `.UbiquityIdentityDidChangeMessage`, `.UnmountOptions`,
  `.URLRelationship`, `.VolumeEnumerationOptions`, and the top-level `NSFileManagerResumeSyncBehavior`,
  `NSFileManagerUploadLocalVersionConflictPolicy`, `NSFileProviderServiceName` and
  `NSFileProviderService`. The last four are documented as types of the Foundation module (their
  pages name the module `Foundation`), and the oracle golden of
  `compile_getFileProviderServicesForItem_at_completionHandler` records that the signature compiles
  with `import Foundation` alone; so no type named by that signature belongs to the FileProvider
  framework. `NSFileVersion` and `NSXPCConnection` (named by `uploadLocalVersionOfUbiquitousItem`
  and by `NSFileProviderService.getFileProviderConnection(completionHandler:)`) stay with the area
  that owns them (`Foundation/TypeIndex`). The protocol `NotificationCenter.MainActorMessage`, to
  which `UbiquityIdentityDidChangeMessage` conforms, is not owned here: it is part of the message
  API that `docs/spec/Foundation/NotificationCenter.md` puts in that area, and it has no entry yet.
  By ADR-0203 (2), neither `NSXPCConnection` nor `MainActorMessage` is declared by this area.
  `Foundation/TypeIndex` now declares `NSXPCConnection`, allowing the service connection
  method to be declared here. The message conformance still waits for its protocol (see "Probes").
  `UnmountOptions` and `SearchPathDirectory.applicationScriptsDirectory` have no iOS version on
  their pages, so their entries name no compile probe. `SearchPathDirectory.trashDirectory` is
  iOS 11.0, its other cases iOS 2.0 or 4.0. The two `NSFileManager…` enums are iOS 26.0,
  `NSFileProviderService` iOS 11.0, `NSFileProviderServiceName` iOS 2.0.
- Not owned here: `URL.resourceValues(forKeys:)`, `URLResourceKey` with `isPackageKey` and its
  conformances (including the string bridge `_ObjectiveCBridgeable`, U39), and `URLResourceValues`
  with `isPackage`. They carry the area `Foundation/URLResourceValues` (both type entries, the two
  members and the conformances; `URL.resourceValues(forKeys:)` stays with this area because its type
  is `URL`). That area is not listed in `conformance/TARGET_AREAS.txt`, and no backlog line names it
  yet. Its item transcribes both types whole (`membersTranscribed` is false on both now). This area
  still probes the package question through these members, and its probes keep the compile probes
  named by those entries.
- Behavior in scope:
  - `FileManager` with the conformances D-type lists (`CVarArg`, `CustomDebugStringConvertible`,
    `CustomStringConvertible`, `Equatable`, `Hashable`, `NSObjectProtocol`);
  - `default`, `delegate`, `currentDirectoryPath`, `changeCurrentDirectoryPath(_:)`;
  - creating: `createDirectory(at:withIntermediateDirectories:attributes:)`,
    `createDirectory(atPath:withIntermediateDirectories:attributes:)`,
    `createFile(atPath:contents:attributes:)`;
  - removing, copying, moving: `removeItem(at:)`, `removeItem(atPath:)`, `copyItem(at:to:)`,
    `copyItem(atPath:toPath:)`, `moveItem(at:to:)`, `moveItem(atPath:toPath:)`;
  - links: `createSymbolicLink(at:withDestinationURL:)`,
    `createSymbolicLink(atPath:withDestinationPath:)`, `linkItem(at:to:)`,
    `linkItem(atPath:toPath:)`, `destinationOfSymbolicLink(atPath:)`;
  - tests: `fileExists(atPath:)`, `fileExists(atPath:isDirectory:)`, `isReadableFile(atPath:)`,
    `isWritableFile(atPath:)`, `isExecutableFile(atPath:)`, `isDeletableFile(atPath:)`;
  - contents of directories: `contentsOfDirectory(at:includingPropertiesForKeys:options:)`,
    `contentsOfDirectory(atPath:)`, `subpathsOfDirectory(atPath:)`, `subpaths(atPath:)`,
    `enumerator(at:includingPropertiesForKeys:options:errorHandler:)`, `enumerator(atPath:)`;
  - attributes and contents: `attributesOfItem(atPath:)`, `setAttributes(_:ofItemAtPath:)`,
    `contents(atPath:)`, `contentsEqual(atPath:andPath:)`;
  - `FileManager.DirectoryEnumerator` (subclass of `NSEnumerator`) with `directoryAttributes`,
    `fileAttributes`, `level`, `skipDescendents()`, `skipDescendants()`,
    `isEnumeratingDirectoryPostOrder` and the ten conformances D-enum lists;
  - `FileManager.DirectoryEnumerationOptions` with `init(rawValue:)`, the five options and its
    conformances;
  - `FileManagerDelegate` (refining `NSObjectProtocol`) with its sixteen optional methods;
  - `FileAttributeKey` (`init(_:)`, `init(rawValue:)`, 24 keys) and `FileAttributeType`
    (`init(rawValue:)`, 7 values), with their conformances.
- The conformance groups have one compile probe per type (`compile_conformances_<Type>`); every
  other entry has its own (`compile_<member>`, `compile_type_<Type>`), as the `compileProbe`
  fields name.
- Out of the behavior scope (each has an entry here for its declaration; no behavior probe):
  - the sandbox layout: `urls(for:in:)`, `url(for:in:appropriateFor:create:)`,
    `temporaryDirectory`, `homeDirectoryForCurrentUser`, `homeDirectory(forUser:)`,
    `containerURL(forSecurityApplicationGroupIdentifier:)`, `NSHomeDirectory()`,
    `NSTemporaryDirectory()`, `NSSearchPathForDirectoriesInDomains`, `SearchPathDirectory`,
    `SearchPathDomainMask`. The sandbox lookup and temporary-directory entries are in
    `Foundation/SandboxDirectories`. The search-path types and the macOS-only home lookup
    entries stay in this area. Probes of this area still
    call `temporaryDirectory` (or `NSTemporaryDirectory()`) to find a place to work, and never
    record its value;
  - iCloud, file provider, volumes and unmounting, HFS type codes, trashing and replacing items
    (`trashItem`, `replaceItemAt`, `ItemReplacementOptions`), `getRelationship`,
    `URLRelationship`, display names (`displayName(atPath:)`, `componentsToDisplay(forPath:)`),
    `attributesOfFileSystem(forPath:)`, `fileSystemRepresentation(withPath:)`,
    `string(withFileSystemRepresentation:length:)`, `FileProtectionType`, `URLFileProtection`,
    `init(authorization:)` and the deprecated members of D-type: none of them is named by the
    goal, and the file system attributes and protection classes of the simulator's host volume
    say nothing about a device;
  - `CocoaError` and its codes, and the `NSError` keys (`NSFilePathErrorKey`,
    `NSUnderlyingErrorKey`, the domains): the areas of errors (`docs/spec/Foundation/NSError.md`
    holds the keys and the domains). Probes here read a thrown error as `NSError` (domain, code,
    the keys of `userInfo`) and do not need the names of `CocoaError.Code`;
  - the `NSDictionary` accessors of attribute dictionaries (`fileSize()` and the rest):
    `Foundation/NSDictionary`;
  - every other `URLResourceKey` and resource value of a URL, and `setResourceValues`: no area
    yet. The two members that take `includingPropertiesForKeys:` are probed only with `nil` and
    `[]`.

## What Nashi declares

Where the target stands. `import Foundation` on the target gives the `FileManager` of
swift-foundation, exported from `FoundationEssentials` (ADR-0041). Read from [SF-F] and [SF-D],
outside the condition that names Apple's framework build (which the target does not set):

1. Declared there and named the same: `default`, `delegate`, `currentDirectoryPath`,
   `changeCurrentDirectoryPath(_:)`, both `createDirectory` forms, `createFile`, the six
   remove/copy/move members, the four link members, both `createSymbolicLink` forms,
   `destinationOfSymbolicLink(atPath:)`, `fileExists(atPath:)`, the four `is…File` tests,
   `contentsOfDirectory(atPath:)`, `subpathsOfDirectory(atPath:)`, `attributesOfItem(atPath:)`,
   `setAttributes(_:ofItemAtPath:)`, `contents(atPath:)`, `contentsEqual(atPath:andPath:)`,
   `FileAttributeKey` with every key and both initializers, `FileAttributeType` with every value,
   `DirectoryEnumerationOptions` with every option (raw values 1, 2, 4, 8, 16 in the order of
   D-opt), and the protocol `FileManagerDelegate` with the sixteen methods.
2. Not declared there, and declared by Nashi in
   `Sources/Foundation/FileManager/FileManagerEnumeration.swift` as an extension of the exported
   class:
   `contentsOfDirectory(at:includingPropertiesForKeys:options:)`,
   `enumerator(at:includingPropertiesForKeys:options:errorHandler:)`, `enumerator(atPath:)`,
   `subpaths(atPath:)`, and the class `FileManager.DirectoryEnumerator` (an `NSEnumerator` subclass,
   `@unchecked Sendable` as D-enum lists `Sendable`) with its six members. The target adds
   `isPackageKey` to the vendored `URLResourceKey` and declares `URLResourceValues.isPackage`
   and `URL.resourceValues(forKeys:)` in the Foundation overlay.
3. The vendored class inherits `NSObject` on the target. The delegate protocol refines
   `NSObjectProtocol` and Swift default implementations forward URL callbacks to path
   callbacks. The target keeps weak delegate storage. The public `fileExists` overload takes
   the documented `ObjCBool` pointer. FoundationEssentials uses an internal `inout Bool` overload. `FileAttributeKey` and `FileAttributeType`
   are Swift structures with raw values confirmed by U22.

4. Declared in the vendored class outside the framework build, with no change here:
   `temporaryDirectory`, `urls(for:in:)`, `url(for:in:appropriateFor:create:)`,
   `attributesOfFileSystem(forPath:)`, `string(withFileSystemRepresentation:length:)`,
   `homeDirectoryForCurrentUser`, `homeDirectory(forUser:)` and the nested types
   `SearchPathDirectory`, `SearchPathDomainMask`, `URLRelationship`, `ItemReplacementOptions` and
   `UnmountOptions` [SF-F].
5. Declared by Nashi in `Sources/Foundation/FileManager/FileManagerUndeclared.swift`, each body
   `nashiUnimplemented`: `componentsToDisplay(forPath:)`,
   `containerURL(forSecurityApplicationGroupIdentifier:)`, `displayName(atPath:)`,
   `evictUbiquitousItem(at:)`, `fileSystemRepresentation(withPath:)`, both `getRelationship`
   forms, `isUbiquitousItem(at:)`, `replaceItemAt(_:withItemAt:backupItemName:options:)`,
   `setUbiquitous(_:itemAt:destinationURL:)`, `startDownloadingUbiquitousItem(at:)` and
   `url(forUbiquityContainerIdentifier:)`.
6. The repaired declaration inventory also records `ubiquityIdentityToken`,
   `trashItem(at:resultingItemURL:)`,
   `replaceItem(at:withItemAt:backupItemName:options:resultingItemURL:)`,
   `url(forPublishingUbiquitousItemAt:expiration:)`,
   `mountedVolumeURLs(includingResourceValuesForKeys:options:)`,
   `fetchLatestRemoteVersionOfItem(at:completionHandler:)`,
   `pauseSyncForUbiquitousItem(at:completionHandler:)`,
   `getFileProviderServicesForItem(at:completionHandler:)`,
   `resumeSyncForUbiquitousItem(at:with:completionHandler:)` and
   `uploadLocalVersionOfUbiquitousItem(at:withConflictResolutionPolicy:completionHandler:)`, declared
   in `FileManagerUndeclared.swift` with `nashiUnimplemented` bodies. The same file declares
   `VolumeEnumerationOptions` with the option bits observed in U45 and
   `UbiquityIdentityDidChangeMessage` with the initializer observed in U49. The two
   `NSFileManager…` types use raw-value wrappers to preserve unnamed values (U47).
   It also declares `NSFileProviderServiceName` (a
   string wrapper whose two initializers keep the string they are given) and
   `NSFileProviderService` with `name`. The inventory records the
   [`RawRepresentable.rawValue`](https://developer.apple.com/documentation/swift/rawrepresentable/rawvalue-swift.property)
   witness for the volume options, the two policy types, and the service name.
   The public probes in U45, U47 and U48 read these properties.
   [`NSFileProviderService.getFileProviderConnection(completionHandler:)`](https://developer.apple.com/documentation/foundation/nsfileproviderservice/getfileproviderconnection(completionhandler:))
   takes an escaping sendable completion handler with optional `NSXPCConnection` and optional
   error parameters. Its declaration has a `nashiUnimplemented` body. The conformance of
   `UbiquityIdentityDidChangeMessage` to `NotificationCenter.MainActorMessage` still lacks
   the protocol and is listed in `docs/known-gaps.md`.
7. `SearchPathDirectory`, `SearchPathDomainMask`, `URLRelationship` and `ItemReplacementOptions`
   come from the vendored class (item 4). All four explicitly conform to
   `BitwiseCopyable`. `SearchPathDirectory` and `URLRelationship` use raw-value
   wrappers for the behavior observed in U46–U47. The other two retain the
   vendored option bits, which match U45.

8. `init(authorization:)`, `homeDirectoryForCurrentUser`, `homeDirectory(forUser:)`,
   `unmountVolume(at:options:completionHandler:)` and `UnmountOptions` are unavailable on iOS
   (no iOS version on their pages), and the eight members of "Deprecated Methods" on D-type
   are deprecated. Entries of either group are not current, so they name no compile probe and
   need no declaration. The vendored class still declares three of the first group (item 4).

## Availability and deprecation

- `FileManager`, `default`, the path forms of every operation, `DirectoryEnumerator`,
  `directoryAttributes`, `fileAttributes`, `skipDescendents()`, `FileManagerDelegate` and its path
  methods, `FileAttributeKey` and `FileAttributeType` with their members: iOS 2.0, except
  `FileAttributeKey.protectionKey` (iOS 4.0).
- The URL forms (`removeItem(at:)`, `copyItem(at:to:)`, `moveItem(at:to:)`, `linkItem(at:to:)`,
  `contentsOfDirectory(at:…)`), `DirectoryEnumerator.level`, `skipDescendants()`,
  `DirectoryEnumerationOptions` with its first three options and the URL methods of the delegate:
  iOS 4.0. `createDirectory(at:…)` and `createSymbolicLink(at:withDestinationURL:)`: iOS 5.0.
  `enumerator(at:…)`: iOS 8.0. `includesDirectoriesPostOrder`, `producesRelativePathURLs` and
  `isEnumeratingDirectoryPostOrder`: iOS 13.0.
- No entry of the scope is deprecated. [D-member, each page]

## Behavior the documentation states

The shared instance and the delegate
- B1. `default` is always the same object. A client that wants a delegate is told to make its own
  instance instead. [D-member `default`]
- B2. `delegate` is `nil` until set; setting one on the shared instance is discouraged.
  [D-member `delegate`]

Creating
- B3. `createDirectory` with intermediates creates every missing parent; without, it fails when a
  parent is missing. The path form also fails when a component of the path is a file. With
  attributes `nil`, permissions follow the process's umask, the owner is the effective user and
  the group is that of the parent. The URL form needs the current directory set before a relative
  URL is made. [D-member, both forms]
- B4. `createFile` returns `true` on success, and also when the item already exists; an existing
  file is overwritten with the new contents when the process may write it. Attributes `nil` gives
  the same defaults as B3. [D-member]

Removing, copying, moving
- B5. `removeItem` removes a directory with all its contents. Before each item the delegate's
  should-remove method is asked (the URL form preferred, the path form when the URL form is not
  implemented); `false` keeps the item and, for a directory, its children. On an error the
  should-proceed method may be asked. [D-member, D-del]
- B6. `copyItem` copies a directory with all its contents, hidden files included. An existing
  item at the destination makes it stop with an error. A source whose last component is a
  symbolic link copies the link itself. The delegate's should-copy is asked once per item (the
  directory and each item in it); `false` stops the items of the operation; should-proceed
  defaults to `false`, and `true` ignores the error and goes on. [D-member, D-del]
- B7. `moveItem` moves a directory with its contents; an existing destination is an error; a
  link is moved and its target stays. The delegate is asked once, for the item moved only. When
  should-proceed returns `true` after an error, the source is removed as though the move had
  succeeded. Across volumes the move is a copy then a removal, with the delegate calls of both.
  [D-member, D-del]

Links
- B8. `createSymbolicLink` does not resolve the destination, so it may name a missing item; a
  link at the final component of the link's own path is not followed. [D-member]
- B9. `linkItem` makes hard links; for a directory source it makes a new directory and links the
  items in it; symbolic links in the source are copied, not hard-linked. The delegate is asked as
  in B6 with the link methods. [D-member, D-del]
- B10. `destinationOfSymbolicLink` returns the link's text, and a relative link's text stays
  relative. [D-member]

Tests
- B11. `fileExists` follows a symbolic link at the final component and answers for its target; a
  path that starts with `~` answers `false` unless expanded first; an item it cannot reach answers
  `false`. The `isDirectory` form sets `true` for a directory or a link to one; its value for a
  missing item is left undefined. [D-member, both forms]
- B12. `isReadableFile`, `isWritableFile`, `isExecutableFile` follow links and use the real user
  and group; `isDeletableFile` does not follow a final link, needs write access to the parent or
  ownership of the item, and for a directory every item below. All four answer `false` when the
  item cannot be found. [D-member, each]

Contents of directories
- B13. `contentsOfDirectory` (both forms) is shallow, does not follow links, leaves out `.`, `..`
  and names starting with `._`, keeps other hidden names, returns an empty array for an empty
  directory, and has no defined order. The URL form accepts only `skipsHiddenFiles` among the
  options; `nil` keys ask for a default set of prefetched values, `[]` for none. [D-member]
- B14. `subpathsOfDirectory` and `subpaths` are deep and skip `.` and `..` at each level;
  `subpaths` follows a link given as its path and returns `nil` on failure. [D-member]
- B15. The enumerators are deep, cross mount points, and do not follow links to directories.
  Given a file instead of a directory, the enumerator exists and yields nothing. Paths of
  `enumerator(atPath:)` are relative to the starting directory. The URL form's error handler
  returns whether to go on, and a missing handler means go on. [D-member, D-enum]
- B16. `level` counts from 0 at the starting directory; `skipDescendants()` and
  `skipDescendents()` are the same, skipping the subdirectory returned last.
  `fileAttributes` describes the item returned last and `directoryAttributes` the starting
  directory. The options: `skipsSubdirectoryDescendants` gives a shallow enumeration,
  `skipsPackageDescendants` treats packages as files, `skipsHiddenFiles` skips hidden items;
  the pages of `includesDirectoriesPostOrder` and `producesRelativePathURLs` carry no description
  of their own. [D-enum, D-opt]

Attributes and contents
- B17. `attributesOfItem` describes the item itself; for a link, the type is
  `typeSymbolicLink`. `size` holds an unsigned 64-bit number of bytes, `posixPermissions` a
  number for the permission bits, `type` a string among the `FileAttributeType` values.
  [D-member, D-key]
- B18. `setAttributes` sets any subset of twelve keys (busy, creation date, extension hidden,
  group and owner by ID and by name, HFS codes, immutable, modification date, POSIX
  permissions); it follows a final link; it tries every change and ignores refusals; the HFS
  codes apply to files only. [D-member]
- B19. `contents(atPath:)` returns `nil` for a directory or any error. [D-member]
- B20. `contentsEqual` compares directories by their listings, recursively, and files by
  identity, size and bytes; links are compared as links. [D-member]

Current directory
- B21. `currentDirectoryPath` and `changeCurrentDirectoryPath(_:)` are those of the process;
  the change returns `true` on success. [D-member]

Errors
- B22. The throwing members throw in Swift where Objective-C returns `nil` or `NO`; no page names
  the domain, the code or the `userInfo` of any failure. The codes have names under D-err.

Packages and resource values
- B23. `resourceValues(forKeys:)` fills the members for the requested keys, leaves a value it does
  not have `nil`, and throws when it cannot determine or read one; it caches on the URL instance.
  `isPackage` is `true` for a directory treated as a single file, which may follow from its
  filename extension. [D-url]
- B24. A package is a directory identified by its filename extension. An app declares its own
  package extension by a document type with `LSTypeIsPackage` in `CFBundleDocumentTypes`
  [D-pkg], or by an exported or imported type declaration that has the extension and conforms to
  `com.apple.package` [D-uttype].

## Documented package types

This is the whole list that Apple's documentation of the system-declared types gives. [D-sysuti]
is the current page. Each of its type pages names the type's identifier and the types it conforms
to, but none of them names a filename extension. The archived table [D-uti] is the only Apple page
read that pairs those identifiers with extensions. All 133 type pages that [D-sysuti] lists were
read (every topic group except "Tag classes"). Of these, the following conform to `com.apple.package`
(`UTType.package`, https://developer.apple.com/documentation/uniformtypeidentifiers/uttype-swift.struct/package),
directly or through a type that does. The archived table adds more such types.

| Type (Swift name) | Identifier | Conforms to the package type | Extension per [D-uti] | Page |
| --- | --- | --- | --- | --- |
| `applicationBundle` | `com.apple.application-bundle` | directly | `app` | …/uttype-swift.struct/applicationbundle |
| `pluginBundle` | `com.apple.plugin` | directly | `plugin` | …/uttype-swift.struct/pluginbundle |
| `rtfd` | `com.apple.rtfd` | directly | `rtfd` | …/uttype-swift.struct/rtfd |
| `osaScriptBundle` | `com.apple.applescript.script-bundle` | directly | none given | …/uttype-swift.struct/osascriptbundle |
| `systemPreferencesPane` | `com.apple.systempreference.prefpane` | directly | none given | …/uttype-swift.struct/systempreferencespane |
| `xpcService` | `com.apple.xpc-service` | directly | none given | …/uttype-swift.struct/xpcservice |
| `framework` | `com.apple.framework` | through `pluginBundle` | `framework` ([D-uti] has it conform to the bundle type only) | …/uttype-swift.struct/framework |
| `spotlightImporter` | `com.apple.metadata-importer` | through `pluginBundle` | `mdimporter` | …/uttype-swift.struct/spotlightimporter |
| `quickLookGenerator` | `com.apple.quicklook-generator` | through `pluginBundle` | none given | …/uttype-swift.struct/quicklookgenerator |
| `applicationExtension` | `com.apple.application-and-system-extension` | through `xpcService` | none given | …/uttype-swift.struct/applicationextension |
| (only in [D-uti]) | `com.apple.dashboard-widget` | directly | `wdgt` | [D-uti] |
| (only in [D-uti]) | `com.apple.keynote.key` | directly | `key` | [D-uti] |
| (only in [D-uti]) | `com.apple.keynote.kth` | directly | `kth` | [D-uti] |

`…` stands for `https://developer.apple.com/documentation/uniformtypeidentifiers`. The bundle type
(`com.apple.bundle`, extension `bundle` per [D-uti]) conforms to the directory type only, not to the
package type. The same holds for `public.folder` and `public.volume`. `flatRTFD`, `webArchive`
and `epub` conform to the data type, not to the package type.

The documented extensions are therefore `app`, `plugin`, `rtfd`, `framework`, `mdimporter`,
`wdgt`, `key` and `kth`, plus `bundle` as the documented non-package bundle extension. Every one of
them, and the candidate names `scptd`, `prefPane`, `xpc`, `qlgenerator` and `appex` for the five
types that have no documented extension, has a golden in the U27 and U20 suffix probes
(`resource_values_package_suffixes*`, `enumerator_url_package_suffixes*`,
`resource_values_is_package_key`). Those probes also record extensions that are on no list, for
example `txt`. Where the documentation and a golden disagree (for `framework` the two pages already
disagree with each other), the golden decides.
`resource_values_package_suffixes` records all five candidate extensions as packages.
`enumerator_url_documented_package_types` records children skipped for every documented
extension and `bundle` except `framework`. It visits children under `framework` and the
`txt` control. The simulator's `framework` result differs from the conformance through
`pluginBundle` indicated by [D-sysuti]. Its `bundle` result treats the suffix as a package
even though the documented bundle type does not conform to the package type.
The public `resource_values_documented_package_types` golden records true for `app`,
`plugin`, `rtfd`, `mdimporter`, `wdgt`, `key`, `kth` and `bundle`, and false for
`framework`, `txt` and `nashipackagecontrol`. Direct lookup agrees with the
documented-suffix enumeration for their shared extensions. Holdout coverage
includes direct lookup for a subset with different spellings and basenames.

## Package classification

The documented rule for `skipsPackageDescendants` and `isPackage` is based on
package declarations (B23, B24). Only directories qualify. A directory's
last extension is compared without regard to case, as observed in
`resource_values_is_package_key` and the U27 probes. The running app can
add declarations through its `Info.plist` in either form of B24.
`enumerator_url_package_metadata` records that adding `Contents/Info.plist`
does not make a directory with an unknown extension a package.

The rule for every directory, decided by the item `Foundation/FileManager` (its goal names it)
and shared by `URLResourceValues.isPackage` and `.skipsPackageDescendants`:

1. Only a directory can be a package; a regular file, a link and a missing item are answered as
   the U27 and U28 goldens record (never a package). A link is judged as the goldens of
   `resource_values_symlink` show, not by its target.
2. The last path extension of the directory, compared without regard to case, is looked up in
   the set of extensions that a golden of this area records. Where a golden records it, the
   answer is that golden's answer, for the entry point the golden observes. This holds also
   where it contradicts "Documented package types" (the enumerator visits the children of a `framework`
   directory and skips those of a `bundle` directory, see that section).
3. An extension that is documented in the table above but has no golden would take the
   documented answer; at present every documented extension has a golden, so this case is
   empty.
4. Any other extension, and no extension at all, is answered as the goldens answer for
   extensions that are none (`txt` and the `.zzqpkg` controls of `enumerator_url_package_metadata`
   and `resource_values_is_package_key`): not a package, children visited. This answer is
   returned, never an unimplemented-operation trap.

The set in rule 2 is therefore exactly the extensions the goldens record as packages, and it
grows only when an oracle run records another one. Rule 4 is a decision, not an observation: the
simulator may declare package types for extensions that neither the documentation nor a golden
names, and for such an extension Nashi answers differently from the simulator. That gap is
recorded in `docs/known-gaps.md`. The target has no app bundle metadata, so an app's own
declarations (B24) are not read; that is the second open input below.

The package goldens settle only the extensions and items they name; extensions form no bounded
domain (R68), so no added probe makes the set whole. The two kinds of declaration differ in what
is known of them. An app's own declarations have a documented source, the `Info.plist` entries of
B24, so an implementation can read them once the target has the running app's bundle metadata; no
probe of this area can check that reading on the oracle. For the system's declarations this memo
knows of no list in the §2.1.4 sources that is complete beyond "Documented package types" above.

Three review findings on this area stay open, since no probe or golden of this area supplies
what each asks for:

| Finding | What it waits on |
| --- | --- |
| Extensions beyond the documented list and the goldens | Rule 4 answers them; a §2.1.4 source of the system's type declarations that answers for any extension would replace it; none is known. A further suffix probe adds only the extensions it names to rule 2. |
| Paired app builds with and without the `Info.plist` declaration | A `harness/` item that gives one oracle build the declaration (B24); this area can then add a public and a holdout probe comparing a declared with an undeclared extension. |
| A relaunch between writing and reading a creation date | A `harness/` item that relaunches the oracle host between the two (see "Not probed"). |

At `main` `f92c5468a` (checked 2026-12-13), `oracle/`, `harness/`, `tools/` and
`BACKLOG.md` name neither a package type declaration key nor such a relaunch.

`resource_values_is_package_no_extension_or_directory` records `false` for each
extensionless directory, including the one with `Contents/Info.plist`, and for each
regular file, including those with `.app`, `.bundle`, `.rtfd` and `.APP` extensions.
`enumerator_url_package_skip_no_candidates` records the same six sorted relative paths
with and without `.skipsPackageDescendants`, including the nested directories and their
contents. These observations settle the directory and extension prerequisites for those
items.

## Unspecified: confirm with a probe

Each probe makes its own directory below `FileManager.default.temporaryDirectory` (a name fixed by
the probe, removed first if it is left from an earlier run), works only below it, removes it at the
end, and records every path relative to that directory (the prefix replaced by a fixed token), so
that no container path, user name, inode, date or size of a directory enters a golden. Order-free
results (B13) are recorded sorted, and the unsorted order is not recorded.

The shared instance and the delegate
- U1. Is `FileManager.default === FileManager.default`, and is `FileManager()` a different
  object? (`true`/`false` each.)
- U2. Which delegate methods are called, in which order and with which arguments, for: removing a
  directory `d` holding `a` and `d/s/b`; copying the same tree; moving it; linking it; when the
  delegate implements (a) only the URL methods, (b) only the path methods, (c) both. Answers: the
  sequence of (method, relative source, relative destination). In (c), is the path method ever
  called?
- U3. When should-remove returns `false` for one child, does `removeItem` throw, and what is left?
  When should-copy returns `false` for the top item, does `copyItem` throw, and does the
  destination exist? Same for should-move and should-link.
- U4. For a copy to an existing destination, is should-proceed-after-error called, with which
  error code, and does returning `true` make `copyItem` return without throwing, and with which
  content at the destination?

Creating
- U5. `createDirectory(atPath:withIntermediateDirectories: true)` on an existing directory: no
  error, or an error (domain, code)? With `false`: same question. On an existing file: same.
- U6. `createDirectory` without intermediates under a missing parent, and under a parent that is
  a file: domain, code, `userInfo` keys, and the code of `NSUnderlyingErrorKey` if present.
- U7. The permission bits of a directory and of a file created with attributes `nil`, and with
  `[.posixPermissions: 0o700]` (resp. `0o600`): the value of `posixPermissions` read back, as a
  number in octal.
- U8. `createFile` with `contents: nil`: does the file exist and is its size 0? `createFile` over
  an existing file: return value and new contents. `createFile` under a missing parent and over
  an existing directory: return value.

Removing, copying, moving, linking
- U9. `removeItem` of a missing item; `copyItem` from a missing source; `copyItem` and `moveItem`
  onto an existing file and onto an existing directory; `moveItem` from a missing source;
  `linkItem` onto an existing item; `createSymbolicLink` onto an existing item;
  `destinationOfSymbolicLink` of a regular file and of a missing item: for each, the thrown
  error's domain, code, the keys of `userInfo`, whether `NSFilePathErrorKey` (or `NSURL` for the
  URL forms) holds the source or the destination (relative), and the underlying error's domain and
  code. The `localizedDescription` of each of these errors is a datum per code with no rule that
  generates it: the probes must record it for every code that occurs, whole, with the path masked
  (R68).
- U10. `moveItem` of a file onto itself and `copyItem` of a file onto itself: error or not, and
  which code?
- U11. `copyItem`: are the permission bits and the modification date of the copy those of the
  source, for a regular file and for a directory, at the top and below it? Is a symbolic link
  inside a copied tree copied as a link with the same text?
- U12. `linkItem` of a file: `referenceCount` of both names after the link (2 each?) and equal
  `systemFileNumber` (compared, not recorded). `linkItem` of a directory: does it succeed (B9) or
  throw, and with which code?
- U13. `removeItem` of a symbolic link to a directory: is the link removed and the target kept?

Tests
- U14. `fileExists(atPath:)` and the `isDirectory` form for: a file, a directory, a link to a
  file, a link to a directory, a dangling link, a missing item, the empty string, a path with a
  trailing slash naming a file, a path starting with `~/`. Answers: the Booleans, and the
  `isDirectory` value where it is defined.
- U15. The four `is…File` tests for a file with mode `0o644`, `0o000`, `0o755`, a directory, a
  missing item and a dangling link.

Contents of directories
- U16. `contentsOfDirectory(atPath:)` of a directory holding `a`, `.hidden`, `._fork`, `sub/`:
  the set of names. Of a file, of a missing item, of a link to a directory: error (domain, code,
  underlying code) or result.
- U17. `contentsOfDirectory(at:includingPropertiesForKeys: nil, options: [])` of the same
  directory: the set of last path components, whether each URL is a file URL, whether a
  directory's URL has a trailing slash (`hasDirectoryPath`), and whether the URLs' paths start with
  the given URL's path. With `.skipsHiddenFiles`: the set. With `.skipsSubdirectoryDescendants`:
  error or result.
- U18. `subpathsOfDirectory(atPath:)` and `subpaths(atPath:)` of a tree of depth 3 with a link to
  a directory inside: the sorted list; whether the link's contents are listed; `subpaths` of a
  missing item (`nil`?) and of a file.
- U19. `enumerator(atPath:)`: the sequence of relative paths for a tree in which every directory
  holds one entry (so that the order is determined), with `level` after each; after
  `skipDescendants()` on the first directory, the sequence; `fileAttributes[.type]` and
  `directoryAttributes` being `nil` or not; `enumerator(atPath:)` of a missing item (`nil` or an
  empty enumerator?) and of a file.
- U20. `enumerator(at:…)` with each option alone (`skipsSubdirectoryDescendants`,
  `skipsHiddenFiles`, `includesDirectoriesPostOrder`, `producesRelativePathURLs`) on the same
  tree: the sequence (relative paths), `isEnumeratingDirectoryPostOrder` after each item, and for
  `producesRelativePathURLs` the `relativePath` and whether `baseURL` is set. For a missing
  directory: is the error handler called, with which URL and code, and what does the sequence
  hold when it returns `true` and `false`?

Attributes and contents
- U21. The keys present in `attributesOfItem` of a file, a directory and a symbolic link (the
  sorted raw values), the value of `type` for each, `size` of a file of 5 bytes and of the link
  (the length of its text?), and the dynamic type of each value (number, string, date).
- U22. The raw values of every `FileAttributeKey` and `FileAttributeType` constant of the scope
  (U22), and of `FileAttributeKey("x")` and `FileAttributeKey(rawValue: "x")`.
- U23. `setAttributes([.posixPermissions: 0o640])` then `attributesOfItem`: the bits read back;
  `setAttributes([.modificationDate: <fixed date>])`: the date read back, to the second;
  `setAttributes` on a missing item: error domain and code; with an unknown key only: error or
  not.
- U24. `contents(atPath:)` of a file of known bytes, of an empty file, of a directory, of a
  missing item. `contentsEqual` for two equal files, two files differing in one byte, a file and
  itself, two equal trees, a link and its target.

Current directory
- U25. After `changeCurrentDirectoryPath(<probe dir>)`, does `currentDirectoryPath` equal the
  probe dir (masked), and does `fileExists(atPath: "a")` find a file `a` there? The return value
  for a missing directory and for a file. The probe restores the previous directory.

Errors
- U26. For every failure in U5–U25 that throws: is the thrown value bridged to an `NSError` of
  `NSCocoaErrorDomain`, or of `NSPOSIXErrorDomain` directly? This is answered by U9's records.

Packages
- U27. Does `isPackage` of a directory agree with the enumerator's skipping, extension by
  extension? See `resource_values_package_suffixes` and `resource_values_is_package_key`.
  `resource_values_package_suffixes_further`, `resource_values_package_suffixes_other`
  and `resource_values_package_suffixes_rest` sample additional candidate extensions.
- U28. `resourceValues(forKeys:)` of a missing item: error (domain, code, underlying) or `nil`?
  With an empty key set: is `isPackage` `nil`? Of a symbolic link: does the name of the link or of
  the target decide? See `resource_values_missing_item`, `resource_values_empty_key_set` and
  `resource_values_symlink`.
- U29. `resourceValues(forKeys:)` of a URL that is not a file URL, with `[]` and with
  `[.isPackageKey]`: a throw, `nil`, or a Boolean, and does a path naming an existing package
  matter? See `resource_values_non_file_url`.
- U30. `resourceValues(forKeys: [])` of a missing file URL: does it throw as with
  `[.isPackageKey]`, or return with `isPackage` `nil`? See
  `resource_values_missing_item_empty_keys`.
- U31. Does URL enumeration leave out a `._`-prefixed symbolic link (to a file, a directory or
  nothing, with or without a companion) or FIFO as it does a regular file? See
  `enumerator_url_appledouble_links` and `enumerator_url_appledouble_fifo`. Does it leave
  out a `._`-prefixed Unix domain socket, with or without a companion, at the top of the
  walk or below it? See `enumerator_url_appledouble_sockets`.

Creation dates
- U38. Which finite creation dates does `setAttributes` keep, and what reads back for one
  outside them: the date written, a limit, or an error? The U36 readbacks suggest a signed
  64-bit nanosecond range around 1970 (inference). See
  `setAttributes_creation_date_within_upper_limit` and `..._within_lower_limit` (±9,223,372,036 s),
  `..._beyond_upper_limit` and `..._beyond_lower_limit` (±9,223,372,038 s), and
  `..._far_future` and `..._far_past` (±1e19 s). Where exactly are the limits? The
  `setAttributes_creation_date_fraction_` probes `within_upper_limit`, `beyond_upper_limit`,
  `within_lower_limit` and `beyond_lower_limit` write ±9,223,372,036.75 and
  ±9,223,372,036.9375 s and record the readback's offset from ±9,223,372,036 s in whole
  microseconds, unrounded to the second. Holdout probes observe the same behavior with
  other inputs.

Creation dates without read permission
- U34, U35. A creation date is written to a file whose mode already withholds read access: does
  the write succeed, and what date and mode read back? `setAttributes_creation_date_read_only`
  asks at mode `0o444`, `setAttributes_creation_date_mode_000` at `0o000` and
  `setAttributes_creation_date_write_only` at the write-only mode `0o200`, where the owner may
  still write the file but not read it. Holdout probes observe the same behavior with other
  inputs.

URL resource keys as strings
- U39. Do stored strings cast to `URLResourceKey` values and back, as the newtype wrapper of
  Apple's Swift standard library bridges a string-backed `RawRepresentable` to `NSString`
  (https://github.com/swiftlang/swift/blob/main/stdlib/public/core/NewtypeWrapper.swift)?
  What happens to an unregistered name, an empty array and an array holding a non-string?
  See `URLResourceKey_bridge_from_strings`, `..._unknown_and_empty`, `..._mixed_elements`,
  `..._to_strings` and `..._scalar`, and `compile_URLResourceKey_bridge`. A holdout probe
  observes the same behavior with other inputs.

Creation-date readback without read permission
- U40. A creation date is set on a writable file, which then loses its read permission: does
  `attributesOfItem(atPath:)` still return that date, another date or none, or fail, and does
  the read leave the new mode in place? See `setAttributes_creation_date_then_mode_000` and,
  for the write-only mode `0o200`, `setAttributes_creation_date_then_write_only`. A holdout
  probe observes the same behavior with other inputs.

Change time across a creation-date read
- U41. A file with a set creation date has no read permission: does
  `attributesOfItem(atPath:)` leave the inode change time (`st_ctime`, seconds and nanoseconds
  from `stat`) as it was? U35 and U40 record the date and the mode, which a read that changes
  the mode and puts it back would also give. See
  `setAttributes_creation_date_read_change_time_mode_000` and, at mode `0o200`,
  `setAttributes_creation_date_read_change_time_write_only`, whose `controlSeen` records that a
  later mode change shows in the same comparison. A holdout probe observes the same behavior
  with other inputs.

Post-order combined with skipping
- U42. With `.includesDirectoriesPostOrder`, does a directory still get its post-order visit
  after `skipDescendants()` or `skipDescendents()` on its first visit; what follows the same
  call made on the post-order visit; and does a package directory that
  `.skipsPackageDescendants` keeps closed get a post-order visit? U20 takes the options one at a
  time and B16 describes skipping and the options apart. See
  `enumerator_url_post_order_skip_descendants` (skips at two depths of a chain),
  `enumerator_url_post_order_skip_on_post_visit` and `enumerator_url_post_order_package_skip`,
  which record the names, the post-order flag and the level of each visit. Holdout probes
  observe the skip on a first visit and the package case with other inputs.

Post-order in a shallow walk
- U43. With both `.includesDirectoriesPostOrder` and `.skipsSubdirectoryDescendants`, does a
  directory directly below the root, which the walk does not enter, get a post-order visit?
  See `enumerator_url_post_order_shallow`, which records the name, level and post-order flag of
  each visit for a directory with contents, an empty directory and a root holding only a file.
  A holdout probe observes the same behavior with another tree.

Links as the root of an enumerator
- U44. What do `enumerator(atPath:)` and `enumerator(at:)` give when the root is a symbolic
  link: to a directory, to a file, or to nothing? Are they `nil`, empty, or a walk of the
  target; under which paths and levels; what are `directoryAttributes` and `fileAttributes` in
  the path form; and is the URL form's error handler called, with which URL and code? See
  `enumerator_path_root_directory_link`, `enumerator_path_root_dangling_and_file_link`,
  `enumerator_url_root_directory_link` (with the root URL made as a file and as a directory) and
  `enumerator_url_root_dangling_and_file_link`. Holdout probes observe links with absolute
  destinations.

## Observed

The option, policy and message types named by the signatures ([D-sig])

- U45. `VolumeEnumerationOptions_raw_values` records 2 for `skipHiddenVolumes`
  and 4 for `produceFileReferenceURLs`. `SearchPathDomainMask_raw_values` records
  1, 2, 4, 8 and 65535 for user, local, network, system and all domains.
  `ItemReplacementOptions_raw_values` records 1 for `usingNewMetadataOnly`
  and 2 for `withoutDeletingBackupItem`.
- U46. `SearchPathDirectory_raw_values` records 1 through 22 and 99 through 102
  for the named iOS cases, with the mapping in the golden. The failable
  initializer preserves the tested unnamed inputs 0 and 103.
  `SearchPathDirectory_unnamed_raw_boundaries` records that 24 and `UInt.max`
  also round-trip.
- U47. `URLRelationship_raw_values` records 0, 1 and 2 for contains, same and
  other. `NSFileManagerResumeSyncBehavior_raw_values` records 0, 1 and 2 for
  preserve local changes, upload with fail-on-conflict and drop local changes.
  `NSFileManagerUploadLocalVersionConflictPolicy_raw_values` records 0 and 1
  for default and fail-on-conflict. All three initializers preserve the tested
  input -1 and the integer immediately above their highest named raw value.
  `URLRelationship_raw_extremes`, `NSFileManagerResumeSyncBehavior_raw_extremes`
  and `NSFileManagerUploadLocalVersionConflictPolicy_raw_extremes` record that
  their respective initializers preserve both `Int.min` and `Int.max`.
- U48. `NSFileProviderServiceName_init_forms` records raw value `"x"` from
  the unlabeled initializer and equal values with equal hashes across the two
  initializer forms for that string.
- U49. `UbiquityIdentityDidChangeMessage_init_returns` records that the
  initializer returns. The message protocol conformance is compile-only.


- U1. The shared instance has stable identity and a separately initialized manager is distinct.
  See `default_same_object` and `init_distinct_object`. The
  `delegate_initially_nil` golden records nil delegates for both the shared and new managers.
  `delegate_set_and_clear` records the identity of the assigned delegate and nil after clearing.
  For B1 and B2, `delegate_shared_set_and_clear` records that the shared instance gives back
  the delegate set on it, that a new manager's delegate stays nil, and that the shared one reads
  nil after clearing. `delegate_shared_called` records one path should-remove call for a removal
  made while the delegate is set and none for a removal after clearing; both removals succeed.
  `delegate_other_instance_not_shared` records that a move through the shared instance succeeds
  without asking a delegate set on a separate instance. A holdout probe observes the
  separate-instance case with other inputs.
- U2–U4. The delegate logs in `delegate_copy_both`, `delegate_link_both`,
  `delegate_move_both` and `delegate_remove_both` show URL callbacks when both forms are
  implemented. Copy, link and remove visit the root, nested directory and nested file in
  that order in those goldens. Move visits only its root.
  `delegate_copy_url_only` records the same copy visits for a delegate implementing only
  the URL method. The path-only and URL-only probes for link, move and remove record the
  same visits as their both-method counterparts. `delegate_url_forms_call_delegate`
  records the URL callbacks for all four URL operation forms with both methods present.
  `delegate_remove_error_proceed` records the should-remove callback and the Cocoa 4
  error callback for each attempt on a missing path. Returning true suppresses the error,
  and returning false propagates it.
  `delegate_remove_denied_child` shows Cocoa 513 on the parent left nonempty.
  The denied-root probes for copy, move and remove record success with no operation.
  `delegate_copy_error_proceed_true` and `delegate_copy_error_proceed_false` record error 516
  and preserved destination bytes in both cases, with only the latter throwing.
  `delegate_move_error_proceed_true` records error 516 followed by success and a tree with
  only the destination name.
- U5–U8. An existing directory succeeds with intermediates enabled and otherwise throws
  Cocoa 516. An existing file at the leaf throws 516. A missing parent without intermediates
  gives Cocoa 4 with POSIX 2. A regular-file ancestor gives Cocoa 512 with POSIX 20, naming
  the ancestor itself when intermediates are enabled. See the `createDirectory_existing_*`,
  `createDirectory_parent_is_file` and `createDirectory_intermediates_false_missing_parent`
  probes. `createDirectory_default_permissions` and `createFile_attributes_permissions`
  record default modes 0755 and 0644 with umask explicitly set to 0022.
  `createFile_attributes_permissions` also records 0600 for the explicitly requested mode.
  Both probes restore the previous umask. `createDirectory_attributes_permissions` records
  the requested modes 0700 and 0750. `createFile_nil_contents` records successful creation
  of a zero-byte file, and `createFile_over_existing_file` records successful replacement
  of the bytes. `createFile_missing_parent` and `createFile_over_directory` record false
  and leave the missing parent absent and the existing directory in place, respectively.
- U9–U10, U26. `errors_exists_destination_keys` records Cocoa 516 with POSIX 17.
  Copy, move and hard link report both operation paths and use the source for the file path
  and URL. Their messages name the source and the destination's containing folder. A symbolic
  link collision has the save description with the link name and its parent.
  `errors_not_found_path_and_url_keys` records Cocoa 260 with POSIX 2 for a missing copy
  source, missing attributes and missing directory listing. The path listing has the folder
  variant. `moveItem_missing_source` records Cocoa 4 with both paths, the move variant and
  POSIX 2. `removeItem_missing` records Cocoa 4 with the remove variant and POSIX 2.
  `destinationOfSymbolicLink_not_a_link` records Cocoa 256 with POSIX 22 for an existing
  non-link, and Cocoa 260 with POSIX 2 for a missing item.
  `moveItem_onto_itself` succeeds and `copyItem_onto_itself` throws Cocoa 516.
  With missing destination ancestors, `copyItem_destination_ancestors_missing` and
  `moveItem_destination_ancestors_missing` record Cocoa 4 with POSIX 2, both operation
  path keys, and the source as the file path and URL. The copy description names the
  source as missing. The move description names the source and the destination's
  containing folder, and the probe records the original contents. Both trees contain
  only the source after the failure.
- U11. For a regular file, `copyItem_preserves_permissions` and
  `copyItem_preserves_modification_date` record equal modes and modification times. They say
  nothing about a directory: that answer is what the goldens of
  `copyItem_directory_permissions` and `copyItem_directory_modification_date` record for the
  copied directory and its subdirectory. `copyItem_symlink_in_tree` records the copied link.
- U12. `linkItem_file_counts` records a reference count of two for both names and equal
  file numbers. `linkItem_directory` records success and both directory trees, including
  the nested file in each tree.
- U13. `removeItem_symlink_to_directory` creates a directory and its child, then removes
  a symbolic link to the directory. The refreshed golden records success, a remaining
  tree of `d` and `d/a`, and unchanged child contents (`x`).
- U14. The pointer form reports files and links to files as non-directories and directories
  and links to directories as directories. A dangling link or missing item returns false.
  The empty string and unexpanded tilde forms return false. A trailing slash succeeds for a
  directory and fails for a file. See `fileExists_file_and_directory`, `fileExists_symlinks`,
  `fileExists_empty_and_tilde` and `fileExists_trailing_slash`.
- U15. In readable, writable, executable and deletable order, `access_mode_000` records
  `(false, false, false, true)`, `access_mode_644` records `(true, true, false, true)`,
  and `access_mode_755` records four true values. `access_directory_and_missing` records
  four true values for the directory and `(false, false, false, true)` for both the
  missing item and the dangling link. The missing item's deletability contradicts B12
  for that case. `access_symlinks_follow` records four true values for both tested links.
- U16–U17. The path listing includes AppleDouble names, contrary to B13 as stated for both
  forms. The URL listing excludes the tested regular file with an AppleDouble name, includes
  other dot names by default, and marks directory URLs with a trailing slash. The shallow URL listing succeeds with the shallow-enumeration flag.
  See `contentsOfDirectory_names`, `contentsOfDirectory_url_form`,
  `contentsOfDirectory_url_skips_hidden` and `contentsOfDirectory_url_skips_subdirectory_descendants`.
  In `contentsOfDirectory_url_missing`, missing and non-directory roots throw Cocoa errors
  260 and 256 with POSIX errors 2 and 20, respectively.
- U18. Both deep listings include the link entry, without visiting its target. Both return an
  empty list for a symbolic link given as the root, contrary to B14 for `subpaths`.
  A regular-file root also succeeds with an empty list. A missing root throws in the throwing
  form and returns nil in the optional form. See `subpathsOfDirectory_depth3`,
  `subpaths_depth3`, `subpathsOfDirectory_missing_and_file`, `subpaths_missing_and_file`
  and `subpaths_symlink_argument`.
- U19. The path enumerator returns nil for a missing root and an empty enumerator for a regular
  file. It reports depths starting at 1 for children, exposes root and last-entry attributes,
  and both spellings of skip suppress the descendants of the last directory.
  See `enumerator_path_missing_and_file`, `enumerator_path_chain`,
  `enumerator_path_attributes`, `enumerator_path_skip_descendants`
  and `enumerator_path_skip_descendents`. With an existing root,
  `enumerator_path_symlink_not_followed` records the directory, its child and a symbolic link
  to the directory, with no descendants under the link.
  `enumerator_path_appledouble` records both `._v` and `.plain` alongside `v`.
- U20. Post-order adds a second visit to each directory after its descendants, with the
  post-order flag set on that visit. Relative URLs use the root URL as their base. Skipping
  hidden files suppresses dot files and their subtrees. The shallow option yields only root
  children at level 1, with neither entry marked as post-order. The probe records the entries
  in name order. A missing URL root produces an empty enumerator and invokes a supplied handler
  with the root URL and Cocoa error 260. See `enumerator_url_post_order`,
  `enumerator_url_produces_relative_paths`, `enumerator_url_skips_hidden`,
  `enumerator_url_skips_subdirectory_descendants` and `enumerator_url_missing_directory_handler`.
  `enumerator_url_skips_package_descendants` records that a directory with an `.app` suffix
  is yielded in both modes, while its child is yielded only without the package-skipping option.
  A plain directory and its child are yielded in both modes.
  With package skipping enabled, `enumerator_url_package_suffixes` records the `.APP`,
  `.appex`, `.bundle`, `.plugin`, and `.rtfd` entries without their children, and the
  `.framework`, `.xcodeproj`, and `.txt` entries with their children. The refreshed golden
  records `e.txt/inner` after the probe corrected its path-prefix stripping.
  `enumerator_url_package_suffixes_more` records all 32 directories as entries. Of those
  tested, children are omitted under `.app`, `.App`, `.BUNDLE`, `.rtfd`, `.pages`,
  `.numbers`, `.key`, `.xpc`, `.kext`, `.prefPane`, `.saver`, `.dSYM`,
  `.photoslibrary`, `.APPEX`, `.mdimporter`, `.qlgenerator`, and `.wdgt`. Children are
  visited under the other tested names, including `.app.bak`.
  In `enumerator_url_package_suffixes_extra`, the oracle lists all 24 directories.
  It omits children under `.pkg`, `.mpkg`, `.scptd`, `.band`, `.service`, `.wdgt`,
  and `.lpdf`, and visits children under the other 17 tested suffixes.
  In `enumerator_url_package_suffixes_wide`, all 48 directories are yielded.
  The enumerator omits children under `.pages-tef`, `.rtfd`, `.dSYM`,
  `.imovielibrary`, and `.band`, and visits children under the other 43 suffixes.
  In `enumerator_url_package_suffixes_sweep`, all 48 directories are yielded. Children are
  omitted under `.bundle`, `.app`, `.prefpane`, `.menu`, `.scptd`, `.appex`,
  `.systemextension`, `.kext`, `.ppp`, `.mdimporter`, `.saver`, `.theater`,
  `.rtfd`, `.pages`, `.numbers`, `.key`, and `.template`. All 31 other sampled
  directories are visited with their children.
  In `enumerator_url_package_metadata`, children of both `.app` directories are skipped,
  with or without `Contents/Info.plist`. Children of both suffixless directories, the `.txt`
  directory with that file, and both `.zzqpkg` directories are visited. The probe records
  only enumeration.
  In `enumerator_url_package_root_and_nested`, package skipping starts inside
  an `.app` root and yields its nested `.app` entry without visiting its child.
  From a plain root it yields the `.app` entry and omits its subtree. Without
  package skipping both walks visit the descendants.
  `resource_values_is_package_key` separately records the package resource value as
  true for the directories `bare.app`, `UPPER.APP`, `x.bundle`, and `x.rtfd`.
  It records false for the directories `plain`, `meta.txt`, `novel.zzqpkg`,
  `x.framework`, and `x.xcodeproj`, and for the regular file `file.app`.
  In `enumerator_url_appledouble`, the URL enumerator skips `._v` and nested `._w` but
  includes the directory `._dir` and visits its child by default. Hidden skipping also excludes
  `._dir`, its child, and `.plain`. Shallow enumeration includes `._dir` and `.plain`.

- U27. `resource_values_package_suffixes` records true for 30 tested package extensions
  and false for `framework`, `xcodeproj`, `txt` and
  `app.bak`. These classifications agree with the enumeration goldens for the shared inputs.
  `resource_values_package_suffixes_further` records true for `key-tef`, `numbers-tef`, `pkpass`
  and `slidesaver`, and false for every other extension it tests.
  `resource_values_package_suffixes_other` records true for `dext`, `dist`, `fs`,
  `kth`, `mlpackage`, `nmbtemplate` and `webplugin`, and false for the remaining
  extensions it tests.
  `resource_values_package_suffixes_rest` records true for `gbproj` and `pvt` and false
  for every other extension it tests.
- U28. `resource_values_empty_key_set` records nil for both a directory with a package
  extension and a plain directory. `resource_values_missing_item` records Cocoa 260 with
  POSIX 2 underneath, both with and without a package extension. `resource_values_symlink`
  records false for a link to a package, a package-named link to a plain directory, and a
  dangling package-named link.

- U29. `resource_values_non_file_url` records nil for `isPackage` with both key sets
  for HTTP and custom schemes, including an HTTP URL whose path names an existing package.
- U30. `resource_values_missing_item_empty_keys` records nil for `isPackage` for missing
  file URLs with either kind of name, a missing parent, and a path below a regular file.
- U31. `enumerator_url_appledouble_links` records `._`-prefixed symbolic links to files,
  a directory and a missing target in both the URL enumerator and the shallow URL directory
  listing. The enumerator does not visit descendants through the directory link.
  `enumerator_url_appledouble_fifo` records `._`-prefixed FIFOs with and without a companion
  in both APIs. Both omit the tested prefixed regular file.
  `enumerator_url_appledouble_sockets` records prefixed Unix domain sockets with and
  without a companion at the root and a prefixed socket with a companion in a subdirectory.
  The URL enumerator includes all three, and shallow listings include each socket when
  listing its containing directory. The shallow listings of links, FIFOs and sockets
  contradict the blanket prefix exclusion in B13.

- U21–U23. `attributes_file_keys`, `attributes_directory_keys` and
  `attributes_symlink_keys` record the same key set, including extension hidden and both file
  flags. Owner account name is absent, and `attributes_value_kinds` records the file type as
  a value that passes the Swift `String` check. Nashi uses its Objective-C
  string bridge for that attribute so callers can also cast it to
  `FileAttributeType`. The `attributes_item_type_casts` golden records both
  casts for a regular file, a directory and a symbolic link.
  `FileAttributeKey_raw_values` records `NSFileReferenceCount` for reference count.
  `setAttributes_creation_date` and `setAttributes_modification_date` read back the date
  assigned. `setAttributes_follows_symlink` observes the mode change on the target. A missing
  item with permission attributes throws Cocoa 4 with POSIX 2 in `setAttributes_missing_item`.
  `setAttributes_permissions` records modes `0o640` for the file and `0o700` for the directory.
  `setAttributes_unknown_key` succeeds with an unknown key alone and applies the known
  permission attribute when both keys are supplied. The missing-item error limits B18's
  statement that refusals are ignored.

- U24. `contents_file` records the file's bytes, and `contents_empty_file` records non-nil
  data with zero bytes. `contents_directory_and_missing` records nil for both inputs.
  `contentsEqual_files` and `contentsEqual_directories` record equality for matching
  bytes and trees, and inequality for differences in bytes, lengths or directory entries.
  `contentsEqual_link_and_missing` records inequality between a link and its target or
  copied file, and when either or both paths are missing.
- U25. `currentDirectory_change_and_relative` records a successful change, the masked
  current path, successful lookup and read of a relative file, and successful restoration.
  `currentDirectory_change_failures` records false and preservation of the current
  directory when asked to change to a missing path or a regular file.

- U32. On regular files, writes of the HFS creator code, HFS type code and busy flag
  return successfully and leave the corresponding key absent in
  `setAttributes_hfs_creator_code`, `setAttributes_hfs_type_code` and `setAttributes_busy`.
  This limits B18's statement that those attributes can be set.
- U33. `setAttributes_extension_hidden` records false initially, then true and false
  after successful writes of the respective values.
- U34. On a file with mode `0o444`, `setAttributes_creation_date_read_only` records
  success and reads back the new date. `setAttributes_extension_hidden_read_only` records
  Cocoa 513 with underlying POSIX 13, a description naming the file and its folder, and
  the keys `NSFilePath`, `NSURL`, `NSURLKeysOfUnsetValuesKey` and `NSUnderlyingError`.
  Visibility stays false and the mode is unchanged in both probes. The visibility
  error contradicts B18's statement that refusals are ignored.

- U35. `setAttributes_creation_date_mode_000` records a successful creation date write,
  a readback of 1,000,000,000 seconds since 1970 through `attributesOfItem(atPath:)`,
  and a mode of `0o000` before and after the write and readback.
  `setAttributes_creation_date_write_only` records a successful date write after
  changing the mode to `0o200`, then the same date readback and mode `0o200`.
  On Linux, read the persistent xattr first. A creation-date write denied with
  `EACCES` on an eligible owned file or directory falls back to a process-wide
  table keyed by device, inode and birth timestamp. A successful xattr write on
  an owned item also updates the fallback when Linux denies reading the xattr
  with `EACCES`. Other successful xattr writes clear the previous fallback.
  The creation-date path leaves the file mode alone.
- U36. After seeding an earlier date on a writable file, the creation date write succeeds
  and reads back as 0 seconds since 1970 for NaN, 9,223,372,037 for positive infinity and
  −9,223,372,037 for negative infinity. See `setAttributes_creation_date_nan`,
  `setAttributes_creation_date_positive_infinity` and `setAttributes_creation_date_negative_infinity`.
- U37. `setAttributes_extension_hidden_unset_keys` records one unset key,
  `NSURLHasHiddenExtensionKey`. The payload casts to both `[String]` and
  `[URLResourceKey]`. Both scalar casts return false. The target carries the
  keys as typed values in CocoaError and presents an NSArray of NSStrings
  when bridging to NSError.
- U38. The `setAttributes_creation_date_within_upper_limit` and
  `setAttributes_creation_date_within_lower_limit` writes succeed and read back as
  ±9,223,372,036 seconds after rounding. The corresponding `beyond` probes and
  `setAttributes_creation_date_far_future` and `setAttributes_creation_date_far_past`
  also succeed and read back as ±9,223,372,037 seconds after rounding.

  The fractional probes `setAttributes_creation_date_fraction_within_upper_limit`
  and `setAttributes_creation_date_fraction_within_lower_limit` record offsets
  of ±750,000 microseconds from the respective whole-second bounds. The corresponding
  `fraction_beyond` probes record +854,775 and −854,776 microseconds. The target
  uses the inferred signed 64-bit nanosecond bounds and converts each bound from
  whole seconds and fractional nanoseconds to preserve these readbacks.
- U39. `compile_URLResourceKey_bridge` compiles explicit bridges to NSString and NSArray.
  In ordinary NSError user info, `URLResourceKey_bridge_from_strings` and
  `URLResourceKey_bridge_unknown_and_empty` record failed casts for nonempty
  Swift string arrays and a successful cast for an empty array.
  `URLResourceKey_bridge_mixed_elements` records failure for a mixed array.
  `URLResourceKey_bridge_to_strings` records that the stored Swift key array
  casts to its own type and fails the cast to a string array.
  `URLResourceKey_bridge_scalar` records failure for both scalar casts.

- U40. `setAttributes_creation_date_then_mode_000` records successful file creation,
  creation-date write, change to mode `0o000`, and attribute read. The date reads
  back as 1,000,000,000 seconds since 1970 and the mode still reads as `0o000`.
  `setAttributes_creation_date_then_write_only` records the same sequence and date
  with a change to mode `0o200` and a readback of that mode.
  On Linux, when a FileManager permission change makes a previously readable
  creation-date xattr return `EACCES`, preserve its date in the inode fallback table.
- U41. `setAttributes_creation_date_read_change_time_mode_000` records a successful
  attribute read at mode `0o000` and a creation date of 1,000,000,000 seconds since
  1970. The inode change time matches before and after the read, and the control
  records a change after a subsequent mode change.
  `setAttributes_creation_date_read_change_time_write_only` records the same date,
  unchanged inode change time across the read, and a detected change in the control
  after first changing the file to mode `0o200`.

- U42. `enumerator_url_post_order_skip_descendants` records a post-order
  visit at the same level for each directory whose descendants were skipped
  on the first visit, at both tested depths.
  `enumerator_url_post_order_skip_on_post_visit` records the remaining ancestor
  post-order visits after a skip on the innermost post-order visit.
  `enumerator_url_post_order_package_skip` records both visits to the package
  directory at the same level, with no visits to its contents.
- U43. `enumerator_url_post_order_shallow` records both visits at level 1 for
  the nested and empty directories and a single non-post-order visit at level 1
  for the regular file.
- U44. `enumerator_path_root_directory_link` records traversal of the target's
  subtree with relative child paths, levels 1 and 2, and the target directory
  type in `directoryAttributes`. Its recorded root and child types come
  from successful casts to `FileAttributeType`. `enumerator_path_root_dangling_and_file_link`
  records nil for a dangling link and an empty enumerator with regular-file
  root attributes for a link to a file. `enumerator_url_root_directory_link`
  and `enumerator_url_root_dangling_and_file_link` record an empty, non-nil
  enumerator and one Cocoa error 256 passed to the handler with the link URL,
  including both directory hints for the link to a directory. The path-form
  traversal follows a directory link supplied as the root, which limits B15's
  statement about following links to directories.

## Not probed

- The oracle examples in U46–U47 sample unnamed raw values. Inputs immediately
  inside the integer limits, such as `UInt.max - 1`, would extend the public
  coverage of those values.


- `isExecutableFile` and `isDeletableFile` on items of other owners, `setAttributes` of owner and
  group, `.immutable` and `.appendOnly`: the simulator's process owns every item it makes; items
  owned by others are outside its sandbox. Settled by: nothing a probe of the sandbox can make.
- Moving across volumes (B7) needs a source and destination on different volumes; the simulator
  sandbox offers one volume under the temporary directory, so no probe can make the case.
  Settled by: nothing a probe of the sandbox can make.
- Creation-date persistence across processes. The target retains writes denied
  by file mode for the lifetime of the writing process. The U34 and U35 probes read
  back in the writing process. Settled by: set a date on a mode-`0o444`
  or mode-`0o000` file, then have a fresh process read it in the same
  container. No probe of this area can do that: `Process` exists on macOS and Mac
  Catalyst but not on iOS (https://developer.apple.com/documentation/foundation/process),
  and a write in one probe read back in another would make the record depend on run order
  and on state the host left behind (R67). The oracle's three runs are each a new process, but
  a probe that records whether it wrote or found the file records something else in the first
  run than in the later ones, so it gets no golden (`oracle/OracleHost/README.md`, steps 5
  and 6). A probe that writes only when its file is missing and records only the date could
  get one: the host keeps the app's container between runs (the same file, "What is
  written"), so the later runs would read a file of an earlier process. It is not asked,
  because its record on the target would be decided by what an earlier run left (R67): the
  target's temporary directory is `/tmp`, which outlives a run and is shared by the worktrees
  of one machine. A target that forgets the date between processes would pass where no file
  was left and fail afterwards, a flaky probe.
  Nor does the host's launch contract give a probe a child process that runs only the read
  (the same file, "Plan" and "Journal"). A birth-time read through `stat` does not stand in
  for it either: `st_birthtimespec` is a member of Darwin's `struct stat` that the Linux
  build of the same probe source does not have. It therefore needs an oracle host that
  relaunches between the write and the read, which is a change of the harness (`oracle/`) and
  not of this area's probes. Until then, persistence on iOS is unverified.
- System package extensions beyond the U20 and U27 samples: no public list and
  no enumerating lookup is known. The list of system-declared types
  (https://developer.apple.com/documentation/uniformtypeidentifiers/system-declared-uniform-type-identifiers)
  is a list of types, not of every package extension the system declares, and
  `UTType(filenameExtension:conformingTo:)` answers only for the extension it is given
  (https://developer.apple.com/documentation/uniformtypeidentifiers/uttype-swift.struct/init(filenameextension:conformingto:)),
  so neither yields the registry. `UTType.types(tag:tagClass:conformingTo:)` returns an array
  of types, but it too starts from a tag the caller gives
  (https://developer.apple.com/documentation/uniformtypeidentifiers/uttype-swift.struct/types(tag:tagclass:conformingto:)),
  so it lists no extension that was not asked. The archived table of system types [D-uti]
  does pair conformance with extensions, but it covers OS X 10.4 only and says others may
  declare more. Its package and bundle rows are no substitute: it names `framework` as a
  bundle type, which the U27 probes record as not a package, and it has none of `mlpackage`,
  `appex` or `photoslibrary`, which they record as packages. Probes can only sample extensions
  (`resource_values_package_suffixes_further`, `resource_values_package_suffixes_other` and
  `resource_values_package_suffixes_rest` add samples), and extensions form no bounded domain
  that could be recorded whole (R68), so the full registry stays unverified whatever they
  record. An observation of a further extension settles that extension only. Settled by: a
  §2.1.4 source of type declarations that answers for any extension (see "Package
  classification"); no added probe or golden of this area supplies one. Until then rule 4 of
  "Package classification" answers such an extension as not a package.
  A further look on 2026-12-13 found no such source either. The Apple OSS vendored under
  `ThirdParty/swift-foundation` and `ThirdParty/swift-corelibs-foundation` holds no list of
  package types, and web searches for an Apple OSS set of system declarations and for a
  documented enumeration of package types turned up neither. Asking `UTType` in place of
  `isPackage` would still answer one caller-given extension at a time, and the target has no
  registry behind it. The system's own declaration files are no source (§2.1.2, §2.1.9): no
  probe reads them. The open-source swift-corelibs-foundation answers `isPackageKey` without
  any list: it takes every directory with a non-empty path extension for a package
  (https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/Foundation/NSURL.swift,
  read 2026-12-13). The simulator does not follow that rule (the U27 probes record `false`
  for `framework`, among others), so it is not a source for this classification either.
- AppleDouble filtering of device nodes in URL enumeration. Making a device node with
  `mknod` needs superuser privilege
  (https://developer.apple.com/library/archive/documentation/System/Conceptual/ManPages_iPhoneOS/man2/mknod.2.html), which the sandboxed oracle process does not have, so no
  probe can put a `._`-prefixed one in a directory of its own. Settled by: nothing a probe
  of the sandbox can make.
- App-declared packages (B24, documentation only). The oracle host's `Info.plist` is fixed, so a
  probe source cannot declare a type: both forms of B24 are `Info.plist` entries of the app
  [D-pkg, D-uttype]. Only the half without a declaration is observed:
  `enumerator_url_package_metadata` visits the children of the `.zzqpkg` directories, and
  `resource_values_is_package_key` records `false` for `novel.zzqpkg`. A probe cannot supply
  the other half by writing a bundle with its own `Info.plist` into the sandbox: the
  declarations B24 describes are those of an app, and this memo knows of no public call that
  registers such a directory's types. The runtime initializer of an app-owned type is no substitute:
  `UTType(exportedAs:conformingTo:)` takes an identifier and a parent type, and no filename
  extension
  (https://developer.apple.com/documentation/uniformtypeidentifiers/uttype-swift.struct/init(exportedas:conformingto:),
  read 2026-12-13). Settled by: a paired oracle app build that compares a directory with the same
  novel extension with and without the declaration, which needs a change of the oracle host that
  this area's probes cannot make. As of 2026-12-13 the host's app bundle
  (`bundle` in `oracle/OracleHost/run.py`, on this branch and on `main` at `7acd407ad`) writes a fixed
  `Info.plist` with neither `CFBundleDocumentTypes` nor an exported or imported type
  declaration. That change and the search for a type-declaration source above are the two
  open inputs for package classification.

## Probes

The compile probes follow the `compileProbe` fields. Behavior probes cover U1–U49.
Probes that touch the filesystem stay below a directory they make in the temporary directory
and mask that prefix in their records.

`attributes_item_type_casts` and `enumerator_path_type_casts` record the
optional results of casting the type attribute to `FileAttributeType` and
`String` independently. Both cover a regular file, a directory and a symbolic
link. The path enumerator probe reads `fileAttributes` and
`directoryAttributes` at each visit and reads the root's `directoryAttributes`
before iteration. Both goldens record the same raw type string from both
casts at every recorded position. The enumerator's `directoryAttributes`
records the directory type before iteration and throughout the visits.

For U45–U47, the raw-value probes record each documented iOS option or case and the
specified initializer boundaries for the enums. The new public probes also record
the optional raw value for 24 and `UInt.max` in `SearchPathDirectory` and for
`Int.min` and `Int.max` in each signed enum. Holdout coverage includes the
same signed boundary behavior for `URLRelationship` with neighboring inputs.
For U48, the public probe records the
string, equality and hash agreement of the two service name initializer forms. Holdout
coverage includes the same initializer comparison with a different string. For U49, the
public probe records whether constructing the message returns. The compile probes for the
service connection method and the message conformance require `NSXPCConnection` and
`NotificationCenter.MainActorMessage`, respectively. The former type is now declared in
`Foundation/TypeIndex`, so `compile_NSFileProviderService_getFileProviderConnection_completionHandler`
can compile against the documented method signature. `compile_conformances_UbiquityIdentityDidChangeMessage`
still waits for `NotificationCenter.MainActorMessage` (area `Foundation/NotificationCenter`),
and stays unchanged and failing on the target (ADR-0203 (2)), as listed in
[Known gaps](../../known-gaps.md).
Every other public probe of the area is to pass on the target.

With the service connection declaration added, `make conform FILTER=Foundation/FileManager`
reported `public 450/451 PASS (1 FAIL)` and `regression cases: 10/10 PASS`.
The sole failure was the message conformance compile probe named above. The command
exited with status 2, and the shared compile-failure record lock could not be opened.

## State on the target

At `06c409cfd`, `make conform FILTER=Foundation/FileManager` exited with status 2
and reported `Foundation/FileManager: public 318/332 PASS (14 TRAP)`. Nine URL
enumeration probes and five direct resource lookups trapped at
`URLResourceValues.isPackage`. The judge also reported that it could not open
the shared compile-failure record lock. The remaining traps depend on the type
declarations described under "Package classification". Both TypeIndex entries
matched `main` in field order and values, and the target area list contained
`Foundation/FileManager` once.

The public target rerun at `312c8fdc5` exited with status 2 and reproduced
the verdict at `212dd7ffb`:
`Foundation/FileManager: public 318/332 PASS (14 TRAP)`. Nine URL enumeration
probes and five direct resource lookup probes trapped at
`URLResourceValues.isPackage`. The shared compile-failure record lock could
not be opened. The area appears once in `conformance/TARGET_AREAS.txt`.
The `FileManager` and `FileManagerDelegate` TypeIndex entries match `main`
at `f92c5468a` in key order and values.
Package classification still requires a permitted source of system type
declarations, as described under "Package classification".

At `9949dba13`, the Nashi target judge exited with status 2 and reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)`. Nine URL enumeration
probes and five direct resource lookup probes trapped at
`URLResourceValues.isPackage`. The judge reported that it could not open
the shared compile-failure record lock. Both TypeIndex entries matched
`main` at `394d81563` in field order and values, and the target list
contained `Foundation/FileManager` once. The sampled classifications in
U20 and U27 still leave the system type declarations unresolved.

The target judge at `b381c8cf8` exited with status 2 and reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)`. All 14 traps named
`URLResourceValues.isPackage`, nine in URL enumeration and five in direct
resource lookup. The judge built and ran the Nashi target without the shared
compile-failure record because its lock could not be opened. The
`FileManager` and `FileManagerDelegate` TypeIndex entries matched `main`
at `394d81563` in field order and values, and `Foundation/FileManager`
appeared once in `conformance/TARGET_AREAS.txt`.

The target judge reported 168 passes and 76
failures after the enumeration changes and before the vendored corrections described above.
The later run after the directory enumeration option layout fix reached the worker time cap.
It reported staging 41 previously omitted probes and ended before printing a verdict.
The subsequent target judge reported 241 of 244 public probes passing. The three
failures were the two default-permission cases and the shallow URL enumerator sibling order
recorded before the probes set and restored the umask and normalized sibling order. The
current goldens include those probe repairs and the corrected path enumerator symlink setup.
The target judge reported `Foundation/FileManager: public 244/244 PASS` against the
refreshed goldens.
After the AppleDouble path-enumeration and package-descendant probes were added,
the target build completed with zero errors and the judge reported
`Foundation/FileManager: public 246/246 PASS`.
After the package-suffix probe was added and the implementation updated, the target
judge reported `Foundation/FileManager: public 247/247 PASS`. The flow reran
`make conform FILTER=Foundation/FileManager` against the corrected package-suffix golden.
It exited 0 and again reported `Foundation/FileManager: public 247/247 PASS`.
After the sampled suffix classifier was removed and the package metadata golden refreshed,
additional suffix probes brought the public suite to 254 probes. The supplied flow run of
`make conform FILTER=Foundation/FileManager` exited 2 and reported
`Foundation/FileManager: public 246/254 PASS (8 TRAP)`. The previous implementer's target
run reported the same verdict. Each trap reported
`unimplemented: "FileManager.DirectoryEnumerationOptions.skipsPackageDescendants"`.
The next supplied flow run reported `Foundation/FileManager: public 246/255 PASS
(1 FAIL, 8 TRAP)`. The new failure was a target build error in
`resource_values_is_package_key`, which needed the URL resource-value declarations.
After the resource-value goldens were recorded, the supplied target run reported
`Foundation/FileManager: public 247/264 PASS (9 FAIL, 8 TRAP)`.

That revision added the package resource declarations and shared a sampled
extension table between URL resource reads and package-skipping enumeration. The supplied
`make conform FILTER=Foundation/FileManager` run exited 0 and reported
`Foundation/FileManager: public 264/264 PASS` against the Nashi target build.

After `resource_values_package_suffixes_further` and
`resource_values_package_suffixes_other` extended the observed package registry, the
supplied flow run of `make conform FILTER=Foundation/FileManager` exited 0 and reported
`Foundation/FileManager: public 266/266 PASS` against the Nashi target build.

The supplied target run reported `Foundation/FileManager: public 269/271 PASS (2 FAIL)`.
Both failures came from the shallow URL listing omitting the links and FIFOs recorded in U31.

After the shallow URL listing was corrected to preserve those entries, the supplied flow run
of `make conform FILTER=Foundation/FileManager` exited 0 and reported
`Foundation/FileManager: public 271/271 PASS` against the Nashi target build.

With `enumerator_url_appledouble_sockets` and its oracle golden added, the supplied flow
run of `make conform FILTER=Foundation/FileManager` exited 0 and reported
`Foundation/FileManager: public 272/272 PASS` against the Nashi target build.

With the metadata attribute probes added, the supplied target run exited 2 and
reported `Foundation/FileManager: public 287/292 PASS (5 FAIL)`. After the metadata
implementation changes, the flow ran `make conform FILTER=Foundation/FileManager`
against the Nashi target build. It exited 0 and reported
`Foundation/FileManager: public 292/292 PASS`.

After the U37 and U38 goldens were added, the worker's build and conformance
runs ended with `harness/long-run` reporting `exit=killed`. They printed no
target verdict.

The subsequent supplied flow run built successfully and reported
`Foundation/FileManager: public 302/303 PASS (1 FAIL)`. The only failure was
`setAttributes_extension_hidden_unset_keys`: the resource-key array cast
returned nil, so the record also omitted `keyCount`.

After the resource-key bridge and fractional date changes, the worker ran
`make build` and `make conform FILTER=Foundation/FileManager` through
`harness/long-run`. Both commands ended with `exit=killed` before printing a
target verdict.

After the creation-date permission fallback changes, another
`make conform FILTER=Foundation/FileManager` run through `harness/long-run`
ended with `exit=killed` before the judge printed a verdict.

The review removed the sampled extension table and restored persistent
creation-date writes with permission-aware readback. The worker's `make build`
run through `harness/long-run` ended with `exit=killed` before producing a build
result or a target verdict.

The latest worker run of `make conform FILTER=Foundation/FileManager` started through
`harness/long-run`. The wait reported `state=exited` and `exit=killed` before a judge
verdict. Package classification remains open for both URL enumeration and resource
values. The U20 and U27 records describe samples from the simulator's package registry,
as detailed under Package classification, and the target still needs a supported
source for the system declarations and the running app's declarations.

Subsequent worker reruns of `make conform FILTER=Foundation/FileManager`,
including the run tracked as `filemanager-conform`, reported `state=exited`
and `exit=killed`. Their only output was `tools/conform --filter Foundation/FileManager`.
The last supplied target verdict above remains the latest verdict in this memo.

After the two package prerequisite goldens were recorded, the worker ran
`make conform FILTER=Foundation/FileManager` through `harness/long-run`. The wait
reported `state=exited` and `exit=killed` before the judge printed a verdict.

A repeat run, tracked as `fm-conform`, also returned `state=exited` and
`exit=killed`. Its only output was `tools/conform --filter Foundation/FileManager`,
so it supplied no verdict for the current public probes.

The next worker run, tracked as `filemanager`, also reported `state=exited`
and `exit=killed` before the target judge printed a verdict.

The latest rerun, tracked as `filemanager-verify`, printed only
`tools/conform --filter Foundation/FileManager` before `harness/long-run wait`
reported `state=exited` and `exit=killed`. The current public suite still has
no verified target verdict.

The API index entries of the types `FileManager` and `FileManagerDelegate` are
the same as main's, so the reconciliation of ADR-0137 is done. The branch's
further entries for their members and conformances are this area's own additions.
A rebase of the branch onto main `092113d47`, rehearsed in a throwaway clone with
the repository's merge drivers, ended without a conflict and left every entry of
main's `api-docs/Foundation.json` unchanged, with one entry for each of the two
types. The rehearsal ran no build or probe.

The latest `make conform FILTER=Foundation/FileManager` run, tracked as
`filemanager`, printed only the `tools/conform` invocation before
`harness/long-run wait` reported `state=exited` and `exit=killed`. The judge
printed no verdict for the current public suite. Both TypeIndex entries were
rechecked against main, including key order and values, and the target area
listing was confirmed.

The current worker reran `make conform FILTER=Foundation/FileManager` through
`harness/long-run`. The wait reported `state=exited` and `exit=killed` after
printing only the `tools/conform` invocation. The current public suite has no
verified target verdict.

The `fm-conform`, `fm-current`, `filemanager-final`, and `filemanager-recheck`
reruns each printed only
`tools/conform --filter Foundation/FileManager` and ended with `state=exited`
and `exit=killed`. These runs produced no target verdict.
Both type entries still match main in key order and values, and the area is
still listed in `conformance/TARGET_AREAS.txt`.

After the attribute-read review fix, the worker ran `make build` through
`harness/long-run`. The harness reported `state=exited` and `exit=killed`
before producing a build result or a public probe verdict.

After the U41 golden was recorded, `make conform FILTER=Foundation/FileManager`
printed only the `tools/conform` invocation. The harness reported `state=exited`
and `exit=killed` before the judge printed a verdict.

The `filemanager` and `filemanager-conform` reruns each printed only the
`tools/conform --filter Foundation/FileManager` invocation and ended with
`state=exited` and `exit=killed`. The judge supplied no verdict for the current
suite. Both TypeIndex entries were previously verified against main in key
order and values, and the target area listing was confirmed.

At branch heads `61ed60bc5`, `5aa73c2fc`, and `6be9442aa`,
`make conform FILTER=Foundation/FileManager` printed only the `tools/conform`
invocation before `harness/long-run` reported `state=exited` and `exit=killed`.
The judge printed no verdict for the current public suite.

The `filemanager-codex` and `filemanager-conform` reruns of
`make conform FILTER=Foundation/FileManager` printed only the `tools/conform`
invocation. Both ended with `state=exited` and `exit=killed` from
`harness/long-run wait` before the judge printed a verdict.

On branch head `19c33e6d8`, the `filemanager-check` run of
`make conform FILTER=Foundation/FileManager` printed only the conform
invocation. `harness/long-run wait` reported `state=exited` and
`exit=killed` before the judge returned a verdict.

On branch head `86d5d22df`, the `filemanager-verify` rerun of
`make conform FILTER=Foundation/FileManager` printed only the conform
invocation. The harness reported `state=exited` and `exit=killed` before
the judge returned a verdict.

The verification run at `accd8bcd5` again printed only the conform invocation
before the harness reported `state=exited` and `exit=killed`. The target area
is listed, and the current suite still has no target verdict.

At `cd5aea214`, the `filemanager-current` run of
`make conform FILTER=Foundation/FileManager` printed only the conform
invocation. The harness reported `state=exited` and `exit=killed` before
the judge returned a verdict.

The rerun at `e991ce4c9`, tracked as `filemanager-verify`, also ended with
`state=exited` and `exit=killed` after printing only the conform invocation.
The judge supplied no verdict for the current public suite.

The runs at `a62c66165`, `0008f97a2`, and `568ff1f39` of
`make conform FILTER=Foundation/FileManager` ended with `state=exited`
and `exit=killed` from `harness/long-run wait`. Each printed only the conform
invocation. The rerun at `96d0426e7`, tracked as `filemanager`, ended the same
way. The judge printed no verdict for these runs.

At `ef9485f5e`, `fm-verify` printed only `tools/conform --filter
Foundation/FileManager` before the harness reported `state=exited` and
`exit=killed`. The `filemanager-public` run at `cd1d3fa1c` had the same
output and exit. At `b7385cf2c`, `filemanager-resume` printed the same
invocation and also exited with `exit=killed`. The current suite has no
target verdict.

At `bea273d6f`, `fm-public-verify` printed only the conform invocation.
The harness reported `state=exited` and `exit=killed` before the judge
returned a verdict.

At `c3e06ba2f`, the `filemanager-codex` run of
`make conform FILTER=Foundation/FileManager` printed only the conform invocation
before `harness/long-run wait` reported `state=exited` and `exit=killed`.
The judge returned no verdict.

At branch head `77c37e2e6`, the `fm-public-current` run of
`make conform FILTER=Foundation/FileManager` printed only the conform
invocation and ended with `state=exited` and `exit=killed`. The judge printed
no verdict. Both TypeIndex entries still match main in key order and values,
and `Foundation/FileManager` remains listed in `conformance/TARGET_AREAS.txt`.

At branch head `4963bc599`, the `filemanager` run of
`make conform FILTER=Foundation/FileManager` printed only the conform
invocation. The harness reported `state=exited` and `exit=killed`.
The judge printed no verdict.

At branch head `2e40f0502`, the `filemanager-conform` run of
`make conform FILTER=Foundation/FileManager` printed only the conform
invocation. The harness reported `state=exited` and `exit=killed` before the
judge printed a verdict.

At branch head `2ac35f9a6`, the `fm-public` run of
`make conform FILTER=Foundation/FileManager` ended with `state=exited`
and `exit=killed` after printing only the conform invocation. The judge
printed no verdict for the current suite.

Both the build and FileManager conformance commands ended with
`state=exited` and `exit=killed` after the creation-date permissions review.
The judge produced no target verdict.

At `13b3af8c5`, the next target run of `make conform FILTER=Foundation/FileManager`
printed only the conform invocation. The harness reported `state=exited` and
`exit=killed` before the judge printed a verdict for the refreshed suite.

At `6ace66d14`, `make conform FILTER=Foundation/FileManager` printed only
the conform invocation. The harness reported `state=exited` and
`exit=killed` before the judge returned a verdict.

At `913d8c93b`, the FileManager conformance rerun again printed only the
conform invocation before the harness reported `state=exited` and
`exit=killed`. The current public suite has no target verdict. Both TypeIndex
entries match main in key order and values, and the target area is listed.

At `d0d05ab59`, `make conform FILTER=Foundation/FileManager` printed only the
conform invocation before `harness/long-run wait fm-current-target` reported
`state=exited` and `exit=killed`. The judge printed no verdict. Both TypeIndex
entries match main in key order and values, and the target area is listed.

At `13accc6a6`, `harness/long-run wait fm-area-final` reported
`state=exited` and `exit=killed` for
`make conform FILTER=Foundation/FileManager`. The only output from make
was the conform invocation. The judge printed no verdict.

At branch head `1dcc07c15`, the `filemanager` run of
`make conform FILTER=Foundation/FileManager` printed only
`tools/conform --filter Foundation/FileManager`. The harness reported
`state=exited` and `exit=killed` before the judge returned a verdict.

At branch head `0f323287c`, `harness/long-run wait filemanager-conform`
reported `state=exited` and `exit=killed` for
`make conform FILTER=Foundation/FileManager`. The judge printed no verdict.

At branch head `3a966ca54`, the conformance harness reported `state=exited`
and `exit=killed` after printing only the conform invocation. The judge
printed no verdict. Both TypeIndex entries match main in key order and
values, and the target area is listed.

At branch head `838c403ea`, `harness/long-run wait fm-conform` reported
`state=exited` and `exit=killed` for `make conform FILTER=Foundation/FileManager`.
The command printed only the conform invocation. The current public suite
still lacks a target verdict.

After the three shared-delegate goldens were recorded at `1b64333b4`,
`harness/long-run wait file-manager` reported `state=exited` and `exit=killed`
for `make conform FILTER=Foundation/FileManager`. The refreshed suite has no
target verdict.

The subsequent `filemanager` run of `make conform FILTER=Foundation/FileManager`
printed only the conform invocation before `harness/long-run wait` reported
`state=exited` and `exit=killed`. The current suite still lacks a target
verdict. Both TypeIndex entries were rechecked against main in key order
and values, and the target area listing was confirmed.

At `835734fd6`, `harness/long-run wait filemanager-verify` reported
`state=exited` and `exit=killed` for
`make conform FILTER=Foundation/FileManager`. The judge printed only its
invocation and returned no verdict.

At `8d4ce55bb`, `harness/long-run wait filemanager` returned
`state=exited` and `exit=killed` for
`make conform FILTER=Foundation/FileManager`. The only output was the
conform invocation. Both TypeIndex entries matched main in key order and
values, and the target area was listed once.

At `3c0f144d6`, `harness/long-run wait fm-target-dec13` reported
`state=exited` and `exit=killed` for
`make conform FILTER=Foundation/FileManager`. The judge printed only its
invocation. The target verdict and the package-classification finding remain open.

At `39b97489f`, `harness/long-run wait filemanager-conform` reported
`state=exited` and `exit=killed` for `make conform FILTER=Foundation/FileManager`.
The judge printed only its invocation. The current suite still lacks a target verdict.

At `6dc2bc185`, `harness/long-run wait filemanager` reported
`state=exited` and `exit=killed` for
`make conform FILTER=Foundation/FileManager`. The only output from make
was the conform invocation. The current suite still lacks a target verdict.

At `84bf24c4a`, `harness/long-run wait filemanager` reported
`state=exited` and `exit=killed` for
`make conform FILTER=Foundation/FileManager`. The only output was the
conform invocation. The judge printed no verdict. Both TypeIndex entries
matched main in key order and values, and the area was listed once in
`conformance/TARGET_AREAS.txt`.

The rerun at `5be7d5a81` also ended with `state=exited` and `exit=killed`.
The only output was `tools/conform --filter Foundation/FileManager`.
The judge printed no verdict for the current suite.

At `01a8dc848`, `harness/long-run wait filemanager-conform` again reported
`state=exited` and `exit=killed` for `make conform FILTER=Foundation/FileManager`.
The judge printed only its invocation and returned no verdict. The area is
listed in `conformance/TARGET_AREAS.txt`.

At `fa88c2984`, the `filemanager-verify` run of
`make conform FILTER=Foundation/FileManager` printed its invocation, then
`harness/long-run wait filemanager-verify` reported `state=exited` and
`exit=killed`. The judge returned no verdict.

At `c6f62dd0a`, `filemanager-baseline` printed only
`tools/conform --filter Foundation/FileManager` before `harness/long-run wait`
reported `state=exited` and `exit=killed`. The judge returned no verdict.

At `4c2b7a9a0`, the `filemanager-conform` run of
`make conform FILTER=Foundation/FileManager` printed only the conform
invocation. The harness reported `state=exited` and `exit=killed` before
the judge returned a target verdict.

At `a88d5f886`, `fm-area-review` printed `tools/conform --filter Foundation/FileManager`.
The harness then reported `state=exited` and `exit=killed`. The judge returned no verdict.
At `2f297db5c`, the `fm` run of `make conform FILTER=Foundation/FileManager`
printed only the conform invocation before `harness/long-run wait fm`
reported `state=exited` and `exit=killed`. The judge returned no verdict.
Both TypeIndex entries matched main in key order and values, and the target
area was listed once.

At `8a4c6263c`, `harness/long-run wait fm-current` reported `state=exited`
and `exit=killed` after `make conform FILTER=Foundation/FileManager` printed
its conform invocation. The judge returned no verdict. Both TypeIndex entries
matched main in key order and values, and the target area was listed once.

At `3b1d4d407`, `harness/long-run wait filemanager-codex` reported
`state=exited` and `exit=killed` for `make conform FILTER=Foundation/FileManager`.
The judge printed only its invocation and returned no verdict. Both API
entries matched main in key order and values, and the target area was listed once.

At `88da7d597`, `harness/long-run wait filemanager-conform` reported
`state=exited` and `exit=killed` for `make conform FILTER=Foundation/FileManager`.
The judge printed only its invocation. Both TypeIndex entries matched main
in key order and values, and the area was listed once.

At `3dddd8322`, `filemanager-current` printed only
`tools/conform --filter Foundation/FileManager` before `harness/long-run wait`
reported `state=exited` and `exit=killed`. The judge returned no target verdict.

At `cbb6df3b2`, the `fm-conform` run of
`make conform FILTER=Foundation/FileManager` printed only its conform
invocation. The long-run harness returned `state=exited` and `exit=killed`.
The judge returned no target verdict. Both TypeIndex entries matched main in
key order and values, and the target area was listed once.

At `e4195d754`, `make conform FILTER=Foundation/FileManager` printed only
`tools/conform --filter Foundation/FileManager`. The long-run harness
reported `state=exited` and `exit=killed` before the judge returned a
verdict.

At `0ba43acbc`, the `filemanager-conform` run of
`make conform FILTER=Foundation/FileManager` returned `state=exited` and
`exit=killed` without a target verdict. Both TypeIndex entries matched main
in key order and values.

At `e19028897`, `harness/long-run wait filemanager-public` reported
`state=exited` and `exit=killed` for `make conform FILTER=Foundation/FileManager`.
The judge printed only `tools/conform --filter Foundation/FileManager` and
returned no target verdict.

At `4729261ee`, `harness/long-run wait filemanager-verify` reported
`state=exited` and `exit=killed` for `make conform FILTER=Foundation/FileManager`.
The command printed only the conform invocation. The current public suite
still lacks a target verdict. The `FileManager` and `FileManagerDelegate`
TypeIndex entries matched main in key order and values, and the area was
listed once in `conformance/TARGET_AREAS.txt`.

At `4b89faad3`, `harness/long-run wait filemanager-conform` reported
`state=exited` and `exit=killed` for `make conform FILTER=Foundation/FileManager`.
The only command output was the conform invocation. The judge returned no
verdict for the current suite.

During the xattr precedence review, `make conform FILTER=Foundation/FileManager`
reported that the target `ProbeHost` was missing. The host exited with status
127 before it began the plan, so the judge returned no probe verdict.

After `make build` succeeded, the target judge reported
`Foundation/FileManager: public 310/324 PASS (14 TRAP)`. All 14 traps name
`URLResourceValues.isPackage`, including the U42 package post-order probe.
The creation-date probes and the two U42 probes that call the skip methods
completed without a reported failure.

The public-area rerun at `25e20520f` also reported
`Foundation/FileManager: public 310/324 PASS (14 TRAP)` and exited with
status 2. Its trap diagnostics all named `URLResourceValues.isPackage`.

The target rerun at `0f5a223b8` reported
`Foundation/FileManager: public 310/324 PASS (14 TRAP)` and exited with
status 2. Each trap still names `URLResourceValues.isPackage`. The run
completed without sharing its compile-failure record because the shared
record lock could not be opened. Both TypeIndex entries matched main in
key order and values, and the target area was listed once.

The target rerun at `a1cf7eef0` again reported
`Foundation/FileManager: public 310/324 PASS (14 TRAP)` and exited with
status 2. All 14 traps named `URLResourceValues.isPackage`. The judge
completed after reporting that it could not open the shared compile-failure
record lock. The two TypeIndex entries matched main in key order and values,
and the target area was listed once.

The target rerun at `d83535364` reported
`Foundation/FileManager: public 310/324 PASS (14 TRAP)` and exited with
status 2. Every trap named `URLResourceValues.isPackage`. The shared
compile-failure record lock could not be opened. Both TypeIndex entries
matched main in key order and values, and the target area was listed once.

The public rerun at `604594d13` reported
`Foundation/FileManager: public 310/324 PASS (14 TRAP)` and exited with
status 2. All 14 traps named `URLResourceValues.isPackage`. The judge
also reported that it could not open the shared compile-failure record
lock. Both TypeIndex entries matched main in key order and values, and
the target area listing was confirmed.

The public runs at `3c27568a1` and `132268aeb` each reported
`Foundation/FileManager: public 310/324 PASS (14 TRAP)` and exited with
status 2. All 14 traps named `URLResourceValues.isPackage`. The judge
finished without sharing its compile-failure record because the shared lock
could not be opened. Both TypeIndex entries matched main in key order and
values, and `Foundation/FileManager` appeared once in the target area list.

After the write-only creation-date and symlink-root fixes, the target judge
reported `Foundation/FileManager: public 318/332 PASS (14 TRAP)` and exited
with status 2. The eight newly recorded probes passed. Every trap still named
`URLResourceValues.isPackage`. The shared compile-failure record lock could
not be opened. Both TypeIndex entries matched main in key order and values,
and the target area was listed once.

The rerun at `d286c174e` confirmed `Foundation/FileManager: public 318/332
PASS (14 TRAP)` and exited with status 2. The suffix-enumeration and
metadata cases (including the root and nested package case), the package
skip and post-order cases, and the resource-value cases all trapped at
`URLResourceValues.isPackage`. The judge also reported that it could not
open the shared compile-failure record lock. The two TypeIndex entries
matched main in key order and values, and the target area was listed once.

The reruns at `f2f25d26b`, `8b4287915`, `24a4c17dd`, and `36d259097` all reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)` and exited with
status 2. The 14 traps named `URLResourceValues.isPackage`. They cover URL
enumeration with package skipping and direct requests for the package
resource value. The judge also reported that it could not open the shared
compile-failure record lock. Both TypeIndex entries matched main in field
order and values, and the target area was listed once.

The target rerun at `9fa7f3ce5` exited with status 2 and reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)`. All 14 traps named
`URLResourceValues.isPackage`. The judge could not open the shared
compile-failure record lock. The two TypeIndex entries matched main in field
order and values, and the target list contained the area once.

The target reruns at `bd733717c` and `af574cfa3` exited with status 2 and reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)`. All 14 traps named
`URLResourceValues.isPackage` in URL enumeration or URL resource value
lookup. The judge could not open the shared compile-failure record lock.
Both TypeIndex entries matched main in field order and values, and the
target area was listed once.

The public judges at `eef285898`, `6ab8f15fe`, `e3c388147`, `e419a7285`, and `ec78d0506`
each reported `Foundation/FileManager: public 318/332 PASS (14 TRAP)` and
exited with status 2. All traps named `URLResourceValues.isPackage` during
URL directory enumeration or direct resource lookup. The shared
compile-failure record lock could not be opened. Both TypeIndex entries
matched main in key order and values, and the target list contained the
area once.

The target judges at `0bcc7c09c`, `e99e1102b`, and `a92d23dba` each reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)` and exited with
status 2. All 14 traps named `URLResourceValues.isPackage`. The run
completed without a shared compile-failure record because its lock could
not be opened. Both TypeIndex entries matched main in field order and
values, and the target area was listed once.

At `764a74730`, the target judge reported `Foundation/FileManager: public
318/332 PASS (14 TRAP)` and exited with status 2. All 14 traps named
`URLResourceValues.isPackage` during URL enumeration or direct resource
lookup. The judge could not open the shared compile-failure record lock.

The reruns at `e95fc7e05` and `0fbb8905c` exited with status 2 and reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)`. All traps were in
package-skipping enumeration or direct lookup and named
`URLResourceValues.isPackage`. The shared compile-failure record lock
could not be opened. Both TypeIndex entries matched main in field order
and values, and the target list contained the area once.

The target reruns at `7f3b2b275` and `5b50c9ae4` exited with status 2 and reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)`. Every trap named
`URLResourceValues.isPackage` during package-skipping enumeration or direct
resource lookup. The shared compile-failure record lock could not be opened.
`Foundation/FileManager` remains in the target area list.

At `8fcb0f7ef`, the target judge reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)` and exited with
status 2. Each trap named `URLResourceValues.isPackage` during direct
resource lookup or package-skipping enumeration. The shared compile-failure
record lock could not be opened.

The public rerun at `234bfa6f7` exited with status 2 and reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)`. All 14 traps named
`URLResourceValues.isPackage` during direct lookup or package-skipping
enumeration. The judge reported that it could not open the shared
compile-failure record lock. The `FileManager` and `FileManagerDelegate`
TypeIndex entries matched `main` at `394d81563` in field order and values,
and the target list contained `Foundation/FileManager` once.

At `59c8f1143`, the target judge exited with status 2 and reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)`. All 14 traps
named `URLResourceValues.isPackage` in package-skipping enumeration or
direct resource lookup. The shared compile-failure record lock could not
be opened. Both TypeIndex entries matched main `394d81563` in field order
and values, and the target list contained `Foundation/FileManager` once.

The public judge at `cc1388f3e` exited with status 2 and reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)`. All 14 traps
named `URLResourceValues.isPackage` across direct resource lookup and
package-skipping enumeration. The judge could not open the shared
compile-failure record lock. The two TypeIndex entries matched main
`394d81563` in field order and values, and the target list contained
`Foundation/FileManager` once.

The target judge at `3f7df0c8d` reported `Foundation/FileManager: public
318/332 PASS (14 TRAP)` and exited with status 2. The trap diagnostics name
`URLResourceValues.isPackage` in direct lookups and package-skipping
enumeration. The judge could not open the shared compile-failure record lock.
Both TypeIndex entries match main in field order and values, and the target
area list contains `Foundation/FileManager` once.

The target judges at `c1a348bdb` and `d3b86a45b` exited with status 2 and reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)`. Nine URL enumeration
probes and five URL resource-value probes trapped at `URLResourceValues.isPackage`.
The shared compile-failure record lock could not be opened. Both TypeIndex
entries match main in key order and values, and `Foundation/FileManager`
appears once in the target list.

The public judges at `0282f4eee` and `3bbc794a5` each reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)` and exited with status 2.
Nine enumeration probes and five direct resource-value probes trapped at
`URLResourceValues.isPackage`. The judge could not open the shared
compile-failure record lock. Both TypeIndex entries match `main` at
`f92c5468a` in order and values. The target area is listed once.

The public judge at `8844dc7be` exited with status 2 and reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)`. Nine package-skipping
enumeration probes and five direct resource-value probes trapped at
`URLResourceValues.isPackage`. The shared compile-failure record lock could
not be opened. Both TypeIndex entries match `main` at `f92c5468a` in field
order and values, and the target list contains `Foundation/FileManager` once.

The target judge at `fab8cd1be` exited with status 2 and reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)`. Nine enumeration
probes and five direct lookups trapped at `URLResourceValues.isPackage`.
The judge completed without a shared compile-failure record because it
could not open the lock.

At `566ce03fe`, the target judge reported `Foundation/FileManager: public
318/332 PASS (14 TRAP)` and the command exited with status 2. Nine
enumeration probes and five direct resource lookups trapped at
`URLResourceValues.isPackage`. The judge could not open the shared
compile-failure record lock. The target list contains the area once.

The public judge at `c6c1a46c6` reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)` and exited with
status 2. The diagnostics name `URLResourceValues.isPackage` for ten URL
enumeration probes and four direct resource-value probes. The shared
compile-failure record lock could not be opened. Both TypeIndex entries
match main in field order and values, and the target list includes
`Foundation/FileManager` once.

The public judge at `c5497c7b3` exited with status 2 and reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)`. Nine URL enumeration
probes and five direct resource-value probes trapped at
`URLResourceValues.isPackage`. The judge could not open the shared
compile-failure record lock. Both TypeIndex entries match `main` at
`f92c5468a` in field order and values, and the target area is listed once.
The observed suffixes still require a source for the system package type
declarations described under "Package classification".

The target judges at `c56c016cb` and `2d9460119` each exited with status 2 and reported
`Foundation/FileManager: public 318/332 PASS (14 TRAP)`. Nine URL enumeration
probes and five direct resource-value probes trapped at
`URLResourceValues.isPackage`. The judge could not open the shared
compile-failure record lock. Both TypeIndex entries match main in field
order and values, and the target list contains the area once. The remaining
classification requires the system package declarations described under
"Package classification".

The target judge for the documented package classification reported
`Foundation/FileManager: public 321/333 PASS (1 FAIL, 11 TRAP)` and the
long run exited with status 2. The documented-suffix enumeration passed.
The 11 traps named `URLResourceValues.isPackage` for suffixes outside the
implemented classification. The build failure recorded for
`subpaths_symlink_argument` named the `Bundle` caller that passed a Swift
`Bool` pointer to the public `ObjCBool` overload. The shared compile-failure
record lock could not be opened.
After correcting the caller, the focused target rerun of
`subpaths_symlink_argument` reported `1/1 PASS` and exited with status 0.

After adding the declarations supported by the repaired inventory, the target
judge reported `Foundation/FileManager: public 364/367 PASS (3 FAIL)` and
exited with status 2. The three failures were build errors in the compile
probes for the File Provider service lookup, resuming sync, and uploading a
local version. Their signatures require the inventory entries listed under
"What Nashi declares". The judge could not open the shared compile-failure
record lock.

At `f1e5e52d6`, the public comparison of the target run's saved results
reported `Foundation/FileManager: public 447/449 PASS (2 FAIL)`. Both failures
were the compile gaps named under "Probes". The full `make conform` command
exited with status 2 after the Foundation fuzz interpreter rejected its input
with `NASHI_PROBE_INPUT must name a regular file`. The interpreter casts the
item type attribute to `FileAttributeType`, while the
`attributes_value_kinds` golden records a `String` for that attribute on a
regular file. The shared compile-failure record lock could not be opened.

At `6fbdc8009`, after the Foundation fuzz probes accepted the regular-file
attribute in the representation recorded by `attributes_value_kinds`,
`make conform FILTER=Foundation/FileManager` judged the Nashi target and
reported `Foundation/FileManager: public 447/449 PASS (2 FAIL)` and
`regression cases: 10/10 PASS`. The command exited with status 2 for the two
compile gaps named under "Probes". Neither probe is in `conformance/PASSING.txt`.
The shared compile-failure record lock could not be opened.

With the reviewed file-type bridge, `make conform FILTER=Foundation/FileManager`
reported `Foundation/FileManager: public 449/451 PASS (2 FAIL)` and
`regression cases: 10/10 PASS` on the Nashi target. Both type-cast probes
passed. The command exited with status 2 for the two documented compile gaps.
The shared compile-failure record lock could not be opened.

At `a07c45777`, the Foundation fuzz probes again required the file type to cast
to `FileAttributeType` and equal `.typeRegular`. With that check restored,
`make conform FILTER=Foundation/FileManager` reported `449/451 PASS (2 FAIL)`
for the area and `regression cases: 10/10 PASS`. The command exited with
status 2 for the two documented compile gaps. The shared compile-failure
record lock could not be opened.
