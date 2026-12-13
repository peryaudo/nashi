<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSURL

Spec memo for the class `NSURL` as far as it mirrors the value type `URL` (the initializers from
a string, from a file path, from a file system representation and from a data representation;
the components; the path and resolution members; `isEqual(_:)`, `hash`, `description`, copying;
file URLs), for the constant `NSURLFileScheme`, and for the bridge between `URL` and `NSURL` in
both directions (PROMPT.md §7.6 step 2). The pinned oracle is iOS 26.2
(`oracle/ORACLE_ENV.json`).

Every statement under "Documented behavior" is an own-words summary of the cited page; nothing is
quoted. "What Apple's open source shows" summarizes the cited implementations.
"Unspecified" groups questions the sources leave open with the answers observed in
the named public probes. "What the oracle's build refused" and "Ended the process"
record the cases without goldens. The goldens of `Foundation/URL` are observations of `URL`, cited only
where an item compares the two types. Where a documented statement and a golden disagree, the
golden decides, and the statement is then marked so.

The area started as a baseline and now runs on the target.
N11 checks the keys in a secure archive. Item R9 of
`docs/spec/Foundation/NSCoding.md` covers the URL round trip through an archive.
Key-value coding belongs to `Foundation/KVC`.

The pages say how a URL is made of a string and an optional base, which RFC the parser follows,
which accessors remove percent-encoding and which do not, that `path` and `relativePath` drop a
trailing slash, that `parameterString` is always `nil` on iOS, what `resourceSpecifier` holds
with and without a network location, which file initializers look at the file system, what
`appendingPathComponent`, `appendingPathExtension`, `deletingLastPathComponent`,
`deletingPathExtension`, `standardized`, `standardizingPath` and `resolvingSymlinksInPath` do in
their plain cases, and that `URL` bridges to `NSURL` with `as`. No page gives what
`isEqual(_:)` compares, the value of `hash`, the text of `description`, whether a copy is the
same object, when each optional accessor is `nil`, which characters each constructing member
percent-encodes, what an empty string or an empty path gives, or anything about the object a
bridge hands back (its identity, its class, whether it keeps the base).

## Sources

Fetched 2026-12-07, one page at a time, more than one second apart. The developer.apple.com
reference pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [NU] | https://developer.apple.com/documentation/foundation/nsurl (overview: bridging to `URL`, the structure of a URL, the table of components, the note on parsing since iOS 17; lists of members and conformances) |
| [NUm] | the member pages under [NU] that `api-docs` lists for `NSURL`: the three `init(string:…)`, the four `fileURL(withPath:…)` and the four `init(fileURLWithPath:…)`, `fileurl(withpathcomponents:)`, `fileurl(withfilesystemrepresentation:isdirectory:relativeto:)`, `init(fileurlwithfilesystemrepresentation:isdirectory:relativeto:)`, `getfilesystemrepresentation(_:maxlength:)`, `filesystemrepresentation`, `absoluteurl(withdatarepresentation:relativeto:)`, `init(absoluteurlwithdatarepresentation:relativeto:)`, `init(datarepresentation:relativeto:)`, `datarepresentation`, `isfileurl`, `absolutestring`, `absoluteurl`, `baseurl`, `fragment`, `host`, `lastpathcomponent`, `parameterstring`, `password`, `path`, `pathcomponents`, `pathextension`, `port`, `query`, `relativepath`, `relativestring`, `resourcespecifier`, `scheme`, `standardized`, `user`, `appendingpathcomponent(_:)`, `appendingpathcomponent(_:isdirectory:)`, `appendingpathextension(_:)`, `deletinglastpathcomponent`, `deletingpathextension`, `resolvingsymlinksinpath`, `standardizingpath`, `hasdirectorypath`, `customplaygroundquicklook`, `init(scheme:host:path:)`, `init(coder:)`, and the pages of the `relativeToURL:` spellings (K2) |
| [NUx] | three member pages read only to place them outside the area: `isfilereferenceurl()`, `filepathurl`, `filereferenceurl()` |
| [FS] | https://developer.apple.com/documentation/foundation/nsurl-schemes and https://developer.apple.com/documentation/foundation/nsurlfilescheme |
| [OP] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/isequal(_:), `…/hash`, `…/description`, `…/debugdescription` |
| [CP] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/copy() and https://developer.apple.com/documentation/foundation/nscopying/copy(with:) |
| [WFT] | https://developer.apple.com/documentation/swift/working-with-foundation-types (the table of bridged value types, casting with `as`) |
| [RC] | https://developer.apple.com/documentation/foundation/referenceconvertible |
| [RFC] | RFC 3986, which [NU] names as the grammar since iOS 17: https://www.rfc-editor.org/rfc/rfc3986 |
| [SF] | Apple's open source swift-foundation, release `swift-6.4.3-RELEASE`, commit `5fa10afe2b806f979c8a888e8bdeef0b321bf33c` (Apache-2.0 with the Swift exception; the copy vendored under `ThirdParty/swift-foundation/`): https://github.com/swiftlang/swift-foundation, files `Sources/FoundationEssentials/URL/URL.swift`, `URL_Swift.swift`, `URL_Bridge.swift`, `URL_Impl.swift`, `URL_Info.swift`, `URL_Parsing.swift`, `URL_Resolution.swift`, `URLComponents.swift`, `URLComponents_ObjC.swift` |
| [CF] | Apple's open source swift-corelibs-foundation, release `swift-6.4.3-RELEASE`, commit `8ddfb630bbb581f71fba5960a821dbbd9215a70e` (Apache-2.0 with the Swift exception): https://github.com/swiftlang/swift-corelibs-foundation, file `Sources/Foundation/NSURL.swift` |
| [U] | `docs/spec/Foundation/URL.md`, the memo of the value type; its items are named `URL.md` U1 to U27 |

[NUm] were written for Objective-C and name methods by their selectors in places
(`URLWithString:encodingInvalidCharacters:` is `init(string:encodingInvalidCharacters:)`,
`fileURLWithPath:isDirectory:relativeToURL:` is `fileURL(withPath:isDirectory:relativeTo:)`,
`initWithData:relativeToURL:` on the page of `dataRepresentation` is
`init(dataRepresentation:relativeTo:)`). Several pages say "conforming to RFC 1808" and give
RFC 1808 as the resolution algorithm; [NU] says that apps linked on iOS 17 or later are parsed by
RFC 3986 instead. Probes are linked against the pinned SDK, so RFC 3986 applies, and the older
wording is read as "when the string has the hierarchical form".

## Scope

### The declarations

74 entries of `api-docs/Foundation.json` carry `"area": "Foundation/NSURL"`:

- Creating from a string (3): `init(string:)`, `init(string:encodingInvalidCharacters:)`,
  `init(string:relativeTo:)`.
- Creating a file URL (11): the class methods `fileURL(withPath:)`,
  `fileURL(withPath:isDirectory:)`, `fileURL(withPath:relativeTo:)`,
  `fileURL(withPath:isDirectory:relativeTo:)`, `fileURL(withPathComponents:)`,
  `fileURL(withFileSystemRepresentation:isDirectory:relativeTo:)`; the initializers
  `init(fileURLWithPath:)`, `init(fileURLWithPath:isDirectory:)`,
  `init(fileURLWithPath:relativeTo:)`, `init(fileURLWithPath:isDirectory:relativeTo:)`,
  `init(fileURLWithFileSystemRepresentation:isDirectory:relativeTo:)`.
- Creating from data (3) and reading it back (1): the class method
  `absoluteURL(withDataRepresentation:relativeTo:)`,
  `init(absoluteURLWithDataRepresentation:relativeTo:)`, `init(dataRepresentation:relativeTo:)`;
  `dataRepresentation`.
- Creating from parts (1): `init(scheme:host:path:)`, deprecated.
- The parts and representations (22): `absoluteString`, `absoluteURL`, `baseURL`,
  `relativeString`, `relativePath`, `resourceSpecifier`, `scheme`, `user`, `password`, `host`,
  `port`, `path`, `parameterString` (deprecated), `query`, `fragment`, `lastPathComponent`,
  `pathComponents`, `pathExtension`, `isFileURL`, `hasDirectoryPath`,
  `fileSystemRepresentation`, `getFileSystemRepresentation(_:maxLength:)`.
- The path and resolution members (8): `appendingPathComponent(_:)`,
  `appendingPathComponent(_:isDirectory:)`, `appendingPathExtension(_:)`,
  `deletingLastPathComponent`, `deletingPathExtension`, `standardized`, `standardizingPath`,
  `resolvingSymlinksInPath`.
- `customPlaygroundQuickLook` (deprecated; a compile probe only).
- The six `relativeToURL:` spellings that [NU] lists under "Initializers" (K2); the oracle's
  build refused all six ("What the oracle's build refused").
- `init(coder:)`, as [NU] lists it; its behavior is `Foundation/NSCoding`.
- Five members that have no page under [NU] and are recorded with `requirementOf` and the
  protocol's page, as `Foundation/URL` records its conformance members: `isEqual(_:)`, `hash`,
  `description`, `debugDescription` (requirements of `NSObjectProtocol` [OP]) and `copy(with:)`
  (the requirement of `NSCopying` [CP]). Their availability is the class's.
- 11 conformances: `CVarArg`, `CustomDebugStringConvertible`, `CustomStringConvertible`,
  `Equatable`, `Hashable`, `NSCoding`, `NSCopying`, `NSObjectProtocol`, `NSSecureCoding`,
  `Sendable`, `SendableMetatype`.
- `NSURLFileScheme`, kind `property` (a global constant, as `NSURLErrorKey` is recorded) [FS].

Each entry names a compile probe under `compileProbe`, except the six `relativeToURL:` spellings
that the oracle's build refused (K2, "What the oracle's build refused").

The inherited `NSURL.init()` has a separate entry under `Foundation/URLComponents`
with no assigned compile probe. The 74 entries above exclude it. This area checks
the call in `k6_init_builds`, its result in C8 and the conversion to `URL` in B9.

### Decisions taken from the pages

- The entry `NSURL` itself (kind `class`) stays the entry of `Foundation/URL`, which added it for
  `URL.ReferenceType` with `"membersTranscribed": false` and the compile probe
  `Foundation/URL/compile_URL_reference_type`; this area adds members and leaves that entry as it
  is, as `Foundation/NSNumber` left the class entry of `Foundation/NumberFormatter`.
- Availability is as each page gives it. From iOS 2.0: the class, `init(string:)`,
  `init(string:relativeTo:)`, `fileURL(withPath:)`, `fileURL(withPath:isDirectory:)` and their
  initializers, `init(scheme:host:path:)`, `init(coder:)`, `isFileURL` and the parts other than
  the three path-component properties, `standardized`, `NSURLFileScheme`. From 4.0:
  `lastPathComponent`, `pathComponents`, `pathExtension`, `fileURL(withPathComponents:)`,
  `appendingPathComponent(_:)`, `appendingPathExtension(_:)`, `deletingLastPathComponent`,
  `deletingPathExtension`, `resolvingSymlinksInPath`, `standardizingPath`. From 5.0:
  `appendingPathComponent(_:isDirectory:)`. From 7.0: the three file-system-representation
  members and `fileSystemRepresentation`. From 8.0: `customPlaygroundQuickLook`. From 9.0: the
  `relativeTo:` file forms, the three data-representation creators, `dataRepresentation`,
  `hasDirectoryPath`. From 17.0: `init(string:encodingInvalidCharacters:)`.
- Deprecated: `parameterString` (iOS 13.0) and `init(scheme:host:path:)` (iOS 9.0), both
  deprecated on the pinned runtime and recorded with `deprecated: true` and `deprecatedAt`;
  `customPlaygroundQuickLook`, deprecated without a version and announced for removal from
  Swift, recorded with `deprecated: true` and no `deprecatedAt`, as `URL.customPlaygroundQuickLook`
  is. Unlike the members of `URL`, no member of `NSURL` is marked deprecated from 27.3 on its
  page.
- [NU] has two pages each for `init(string:relativeToURL:)` (the same signature, one declared
  `convenience`) and `init(dataRepresentation:relativeToURL:)` (the same declaration twice). One
  entry is kept for each (the `convenience` one for the first), as `Foundation/NSDictionary` did
  for `init(contentsOfURL:)`.
- The declarations are kept as the pages spell them: `convenience` where the page has it
  (`init(string:)`, `init(string:encodingInvalidCharacters:)`, `init(scheme:host:path:)`),
  `@NSCopying` on `port`, `class func` on the factory methods, the internal parameter names.
  The factory methods and the members that derive a URL are declared to return `URL` or `URL?`,
  the value type, not `NSURL`; `port` is an `NSNumber?`.
- [NU] lists `Copyable` and `Escapable` (what every type has), `NSItemProviderReading` and
  `NSItemProviderWriting` (item providers), `NSPasteboardReading` and `NSPasteboardWriting`
  (AppKit) and `QLPreviewItem` (Quick Look) among the conformances. None is an entry.

### Not in this area

- Everything of [NU] that `URL` does not mirror and that reads the device's file system or
  sandbox: resource values (`resourceValues(forKeys:)`, `getResourceValue(_:forKey:)`, the
  setters and the cache members, `URLResourceKey`), `checkResourceIsReachableAndReturnError(_:)`,
  bookmarks and alias files with their three option sets, the security-scope pair, the
  promised-item members, the pasteboard members, `appendingPathComponent(_:conformingTo:)` and
  `appendingPathExtension(for:)` (types of UniformTypeIdentifiers).
- File reference URLs: `isFileReferenceURL()`, `fileReferenceURL()`, `filePathURL` [NUx]. `URL`
  has no such members, and a file reference names a file by an identifier of the volume.
- `NSURLComponents` and `NSURLQueryItem` belong to `Foundation/URLComponents`.
- `URL` itself: `Foundation/URL`. Here it appears as the type of bases and results and as the
  other side of the bridge. `Data`, `NSNumber` and `NSString` appear as the types of arguments
  and results.
- Secure coding support and decoding a URL from an archive belong to
  `Foundation/NSCoding`. Key-value coding belongs to `Foundation/KVC`.
- `CFURL` and toll-free bridging [NU]: Core Foundation.
- Loading the contents of a URL: `URLSession` and the initializers of other classes that take a
  URL.

## Documented behavior

### The class and the bridge

- D1. An `NSURL` is a string together with an optional base URL against which the string is
  resolved. It is absolute when the string is fully resolved without a base and relative
  otherwise [NU].
- D2. In Swift the class bridges to the value type `URL`; the class is for code that needs
  reference semantics [NU]. `URL` and `NSURL` are one row of the table of bridged pairs, a value
  of one is converted to the other with `as`, and the importer replaces the class with the value
  type in imported signatures [WFT]. Every `ReferenceConvertible` type is hashable and equatable
  and has the two description properties [RC].
- D3. For apps linked on iOS 17 or later the class parses by RFC 3986, the same rules as
  `NSURLComponents`, and percent-encodes (in the host, IDNA-encodes) characters that are not
  valid before deciding whether the string is a URL; earlier it parsed by RFC 1738, 1808 and
  2732 [NU], [NUm `init(string:)`].
- D4. The table of [NU] for `https://johnny:p4ssw0rd@www.example.com:443/script.ext;param=value?query=value#ref`:
  scheme `https`, user `johnny`, password `p4ssw0rd`, host `www.example.com`, port 443, path
  `/script.ext`, path extension `ext`, path components `/` and `script.ext`, parameter string
  `param=value`, query `query=value`, fragment `ref`. The rows for the path, its components and
  the parameter string predate D17 (see D17 and item P6).

### Creating from a string

- D5. `init?(string:)` gives `nil` for a string that is malformed (after the encoding of D3)
  [NUm].
- D6. `init?(string:encodingInvalidCharacters:)`: with `true` the string is encoded as in D3 and
  the result is `nil` only if it is still not a URL; the overview adds that with `false` every
  character is left as it is and a string that is not strictly valid gives `nil` [NUm], [NU].
- D7. `init?(string:relativeTo:)` reads the string relative to the base and is the designated
  initializer of the class; a malformed string gives `nil`. The page's use: a directory URL with
  a trailing slash as the base and a file name as the string [NUm].

### Creating a file URL

- D8. The path given to the `fileURL(withPath:…)` and `init(fileURLWithPath:…)` forms should be
  a valid system path and "must not be" empty; a path that starts with a tilde has to be expanded
  by the caller first; a relative path is taken relative to the current working directory
  [NUm `fileurl(withpath:)`, `init(fileurlwithpath:isdirectory:)`]. The pages do not say what an
  empty path or an unexpanded tilde does (F3, F4).
- D9. The forms without `isDirectory:` take the path for a directory when it ends in a slash;
  otherwise they look at the file system, append a slash when the path exists and is a
  directory, and take a path that does not exist for a file [NUm `fileurl(withpath:)`,
  `init(fileurlwithpath:)`]. The `relativeTo:` forms without `isDirectory:` cost one file system
  access that the forms with it avoid [NUm `fileurl(withpath:relativeto:)`].
- D10. `isDirectory:` says whether the path is treated as a directory when relative path
  components are resolved against it [NUm `fileurl(withpath:isdirectory:)`].
- D11. `init(fileURLWithPath:)` and `init(fileURLWithPath:isDirectory:)` are said to equal
  `init(scheme:host:path:)` with the scheme `NSURLFileScheme`, no host and the path [NUm].
  `NSURLFileScheme` names the scheme of a URL that points to a file on a mounted volume [FS];
  its text is not given (F9).
- D12. `fileURL(withPathComponents:)` joins the components with forward slashes and returns an
  optional [NUm].
- D13. The two file-system-representation creators take a NUL-terminated C string; a relative
  path is relative to the current working directory; `isDirectory` says whether the last part is
  a directory; the base must be a file URL and is ignored when the path is absolute [NUm].

### Creating from data

- D14. `init(dataRepresentation:relativeTo:)` makes a URL from the bytes and a base;
  `init(absoluteURLWithDataRepresentation:relativeTo:)` and the class method
  `absoluteURL(withDataRepresentation:relativeTo:)` make an absolute one. Bytes that are not a
  legal URL string in ASCII "may not behave as expected" [NUm]. None is failable (E1).
- D15. `dataRepresentation` is the bytes the URL was made from when it was made by
  `init(dataRepresentation:relativeTo:)`, and otherwise the UTF-8 bytes of `relativeString`
  [NUm].

### Creating from parts

- D16. `init?(scheme:host:path:)` (deprecated since iOS 9.0 in favor of `NSURLComponents`)
  percent-encodes the host and the path itself. The host may be `nil` or empty; a path that
  starts with a tilde must be expanded first [NUm].

### The parts

- D17. `parameterString` is deprecated: on iOS it is always `nil`, and `path` holds the whole
  path including a `;` and what follows it [NUm `parameterstring`, deprecation summary]. The
  older text of `path` (it ends before an unencoded semicolon) and the rows of D4 describe the
  behavior before that.
- D18. Percent-encoding is removed in `host`, `user`, `path`, `lastPathComponent`,
  `pathExtension` and each element of `pathComponents`. It is kept in `password`, `query`,
  `fragment`, `relativePath`, `relativeString`, `resourceSpecifier`, `scheme` and (while it
  existed) `parameterString` [NUm, each page]. Note the pair: `user` is decoded, `password` is
  not; `path` is decoded, `relativePath` is said not to be.
- D19. `scheme`, `user`, `password`, `host`, `port`, `path`, `query`, `fragment`,
  `parameterString`, `relativePath` and `standardized` are `nil` when the URL "does not conform
  to RFC 1808" [NUm]; see "Sources" for how that is read. Which strings count is P1.
- D20. `path`: the leading slash after the authority belongs to the path
  (`http://www.example.com/index.html` has `/index.html`); a trailing slash is removed; for a
  file URL the value suits `FileManager` [NUm `path`]. `relativePath` is the path without
  resolving against the base, also without a trailing slash, and equals `path` for an absolute
  URL [NUm `relativepath`].
- D21. `pathComponents` of `file:///directory/directory%202/file` is `/`, `directory`,
  `directory 2`, `file`. `lastPathComponent` of `file:///path/to/file` is `file`.
  `pathExtension` of `file:///path/to/file.txt` is `txt`, and is `nil` when `path` is `nil`
  [NUm].
- D22. `port` is the port number as an `NSNumber` (8080 for `http://www.example.com:8080/index.php`)
  [NUm]. `host` of `http://www.example.com/index.html` is `www.example.com`; `user` of
  `ftp://username@www.example.com/` is `username`; `password` of
  `http://username:password@www.example.com/index.html` is `password`; `query` of
  `http://www.example.com/index.php?key1=value1&key2=value2` is `key1=value1&key2=value2`;
  `fragment` of `http://www.example.com/index.html#jumpLocation` is `jumpLocation` [NUm].
- D23. `scheme` of `http://www.example.com/index.html` is `http`. The whole URL is the scheme, a
  colon and `resourceSpecifier` [NUm `scheme`]. `resourceSpecifier` of
  `http://www.example.com/index.html?key1=value1#jumplink` is everything after the colon; for a
  URL without a network location it is "only the path", with `file:///file.txt` giving
  `/file.txt` [NUm `resourcespecifier`] (P7: the two sentences of the scheme page and this one
  disagree for `file:///file.txt`).
- D24. `absoluteString` is the string resolved against the base; `absoluteURL` is a URL for the
  same resource that is absolute, and a copy of the receiver when the receiver already is
  [NUm]. `baseURL` is `nil` for an absolute URL [NUm]. `relativeString` is the relative portion
  and equals `absoluteString` for an absolute URL [NUm].
- D25. `isFileURL` is `true` when the scheme is `file` [NUm]. `hasDirectoryPath` says whether the
  path of the URL string denotes a directory and does not look at the resource [NUm].
- D26. `fileSystemRepresentation` is the path as a NUL-terminated C string that lives as long as
  an autoreleased object would. `getFileSystemRepresentation(_:maxLength:)` writes it into a
  buffer of the given size and answers whether the URL could be converted [NUm].

### The path and resolution members

- D27. `appendingPathComponent(_:)` and `appendingPathComponent(_:isDirectory:)` put one slash
  between the receiver and the component unless the receiver ends in one, the component starts
  with one, or the receiver is the empty string. The component is given unencoded. With
  `isDirectory: true` a slash follows the component. Without the flag, for a file URL and a
  component that does not end in a slash, the file system may be consulted to decide [NUm].
- D28. `appendingPathExtension(_:)` inserts a period and the extension, after removing trailing
  slashes of the receiver [NUm].
- D29. `deletingLastPathComponent`: the root path gives a copy of the receiver; a URL with one
  path component gives "the empty string" [NUm] (A5: what the URL of an empty path is).
  `deletingPathExtension`: the root path gives a copy; only the last of several extensions is
  removed [NUm].
- D30. `standardized` is a new URL whose path has its `.` and `..` segments removed [NUm].
- D31. `standardizingPath` and `resolvingSymlinksInPath` act on `file` URLs only and give a copy
  of the receiver otherwise. `standardizingPath` may expand an initial tilde, reduce `//` and
  `/./` to one separator, resolve `..` in absolute paths through the file system and leave it in
  relative ones, and drop an initial `/private` when the result still names an existing item.
  `resolvingSymlinksInPath` gives a copy when the path has no symbolic link, keeps links it
  cannot resolve, and drops `/private` on the same condition [NUm].

### Equality, hash, description, copying

- D32. `isEqual(_:)` defines equality for a class; `nil` is equal to nothing; equal objects have
  equal `hash` values [OP]. `description` is a text for the object, and `debugDescription` is by
  default the same text [OP]. No page says what any of them is for `NSURL` (Q, T).
- D33. `copy()` returns what `copy(with:)` returns; the zone is ignored; a copy of an object
  without a mutable form is "determined by the class" [CP]. `NSURL` has no mutable form.

## What Apple's open source shows

These statements describe the open-source implementations. [SF] is the
source of `URL` and of its bridge, including the branches that are compiled only into Apple's
framework; [CF] is the `NSURL` of the Linux toolchain, a different implementation from the
framework's. Each statement is restated as an item below and decided by its golden.

- S1. [SF] bridges `URL` to `NSURL` through an object it creates once per stored URL and keeps,
  guarded by a lock, so that one `URL` value, copies of it included, hands out the same `NSURL`
  each time (B2).
- S2. [SF] bridges an `NSURL` to `URL` without a failure path: the conditional bridge always
  succeeds (B4). An `NSURL` is hashed as an `AnyHashable` through its `URL` value (B6).
- S3. [SF]'s value type compares the relative string and then the base, and hashes the relative
  string alone, with a comment that the class historically hashed that string only (Q2, Q5).
- S4. [SF]'s `description` is the relative string, followed by the base's description after a
  separator of two hyphens between spaces when there is a base; a `data` URL longer than 128
  bytes is shortened to its first 120 and last 8 bytes around an ellipsis of three periods
  between spaces. `debugDescription` is the same text. [CF]'s `description` has the same two
  forms without the shortening (T1 to T4).
- S5. [SF]'s wrappers around `NSURL` return `nil` from the string initializers of `URL` for an
  empty string before asking the class, and replace an empty file path by `.` before asking the
  class (C1, F3).
- S6. [CF]'s `isEqual(_:)` answers `false` for an object that is not an `NSURL`, and its
  `fileSystemRepresentation` ends the process when the URL cannot be expressed as a path (Q4,
  G3).

## Means of observation

What a probe needs in order to record these behaviors on both platforms; nothing here is a
statement about Apple's behavior.

- **Record Swift values only.** `Bool`, `Int`, `String`, arrays and string-keyed dictionaries of
  them. Never hand an `NSURL`, a `URL`, an `NSNumber`, an `NSString`, `Data` or a value of type
  `Any` to the recorder. A URL is recorded as its `relativeString`, its `absoluteString` and
  whether `baseURL` is `nil` (and, where an item asks, the base's `absoluteString`); `port` as
  `?.intValue`; `Data` as an array of `Int` byte values.
- **Optionals.** Every optional accessor is recorded so that `nil` and the empty string differ:
  a `Bool` "is nil" under its own key, then the string.
- **Both types on one input.** Where an item compares `NSURL` with `URL`, the probe records the
  value from each type under its own key and never only the comparison, so that either side can
  be judged alone.
- **Hash values** are recorded as equalities between two hashes, never as numbers.
- **Identity** is observed with `===` on two objects that are both alive at that point; every
  object whose identity matters is kept in a constant to the end of the probe.
- **Class** of a result is recorded only through `is` or `isKind(of:)` with `NSURL`, never
  through `type(of:)` or a class name.
- **Paths.** Made-up text (`/nashi/…`). The members that may look at the file system
  (D9, D27, D31) are given `/`, which is a directory on both sides, or a path under
  `/nashi-probe-absent`, which exists on neither. A relative or empty path is resolved against
  the process's working directory, which differs per machine: such probes record only
  `relativeString`, `relativePath` and whether a base exists, never an absolute text.
- **C strings.** A file system representation is recorded as the `String` decoded from the
  bytes up to the first NUL and as the count of those bytes; a buffer is allocated by the probe
  with a known size and filled with a nonzero byte first, so that an untouched buffer shows.
- **Text outside ASCII** is written in the probe with `\u{...}` escapes and recorded as the
  string and as the array of its UTF-16 code units.
- **May end the process.** Items so marked may raise an Objective-C exception, which Swift
  cannot catch, or trap. Each such call is alone in its probe, made after every other value of
  the case has been recorded. A case that ends the oracle's process is recorded under "Ended
  the process" by its precondition and its bounding probes only.
- **Archive keys.** N11 reads the archive as a property list and records the sorted keys
  of each dictionary with a `$class` entry in `$objects`.
- **Building on Linux.** A baseline probe is built on Linux against the toolchain's Foundation
  ([CF]), which may lack or spell differently some members (`init(string:encodingInvalidCharacters:)`,
  the return types of the factory methods, `customPlaygroundQuickLook`); that is found by
  building, not from this memo, and a probe that fails or does not build there is recorded, not
  fixed. On the area's Linux run after the oracle's fourth run, 180 of the 632 public probes
  fail there (`docs/known-gaps.md`): 89 do not build (among them every probe of
  `init(scheme:host:path:)`, `init(string:encodingInvalidCharacters:)`, `NSURLFileScheme` and
  the class method `fileURL(withPath:)`), 9 end the host's process by a signal (the empty path,
  `f3_init_empty` among them), and the rest record other values than the goldens.
- An item is a group for reference, not one behavior. Each case an item lists (one input, one
  member) is a behavior with an answer of its own.

## What the oracle's build refused

The oracle's first build of this area (PROMPT.md §7.2 step 1) refused these spellings. Each is a
fact of the compiler, not of the pages, and the compiler decides what source can use.

- `init(string:relativeToURL:)`, `init(fileURLWithPath:relativeToURL:)`,
  `init(fileURLWithPath:isDirectory:relativeToURL:)`,
  `init(fileURLWithFileSystemRepresentation:isDirectory:relativeToURL:)`,
  `init(dataRepresentation:relativeToURL:)` and
  `init(absoluteURLWithDataRepresentation:relativeToURL:)`: each is refused as obsoleted in
  Swift 3 and renamed to the spelling with `relativeTo:`, which has an entry of its own. They are
  unavailable, not deprecated. The six entries carry `null` availability for every platform,
  `"deprecated": false`, and no compile probe, the form `Foundation/NSDictionary` uses for
  `init(contentsOfURL:)`; their compile probes were removed and no probe calls them.

## Unspecified: confirm with a probe

Unless an item says otherwise, "the standard readings" of a URL are `relativeString`,
`absoluteString`, whether `baseURL` is `nil`, `scheme`, `host`, `path`, `query`, `fragment`.

### K: what the compiler decides

- K1. Whether each declaration of `api-docs` builds as written: one compile probe per entry
  binding the member to its documented type (a key path for a property, a function type for a
  method or initializer, a generic constraint for a conformance). In particular: that the
  factory methods and deriving members return `URL` and `URL?` and not `NSURL`; that `port` is
  `NSNumber?`; that `absoluteString` is `String?` while `relativeString` is `String`; that
  `fileSystemRepresentation` is a non-optional `UnsafePointer<CChar>`.
  Answer: every entry with a compile probe builds as written (the 68 `compile_NSURL_` probes);
  the six of K2 do not.
- K2. Whether the six `relativeToURL:` spellings build:
  `init(string:relativeToURL:)`, `init(fileURLWithPath:relativeToURL:)`,
  `init(fileURLWithPath:isDirectory:relativeToURL:)`,
  `init(fileURLWithFileSystemRepresentation:isDirectory:relativeToURL:)`,
  `init(dataRepresentation:relativeToURL:)`,
  `init(absoluteURLWithDataRepresentation:relativeToURL:)`. Their pages have a declaration and no
  text, the form of the `contentsOfURL:` pages that the oracle's build refused for `NSDictionary`
  and `NSArray` (those memos, "What the oracle's build refused"); nothing is known for `NSURL`.
  Each spelling is alone in a compile probe of its own, so that the build answers it; a refused
  spelling is then recorded under a section "What the oracle's build refused", its entry given
  `null` availability and no compile probe. No run probe calls these spellings.
  Answer from the oracle's build: all six are refused, each renamed to its `relativeTo:`
  spelling (see "What the oracle's build refused").
- K3. Whether the deprecated members build with a warning only: `parameterString`,
  `init(scheme:host:path:)`, `customPlaygroundQuickLook`.
  Answer: all three build (their compile probes have goldens); a warning is not recorded.
- K4. Whether `NSURL` can be used where `Sendable`, `Hashable`, `Equatable` and `CVarArg` are
  required (a generic function constrained to each), and whether `==` between two `NSURL`
  values and `NSURL` as a `Set` element and `Dictionary` key build.
  Answer: all build (`k4_` probes and the conformance compile probes).
- K5. Which casts the compiler accepts without `!` or `?`: `url as NSURL`, `nsurl as URL`,
  `url as AnyObject`, and whether `nsurl as? URL` and `url as? NSURL` build (with or without a
  warning that they always succeed). Each alone in a compile probe.
  Answer: all five build (`k5_` probes); both conditional casts give a non-`nil` value.
- K6. Whether `NSURL()` (the inherited `init()`) builds; if it does, C8 runs it.
  Answer: it builds (`k6_init_builds`), so C8 runs.

### N11. Secure archive keys

Archiving `b/c` relative to `https://example.com/a/` produces two object
dictionaries with a `$class` entry (`n11_archive_keys`). Archiving
`https://example.com/a/b` without a base produces one
(`n11_archive_keys_no_base`). Every such dictionary has exactly the keys
`$class`, `NS.base` and `NS.relative`. The probes establish that `NS.base`
is present even without a base. They do not record its stored value.

### C: creating from a string

Oracle answers for C2–C7:

- C2 and C3. The two parsers agree on the paired cases (`c2_*`), including the accepted
  bracketed `::g`, refused space in a host, and escaping a second hash. The ten
  `c3_*_domain` arrays give the accepted strings by component for both parsing modes.
- C4. Both modes admit empty text. Strict parsing refuses the five other cases.
  Encoding repairs them, including encoding the percent in the existing escape next
  to a space (`c4_escape_beside_space_true`, `c4_*_false`, `c4_*_true`).
- C5 and C6. A scheme discards the base. A nested base becomes absolute. The base
  without a scheme gives `///a/c` and invalid text still fails (`c5_*`). The base
  compares equal to its original value (`c6_base_kept_by_value`).
- C7. All four opaque URLs retain the scheme and specifier and standardize to the
  same text. Their path properties are nil (`c7_*`). This contradicts D19 for
  the scheme and standardized URL.

- C1. `NSURL(string: "")`: `nil`, or an object whose `relativeString` is empty (S5 suggests the
  class and the value type differ here; `URL(string: "")` is `nil`). If an object: its standard
  readings, `path` (`nil` or empty), `isEqual` to a second one. Also `NSURL(string: "",
  relativeTo: base)` with `base` `http://example.com/a/b?q#f`: `nil` or an object, and if an
  object its `absoluteString` (RFC 3986 section 5.2.2 gives `http://example.com/a/b?q`).
  Answer: an object (`c1_empty_string`): `relativeString` and `absoluteString` are `""`, no base,
  `scheme`, `host`, `path`, `query`, `fragment` are all `nil`, and it `isEqual` a second one.
  With the base (`c1_empty_string_relative_to_base`): an object whose `absoluteString` is the
  whole base, `http://example.com/a/b?q#f`, fragment included, not RFC 3986's result, while its
  `fragment` is `nil`, `query` `q` and `path` `/a/b`. So the cases of A2, T2 and B9 that use the
  object of C1 apply.
- C2. Agreement with `URL` on what is rejected and how accepted text is rewritten, for the
  inputs of `URL.md` U1: a space in the path and in the host, a newline, non-ASCII text in the
  path, the query, the fragment and the host, a lone `%`, `%zz`, a second `#`, an unclosed
  bracket, brackets in the path, a scheme starting with a digit, a port that is not a number, a
  malformed IPv6 literal, existing escapes in upper and lower case. For each: whether the result
  is `nil`, and `absoluteString`, from `NSURL(string:)` and from `URL(string:)`.
- C3. The domain of single characters is recorded whole, because no stated rule generates which
  characters each component accepts, encodes or rejects: for every code point U+0001 to U+007F
  placed (a) in the path of `http://example.com/a<c>b`, (b) in the query of
  `http://example.com/?a<c>b`, (c) in the fragment of `http://example.com/#a<c>b`, (d) in the
  host of `http://a<c>b.example/`, (e) in the user of `http://a<c>b@example.com/`: whether
  `NSURL(string:)` is `nil` and otherwise its `absoluteString`, one array of 127 entries per
  position; and the same five arrays for `init(string:encodingInvalidCharacters: false)`.
- C4. `init(string:encodingInvalidCharacters:)`: with `true` and with `false` for a space in the
  path, a lone `%`, an existing escape beside a space (whether the `%` of the escape is encoded
  again), a non-ASCII host, brackets in the path, and the empty string.
- C5. `init(string:relativeTo:)`: an absolute string with a base (whether `baseURL` is kept or
  `nil`, and `relativeString`); a `nil` base; a base that is itself relative with a base of its
  own (whether `baseURL` is that relative URL or its absolute form: record
  `baseURL?.relativeString` and `baseURL?.baseURL == nil`); a base without a scheme; an invalid
  string with a valid base.
- C6. Whether the object keeps the base it was given by identity or by value: `NSURL(string:
  "c", relativeTo: b)!.baseURL == b` (a `Bool`; the base is a `URL`, so identity cannot be asked).
- C7. A string with a scheme and nothing hierarchical: `mailto:user@example.com`,
  `urn:isbn:0451450523`, `data:,hello`, `tel:+1-555-0100`: every optional part as "is nil" and
  text, `resourceSpecifier`, `path`, `pathComponents`, `lastPathComponent`, `pathExtension`,
  `standardized` (`nil` or a URL).
- C8. `NSURL()`, if K6 builds: `relativeString`, `absoluteString` ("is nil" first), `path`,
  `isEqual` to `NSURL(string: "")` when C1 gives an object. May end the process; each reading
  alone in its probe.
  Answer: `NSURL()` returns an object. Its relative and absolute strings are both `""`
  (`c8_init_relativeString`, `c8_init_absoluteString`). Its path is `nil` (`c8_init_path`).
  It compares equal to `NSURL(string: "")!` (`c8_init_isEqual_empty`).

### F: file URLs

Oracle answers for F1–F12 in addition to the individual cases below:

- F1–F2. The file readings agree across the object, factory and bridges (`f1_*`).
  False drops the final slash, true keeps even two. The path loses just one of
  those two (`f2_*`).
- F4–F7. The tilde stays literal. Relative paths have a base, which for `f5_relative_path`
  is a file directory. An absolute path drops the supplied base, and resolution
  replaces the last segment of a file base and keeps a directory base. HTTP bases
  work too (`f4_*`, `f6_*`). Root stays a directory and absent paths follow
  their final slash (`f7_*`).
- F9–F11. The scheme constant is `file` (`f9_*`). Empty arrays give nil, empty
  components disappear, and a separate final slash denotes a directory while
  a slash on the final name does not (`f10_*`). The C forms take relative and
  absolute paths as in F6, even accepting an HTTP base despite D13
  (`f11_init_relative_http_base`, `f11_*_absolute_with_base`, `f11_*_relative_file_base`).
- F12. The file scheme is case insensitive and can be inherited. A slash or final
  dot segment denotes a directory, an encoded slash and missing path do not, and
  an empty reference inherits the base directory bit (`f12_*`).

- F1. `fileURL(withPath:isDirectory:)` and `init(fileURLWithPath:isDirectory:)` on the same
  inputs give the same standard readings (`/nashi/a b`, `false`; `/nashi/dir`, `true`), and
  both agree with `URL(fileURLWithPath:isDirectory:)`. For each: `absoluteString`, `path`,
  `hasDirectoryPath`, `isFileURL`, `host` ("is nil" and text), `scheme`.
- F2. The flag against the text: `isDirectory: true` with a path that already ends in a slash
  (one slash or two), `isDirectory: false` with a path that ends in a slash (kept or removed):
  `absoluteString`, `hasDirectoryPath`, `path`.
- F3. The empty path, which D8 forbids: `NSURL(fileURLWithPath: "", isDirectory: false)` and
  `true`, and `NSURL.fileURL(withPath: "")`. May end the process; each alone in its probe,
  recording `relativeString`, `relativePath` and whether a base exists. The open answers: the
  process ends; `./` or `.` relative to the working directory, as `URL` gives; an empty
  relative string.
  Answer: the two initializers with `isDirectory:` give an empty relative string, a `nil`
  `relativePath` and no base (`f3_empty_not_directory`, `f3_empty_directory`), and so does
  `init(fileURLWithPath: "")` without the flag (`f3_init_empty`). The simulator thus returns an
  object where D8 forbids the empty path. `NSURL.fileURL(withPath: "")` ended the process (see
  "Ended the process"); on the nearest other input, `NSURL.fileURL(withPath: ".")`, the result
  has the relative string `./`, the relative path `.` and a base (`f3_class_dot`).
- F4. A path starting with a tilde, unexpanded: `~/x` and `~` with `isDirectory: false`:
  `relativeString`, `relativePath`, whether a base exists (expanded to a home directory, or
  kept as a relative path named `~`).
- F5. A relative path: `a/b` with `isDirectory: false` and no base: `relativeString`,
  `relativePath`, whether `baseURL` is `nil`, whether `baseURL?.isFileURL` and
  `baseURL?.hasDirectoryPath` (D8 says relative to the working directory; whether as a base or
  resolved into the string is open).
- F6. The `relativeTo:` forms: `b/c` against a directory base `file:///nashi/a/`, against a file
  base `file:///nashi/a` (whether the base's last component is replaced), against an `http`
  base, against `nil`; an absolute path with a base (whether the base is dropped: `baseURL ==
  nil`); each with `isDirectory:` given. `relativeString`, `absoluteString`, the base's
  `absoluteString`.
- F7. The forms without `isDirectory:` (D9): `/` (exists, a directory: a trailing slash once or
  twice), `/nashi-probe-absent/x` (absent: no slash), `/nashi-probe-absent/x/` (ends in a slash:
  kept), for `fileURL(withPath:)`, `init(fileURLWithPath:)`, `fileURL(withPath:relativeTo:)`
  and `init(fileURLWithPath:relativeTo:)` with a `nil` base.
- F8. Which characters of a path each file initializer percent-encodes: the domain is recorded
  whole, as in C3. For every code point U+0001 to U+007F as `<c>` in `/nashi/a<c>b` given to
  `init(fileURLWithPath:isDirectory: false)`: `absoluteString`, one array of 127 entries; and
  for `<c>` = `/` whether the path gains a component. Further single cases: an existing escape
  (`/nashi/a%20b`: the `%` encoded again or not), non-ASCII composed and decomposed
  (`\u{E9}` against `e\u{301}`: the bytes encoded), dot segments and doubled slashes (kept or
  resolved), a NUL inside the Swift string (may end the process; alone).
  Answer for the NUL: the process goes on, and the object's `absoluteString` is `nil`
  (`f8_nul_inside`).
  The domain is recorded for the other creators too, and whether they share the set of
  `f8_domain` is read from the goldens: `fileURL(withPathComponents:)` with `<c>` inside a
  component (`f10_domain`, U+0001 to U+007F), and the two file-system-representation creators
  (`f11_init_domain_ascii`, `f11_class_domain_ascii`: bytes 0x01 to 0x7F; `f11_init_domain_high`,
  `f11_class_domain_high`: bytes 0x80 to 0xFF, which may end the process; the domain of a C
  string is bytes, not code points). U+0000 for the string-taking members is probed alone, each
  as a call that may end the process: `c3_path_string_nul`, `c3_path_encoding_false_nul`,
  `c3_path_encoding_true_nul`, `a1_nul`, `a4_nul`, `x2_nul`.
  Answer (fourth run): the three domains equal that of `f8_domain` entry for entry.
  `fileURL(withPathComponents:)` (`f10_domain`) and both creators from a C string
  (`f11_init_domain_ascii`, `f11_class_domain_ascii`) percent-encode U+0001 to U+0020,
  `" # % ; < > ? [ \ ] ^`, U+0060, `{ | }` and U+007F and keep every other byte, none `nil`. Every
  byte 0x80 to 0xFF ends no process and is percent-encoded as that byte
  (`f11_init_domain_high`, `f11_class_domain_high`: `file:///na%80b` to `file:///na%FFb`).
  Answer for U+0000 (fourth run): no call ends the process. `NSURL(string:)` and
  `init(string:encodingInvalidCharacters: true)` give `http://example.com/a%00b`
  (`c3_path_string_nul`, `c3_path_encoding_true_nul`); with `false` the result is `nil`
  (`c3_path_encoding_false_nul`). `appendingPathComponent("a\u{0}b", isDirectory: false)` on
  `http://example.com/a` gives `http://example.com/a/a%00b` (`a1_nul`),
  `appendingPathExtension("t\u{0}xt")` on `http://example.com/a/b` gives
  `http://example.com/a/b.t%00xt` (`a4_nul`), and `init(scheme:host:path:)` with the path
  `/a\u{0}b` gives `http://example.com/a%00b` (`x2_nul`).
- F9. `NSURLFileScheme`: its text; whether `NSURL(fileURLWithPath: "/nashi/a", isDirectory:
  false).scheme == NSURLFileScheme`.
- F10. `fileURL(withPathComponents:)`: `["/", "nashi", "a b"]`, `["nashi", "a"]` (no leading
  root: relative, and to what), `["/"]`, `[]` (`nil`, or a URL), a component holding a slash
  (`["/", "a/b"]`), an empty component among others, a last component ending in a slash or
  equal to `/` (`hasDirectoryPath`). For each: "is nil", `relativeString`, `path`,
  `pathComponents`. The forms with a relative result record only `relativeString`,
  `relativePath` and whether a base exists.
- F11. The file-system-representation creators: `"/nashi/a b"` as a C string with
  `isDirectory` `false` and `true`; UTF-8 bytes of non-ASCII text; a relative C string with a
  file base and with an `http` base (D13 says the base must be a file URL); an absolute C
  string with a base (D13: ignored); the class method and the initializer on the same input.
  Bytes that are not UTF-8 may end the process; alone.
  Answer for those bytes: the process goes on; the byte is percent-encoded
  (`f11_init_invalid_utf8`: `file:///n%FF`).
- F12. `isFileURL`: an upper-case scheme (`FILE:///a`), a scheme inherited from a file base
  (`NSURL(string: "b", relativeTo: fileBase)`), no scheme, a scheme that starts with `file`
  (`filex:///a`). `hasDirectoryPath`: a path ending in `/`, in `/.`, in `/..`, in `%2F`, the
  root, no path, an empty reference against a directory base. Each also read from the `URL` of
  the same text.

### P: the parts

Oracle answers for P1–P12:

- P1–P4. Missing HTTP path gives empty path properties and an empty array. Empty
  user, password, host, query and fragment can be present (`p1_no_path`,
  `p1_all_empty`). Decoding precedes splitting, including encoded slashes and
  NUL. Invalid UTF-8 gives nil for the affected property, including all path
  properties for a bad path (`p2_*`). The path keeps the root and internal
  separators. Both path readings drop a trailing slash and decode escapes,
  contrary to D18 for relativePath. An empty reference has nil relativePath
  (`p3_*`, `p4_*`).
- P5–P7. Resolution inherits authority and a fragment-only reference inherits the
  query. The specifier stays relative. Semicolon text stays in the path and
  parameterString is nil, superseding D4. Both file spellings yield `/file.txt`,
  contradicting the scheme equation in D23 for three slashes (`p5_*`, `p6_*`, `p7_*`).
- P8–P10. Scheme case survives. Port is absent for no digits, accepts zero,
  leading zeros and 65536, gives 2147483647 for the oversized decimal and has
  stable object identity (`p8_*`). Host strips IPv6 brackets, decodes the zone,
  keeps case and Punycode, and is nil for the hostless file URL (`p9_*`).
  Components omit empty segments and include root. A hidden name, trailing
  period and extension with space give empty extensions (`p10_*`).
- P11–P12. The absolute URL drops the base. Resolution retains an excess parent
  segment above root and gives `mailto://g` with the opaque base, differing
  from the paired value readings (`p11_*`). A relative base is stored resolved
  and an absolute input discards the base (`p12_*`).

- P1. When each optional part is `nil` and when it is empty. For each of `scheme`, `user`,
  `password`, `host`, `port`, `path`, `query`, `fragment`, `relativePath`, `absoluteString`,
  `lastPathComponent`, `pathExtension`, `pathComponents`, `resourceSpecifier`: "is nil" and the
  value, for (a) the full URL of D4, (b) `http://example.com` (no path, no query), (c)
  `scheme://:@/?#` (every component present and empty), (d) the relative string `a/b` without a
  base, (e) `mailto:user@example.com`. Open in particular: `path` for (b) is `nil` or empty;
  `pathComponents` for (b) is `nil` or an empty array; `pathExtension` and `lastPathComponent`
  for (b) are `nil` or empty (D21 ties `pathExtension` to `path`); whether anything but (e)
  ever gives `nil` for `path`.
  Answer (`p1_` probes): for (b) `path`, `relativePath`, `lastPathComponent` and `pathExtension`
  are `""` and `pathComponents` is `[]`; among the five inputs only (e) gives `nil` for `path`,
  and there every part but `scheme`, `absoluteString` and `resourceSpecifier` is `nil`. Outside
  P1, `path` is also `nil` for the objects of C1 and C8.
- P2. D18 case by case, on `http://us%65r:p%61ss@h%6Fst.example/p%61th/l%61st.t%78t?q%75ery#fr%61g`:
  each part, to see which are decoded. And escapes that do not decode to UTF-8 (`%FF` in the
  user, the host, the path, the last component): `nil`, the escape kept, or a replacement
  character, for each decoded accessor; and `%2F` in the path (`path`, `pathComponents`,
  `lastPathComponent`: whether the decoded slash splits a component) and `%00`.
- P3. `path` against `URL`: for a trailing slash (`http://example.com/a/b/`), the root, doubled
  slashes, `;` parameters, each from `NSURL.path`, `URL.path` and `URL.path(percentEncoded:
  false)`; D20 says the slash is removed; whether the root keeps its only slash.
- P4. `relativePath`: `a%20b/c/` without a base (decoded or not: D20 says not, `URL.md` U12 asks
  the same of `URL`; trailing slash removed or not), an absolute URL (equal to `path` by D20:
  record both), a relative URL with a base (unresolved), an empty relative string against a
  base.
- P5. Whether the parts resolve against the base: for `NSURL(string: "c?x#y", relativeTo:
  http://user:pw@example.com:8080/a/b?base)`: `scheme`, `user`, `password`, `host`, `port`,
  `path`, `query`, `fragment`, `lastPathComponent`, `pathComponents`, `resourceSpecifier`; and
  for the reference `#y` alone, `query` (the base's query, or `nil`) and `path`.
- P6. `parameterString` and the semicolon (D17): for the URL of D4 and for
  `file:///path/to/file;foo`: `parameterString` "is nil" and text, `path`, `pathExtension`,
  `lastPathComponent`, `pathComponents`. D17 predicts `nil`, `/script.ext;param=value`, and an
  extension that then includes the parameters or not (open).
- P7. `resourceSpecifier`: for `http://www.example.com/index.html?key1=value1#jumplink` (D23:
  from `//` on), `file:///file.txt` (D23 says `/file.txt`; the sentence on the scheme page would
  need `///file.txt`), `file:/file.txt`, `mailto:user@example.com`, a relative string without a
  scheme (`a/b?q`: `nil`, the string, or the path), a relative URL with a base (resolved or
  not). Each "is nil" first. And whether `scheme! + ":" + resourceSpecifier!` equals
  `absoluteString!` for each that has both (a `Bool`, with the three strings).
- P8. `scheme`: upper case kept or lowered (`HTTP://example.com/`), inherited from the base or
  `nil` for a relative reference. `port`: an empty port (`http://example.com:/`), `0`, leading
  zeros, 65536, a value beyond 64 bits (`nil`, wrapped, or clamped: record `intValue` and
  `stringValue`), no port with `https` (no default); and whether two readings of `port` are
  the same object (`===`), given `@NSCopying`.
- P9. `host`: a non-ASCII host given as text (returned as given, or IDNA-encoded), a Punycode
  host, an IPv6 literal with and without a zone (brackets kept or not), a percent-encoded host,
  upper case, a `file` URL without a host and with `localhost`. Each also from `URL.host` and
  `URL.host(percentEncoded: false)`.
- P10. `lastPathComponent`, `pathComponents`, `pathExtension` for a trailing slash, the root
  (`["/"]`; the last component `/` or empty), `.` and `..` as last segments, doubled slashes
  (empty components or none), a hidden file (`.profile`: extension empty or `profile`), a name
  ending in a period, an extension holding a space, a relative path (no leading `/` element),
  each also from the `URL` of the same text.
- P11. `absoluteString` and `absoluteURL` for the reference resolutions of RFC 3986 section 5.4
  that `URL.md` U4 lists (dot segments, climbing above the root, a reference repeating the
  base's scheme, a base without a path, an opaque base): each from `NSURL` and from `URL`.
  `absoluteURL` of an absolute receiver: `isEqual` to the receiver; of a relative one: its
  `baseURL == nil` and `relativeString`. Whether `absoluteString` is ever `nil` for an object
  that exists (C1, C8 and E3 are the candidates).
  Answer: not for C1, C8 or E3 (`""` or a text each); it is `nil` for the file URL of a path
  holding a NUL (F8, `f8_nul_inside`).
- P12. `baseURL`: of `NSURL(string: "http://example.com/x", relativeTo: base)` (`nil` by D24's
  wording "absolute", or the base given); of a URL whose base is itself relative.

### A: appending, deleting, standardizing

Oracle answers for A1–A9:

- A1–A3. Add a separator only when both sides lack one. Existing separators
  survive, and true adds another slash even after a slash (`a1_plain_*`,
  `a1_dir_*`). The domain encodes semicolons like F8 (`a1_domain`). Opaque
  and empty receivers give nil. The base and query/fragment survive (`a2_*`).
  With no flag, the trailing slash survives for HTTP and disappears for the
  absent file child (`a3_*`).
- A4. Empty extension leaves the text unchanged. A nonempty extension precedes
  one final slash, follows a root slash, and attaches to the authority with
  no path (`a4_b_empty`, `a4_b_double_slash_txt`, `a4_root_txt`, `a4_no_path_txt`).
- A5–A6. Contrary to D29, deleting at root gives `/../`, repeated deletion adds
  parents, and a single relative component becomes `./`. No path appends `../`
  directly. Extension deletion removes only the final literal extension,
  preserving a trailing slash, query and fragment (`a5_*`, `a6_*`).
- A7–A9. Standardization removes literal dot segments, keeps doubled slashes,
  base and encoded dots, and leaves no final slash for the trailing parent case
  (`a7_*`). File path standardization resolves the base and collapses separators,
  retaining the directory slash. Symlink resolution drops the absent directory's
  slash. Both operations preserve HTTP text (`a8_*`). The copy comparisons
  are true except deleting the last component at root (`a9_*`).

- A1. `appendingPathComponent(_:isDirectory:)` on `http://example.com/a` and
  `http://example.com/a/` with `b`, `/b`, `b/`, `b c`, `b?c`, `b#c`, `b%20c` (the `%` encoded
  again or not), `b/c` (the slash kept or encoded), `..`, the empty string, non-ASCII, each with
  `false` and `true`: "is nil", `absoluteString`. The encoding domain is recorded whole as in
  C3: every code point U+0001 to U+007F as the component `a<c>b`, one array.
- A2. The receiver: no path (`http://example.com`), a query and a fragment (where the component
  goes), no scheme (`a/b`), opaque (`mailto:x@example.com`: `nil` or what), relative with a
  base (the result's `relativeString`, whether it keeps the base), the object of C1 if one
  exists (D27 "unless the original URL is the empty string").
- A3. `appendingPathComponent(_:)` without the flag: on an `http` URL (never a trailing slash,
  or one when the component ends in a slash); on `file:///` with the component
  `nashi-probe-absent` (absent: no slash); on `file:///nashi-probe-absent/` with a component
  ending in a slash.
- A4. `appendingPathExtension(_:)`: `txt` on `/a/b`, on `/a/b/` (D28: the slash is removed, and
  whether one is put back), on `/a/b//`, on the root, on no path, on a last component `..`;
  the arguments empty, `.txt`, `t xt`, `t/xt`, `tar.gz`, an extension holding U+200F: "is nil",
  `absoluteString`, each also from `URL.appendingPathExtension(_:)`. The domain of extension
  characters is recorded whole (`a4_domain`: every code point U+0001 to U+007F as `<c>` in
  `t<c>xt`, one array of "nil or absoluteString" from `NSURL` and one from `URL`), and the
  other bidirectional controls (U+200E, U+061C, U+202A to U+202E, U+2066 to U+2069) each by a
  single probe `a4_b_bidi_<hex>` beside `a4_b_rlm`.
  Ordinary non-ASCII characters are probed beside them: `a4_nonascii_<name>` (U+00E9, U+0080,
  U+00A0, U+3042, U+1F600), and `a4_nonascii_domain` (21 code points from U+0080 to U+10FFFF,
  from `NSURL` and `URL`); the rule for them is the answer those goldens give, not a
  statement made before the run. U+0000 in the extension is probed alone (`a4_nul`, may end the
  process).
  Answer (`a4_nonascii_domain` and `a4_nonascii_<name>`, fourth run): every non-ASCII code point
  probed, U+0080 to U+10FFFF with U+00A0, U+00AD, U+2028, U+2029, U+3000, U+FEFF and U+FFFF
  among them, gives an object from `NSURL`, and both types give the same text, the code point
  percent-encoded as its UTF-8 bytes (`http://example.com/a/b.t%C3%A9xt` for U+00E9). Unlike the
  bidirectional controls, none is `nil` from `NSURL`. U+0000 gives `http://example.com/a/b.t%00xt`
  (`a4_nul`, see F8).
  Answer (`a4_domain`, third run): from `NSURL` the result is `nil` for U+0020 and `/` only; the
  other ASCII code points are kept as they are (`! $ & ' ( ) * + , - . : = @ _ ~`, digits
  and letters) or percent-encoded (U+0001 to U+001F, `" # % ; < > ? [ \ ] ^ { | }`, U+0060,
  U+007F).
  `URL` differs at three points: U+0020 is encoded as `%20`, `/` gives the receiver unchanged
  (`http://example.com/a/b`), and `;` is kept. Each bidirectional control of `a4_b_bidi_<hex>`
  gives `nil` from `NSURL`, as U+200F does (`a4_b_rlm`), and is percent-encoded as UTF-8 by
  `URL`.
- A5. `deletingLastPathComponent`: `/a/b`, `/a/b/`, `/a`, the root (D29: a copy; equal to the
  receiver), no path, a single relative component `a` (D29 "the empty string": `nil`, an object
  with an empty relative string, `./`, or `../`), `..`, `a/..`, repeated until past the root, a
  URL with a query and a fragment (kept or dropped), a relative URL with a base. "Is nil",
  `relativeString`, `absoluteString`, each also from `URL.deletingLastPathComponent()`.
- A6. `deletingPathExtension`: `/a/b.txt`, `/a/b.tar.gz` (D29: only the last), `/a/.profile`,
  `/a/b.`, `/a/b.txt/`, `/a/b%2Etxt`, the root (a copy), no path, a query and a fragment kept.
- A7. `standardized`: `http://example.com/a/./b/../c`, climbing above the root
  (`/../a`), doubled slashes, `%2E%2E`, a trailing `..`, a relative URL with a base (the
  result's `relativeString` and base), a relative string without a scheme (`a/../b`), a file
  URL, `mailto:` (D19: `nil`). Each also from `URL.standardized`.
- A8. `standardizingPath` (D31): an `http` URL with dot segments (a copy: equal to the
  receiver, dots kept), `file:///nashi-probe-absent/a/./b//c` (the reductions),
  `file:///nashi-probe-absent/a/../b` (`..` resolved for an absent path or not), a trailing
  slash, a relative file URL with a base. `resolvingSymlinksInPath`: an `http` URL (a copy),
  `file:///nashi-probe-absent/a/../b/` (text changed or not), `file:///`. Each "is nil" and
  `absoluteString`, and the same input through `URL.standardizedFileURL` and
  `URL.resolvingSymlinksInPath()`.
- A9. Whether a member that returns "a copy" (D24, D29, D31) returns a value equal to the
  receiver bridged: `(n.standardizingPath)! == (n as URL)` and the like, a `Bool` each.

### E: data representation

E1–E2 answers. The absolute forms resolve the reference and drop the base.
The ordinary initializer retains the relative form. Data input preserves original
bytes, including a space and 0xFF. String input gives the encoded relative text
(`e1_*`, `e2_*`).

- E1. The three creators on plain ASCII bytes with and without a base: the standard readings;
  `absoluteURL(withDataRepresentation:relativeTo:)` and
  `init(absoluteURLWithDataRepresentation:relativeTo:)` of a relative reference with a base
  (`baseURL == nil`, `relativeString` the resolved text or not); of an absolute text with a
  base.
- E2. `dataRepresentation` (D15): the bytes come back unchanged for a URL made from data (with a
  space, with a byte 0xFF); for a URL made from a string they are the UTF-8 of `relativeString`
  (a relative URL with a base: only the relative part); for a string with a non-ASCII character
  that D3 encodes, the encoded or the original bytes; for a URL obtained by bridging a `URL`
  made from data.
- E3. Bytes that are not a URL (D14): an empty `Data` (with and without a base), a byte 0xFF,
  UTF-8 of non-ASCII text, a NUL byte, a space. Each alone in its probe (may end the process):
  `relativeString`, `absoluteString` "is nil" and text, `path` "is nil", `dataRepresentation`,
  and the same bytes through `URL(dataRepresentation:relativeTo:)` ("is nil").
  Answer: none ends the process (`e3_` probes). `URL(dataRepresentation:relativeTo:)` is `nil`
  only for the empty `Data`; the object of empty bytes has an empty `relativeString` and, with a
  base, the base's text as `absoluteString`. The byte 0xFF and the UTF-8 of `\u{E9}` come back
  in `relativeString` as `%C3%BF` and `%C3%A9`, while `dataRepresentation` keeps the bytes
  given.
- N12. For the bytes of `http://[` and `http://host:port:99/`, both
  `relativeString` and `absoluteString` keep the exact input text, and
  `dataRepresentation` keeps the input bytes (`n12_data_bad_authority`,
  `n12_data_bad_authority_port`). The first result is unchanged with a base
  of `http://nashi.example/dir/` (`n12_data_bad_authority_with_base`).
  For `http://host:port:99/`, the scheme is `http`, the host is `host`,
  the port is `nil` and the path is `/` (`n12_data_port_nonnumeric_parts`).
  Given the bytes of `//[invalid/path` and the base `http://example.com/`,
  the absolute data initializer and the class method each yield
  `http://[invalid/path` for both `relativeString` and `absoluteString`
  (`n12_data_invalid_network_reference`).
  The bytes 61 20 62 E9 (hex) give `a%20b%C3%A9` for both strings and
  come back unchanged as data (`n12_data_space_bytes`).
- N13. For each file path below, the bytes from `URL(filePath:)` and from
  the bridged `NSURL` differ. Rebuilding a `URL` with `URL(string: u.absoluteString)`
  gives the same bytes as the bridge. The table shows the differing part of
  each byte sequence after the common UTF-8 prefix `file:///nashi/`.

  | Public probe | File path value | Bridged object and reparsed value |
  |---|---|---|
  | `n13_file_percent` | `100%/a` | `100%25/a` |
  | `n13_file_encoded_string` | `a%20b` | `a%2520b` |
  | `n13_file_nonascii` | `cafe` followed by bytes CC 81 (hex) | `cafe%CC%81` |

  In `n13_string_percent_encoded` the input already contains escapes.
  Both the absolute string and the bytes retain `100%25/caf%C3%A9`.

### G: file system representation

G1, G2 and G4 answers. The representation drops the directory slash and uses
decomposed UTF-8 (`g1_*`). A positive length reserves a terminator even on
truncation, returning false unless the whole string and terminator fit. Zero
leaves the buffer untouched (`g2_*`). The four space-path readings agree
(`g4_agreement`).

- G1. `getFileSystemRepresentation(_:maxLength:)` on `file:///nashi/a%20b` with a buffer of
  1024: the result, the string, its byte count; a directory URL (the trailing slash kept or
  not); non-ASCII (the bytes; composed or decomposed).
- G2. The buffer: a length exactly the byte count plus one (fits), exactly the byte count (no
  room for the NUL), 1, 0: the result, and whether the buffer was written (the first byte and
  the byte after the last character against the fill byte).
- G3. A URL that is not a file URL (`http://example.com/a/b`), one without a path, a relative
  string without a scheme, a relative file URL with a base, a file URL with a query, with `%2F`
  and with `%00` in the path: `getFileSystemRepresentation` (the result and the string). The
  property `fileSystemRepresentation` on the same inputs may end the process (S6): for the file
  URLs of G1 it is recorded with them; for each input of this item it is alone in its probe.
  Answer: `getFileSystemRepresentation` answers `false` only for `%00` in the path
  (`g3_get_file_nul_escape`); the property returns for every input but that one, which ended
  the process (see "Ended the process"). On that receiver `path` is not `nil` and holds the
  decoded NUL byte, `/nashi/a`, 0, `b` (`g3_property_file_nul_escape_path`); with `%01` instead
  the property returns the bytes `/nashi/a`, 1, `b` (`g3_property_file_soh_escape`).
- G4. Agreement: the string from `fileSystemRepresentation`, from
  `getFileSystemRepresentation`, from `path`, and from `URL.withUnsafeFileSystemRepresentation`
  for the URL of G1 (four strings).
- N14. A length of −1 returns false and leaves all 32 bytes untouched
  (`n14_negative_maxlength`). In `n14_literal_percent00_file` the file path
  `/nashi/a%00` gives `URL.absoluteString` of `file:///nashi/a%2500`.
  In `n14_percent_2500_path` an `NSURL` parsed from that text returns
  `/nashi/a%00` from both `path` and `fileSystemRepresentation`.
  In both cases the method succeeds, writes the literal path and one NUL,
  and leaves the remaining 20 bytes untouched. G3 shows the failure when
  the URL text itself contains a NUL escape.

### Q: equality, hash, copying

Q1–Q7 answers. Equality requires matching relative text and base. Case,
escapes, dot segments, empty delimiters and default port spelling matter.
An equal URL compares equal but unrelated objects and nil do not. The operators
agree. Equal relative strings hash alike even across bases. Both copies return
the receiver for all three kinds (`q1_*` through `q7_*`).

- Q1. `isEqual(_:)` of two objects made from the same string; of an object and itself; of two
  made by different initializers that give the same text (`NSURL(string: "file:///nashi/a")`
  against `NSURL(fileURLWithPath: "/nashi/a", isDirectory: false)`).
- Q2. By text or by meaning: pairs that differ only in scheme case, host case, hex-digit case of
  an escape, an escaped unreserved character (`%41` against `A`), a default port (`:80`), a
  trailing slash, an empty query (`?`), dot segments, a trailing fragment `#`. For each pair:
  `isEqual`, and `==` of the two `URL` values of the same texts (`URL.md` U23).
- Q3. The base: a relative URL with a base against the absolute URL of the same resolved text;
  the same relative string with two different bases; the same relative string with a base and
  with none; two splits of one absolute text (`b/c` on `…/a/` against `c` on `…/a/b/`); the same
  string and equal bases made separately (S3 predicts: equal only when both the relative string
  and the base are equal).
- Q4. A `URL` of the same text passed as `Any` compares equal (`q4_url_as_any`).
  An `NSString` made from that text compares unequal (`q4_nsstring`), as do
  an `NSDate` at the Unix epoch (`q4_components`), nil and a plain object
  (`q4_nil`, `q4_nsobject`). In `q4_urlcomponents_object`, the `NSURL` compares
  unequal to an `NSURLComponents` made from the same text, even though
  `URLComponents.url` equals the `NSURL` bridged to `URL`.
- Q5. `hash`: equal for every pair of Q1; for each pair of Q2 and Q3 whether the two hashes are
  equal (S3 predicts equal hashes for the pairs of Q3 that share the relative string, equal or
  not); stable across two readings; `Set<NSURL>` of the pairs (its count); `NSURL` as a
  `Dictionary` key looked up by an equal object; and `hashValue` against `hash` (a `Bool`).
- Q6. `==` and `!=` on `NSURL` (through `Equatable` of the root class) agree with `isEqual` for
  the pairs of Q1 to Q3.
- Q7. `copy()` and `copy(with: nil)`: whether the result `is NSURL`, whether it is the same
  object as the receiver (`===`), `isEqual` to it, equal hash, the base kept (a relative URL
  with a base: `relativeString`, the base's `absoluteString`); for an absolute `http` URL, a
  file URL and a relative URL with a base ([CF] treats file URLs separately in its copy).

### T: text

T1–T5 answers. The text matches S4, including the resolved nested base,
the empty string, and shortening both lower and uppercase data schemes at
129 bytes while the 128-byte and long HTTP examples remain intact.
Debug text, interpolation and the string conversions agree (`t1_*` through `t5_*`).

- T1. `description` of an absolute URL: `absoluteString`, or something longer (a class name, an
  address). Recorded as the string; if it holds an address the probe is quarantined by the
  usual rule and the item is answered by T5's `Bool`s instead.
- T2. `description` of a relative URL with a base (S4 predicts the relative string, a separator
  and the base's description), of a URL whose base has a base of its own (nested twice), of a
  file URL, of the object of C1 if one exists.
- T3. `debugDescription` for the inputs of T1 and T2 (the same text, or another).
- T4. A `data` URL of 128 bytes and of 129 bytes (S4: shortened beyond 128): `description`, its
  count, `absoluteString.count`; an `http` URL of 300 bytes (never shortened by S4); a scheme
  `DATA` in upper case.
- T5. `String(describing:)`, `"\(n)"` and `String(reflecting:)` of an `NSURL` against
  `description` and `debugDescription` (four `Bool`s and the strings), and `description` of the
  `URL` of the same input (`URL.md` U24) beside it.

### B: bridging

Oracle answers for B1–B12:

- B1–B4. The paired component readings agree. In `b1_file`, both relative
  strings are `file:///nashi/a%20b`. The bytes of `URL.dataRepresentation`
  spell `file:///nashi/a b` and those of the bridged `NSURL.dataRepresentation`
  spell `file:///nashi/a%20b`, consistent with D15. The bytes compare equal in
  `b1_http`, `b1_relative_base` and `b1_data`. One value and its copies share a reference.
  Separate creations and mutation give distinct references. Round trips preserve
  equality and object identity (`b1_*` through `b4_*`).
- B5–B8. Dynamic casts bridge in both directions and reject the string casts.
  Both type checks on the erased key succeed. The two keys compare and hash
  alike and occupy one set entry. Array, dictionary and set conversions and
  lookups succeed. The component readings agree across the three views
  (`b5_*` through `b8_*`).
- B10–B12. Separate factory calls give equal but distinct objects. The base
  retains identity and the absolute and standardized results compare equal to
  their expected objects. Optional casts preserve absence, including failed
  parsing. The subclass survives by identity (`b10_*`, `b11_*`, `b12_subclass`).

- B1. `URL` to `NSURL`: for an absolute `http` URL, a relative URL with a base, a file URL made
  with `URL(filePath:)`, a URL made from data: `(u as NSURL)` gives the same standard readings
  as `u`; the base is kept (`baseURL` of the object, as `relativeString` and
  `absoluteString`). Compare `dataRepresentation` on both sides.
- B2. Identity (S1): `(u as NSURL) === (u as NSURL)` for one `u`; for a copy `let v = u`,
  `(u as NSURL) === (v as NSURL)`; for two `URL` values made separately from the same string
  (`false` unless the class interns); after `u` is changed through a `var` (`v.append(path:)`)
  the earlier object still reads the old text.
- B3. `NSURL` to `URL`: `n as URL` gives the same standard readings as `n`, for an object made
  by `init(string:)`, by `init(string:relativeTo:)`, by `init(fileURLWithPath:isDirectory:)`,
  by `init(dataRepresentation:relativeTo:)` with bytes that are a URL.
- B4. Round trips: `((u as NSURL) as URL) == u`; `((n as URL) as NSURL).isEqual(n)`;
  `((n as URL) as NSURL) === n` (the same object back, or another).
- B5. Dynamic casts: `(u as Any) as? NSURL` and `(n as Any) as? URL` (non-`nil`, by S2);
  `(u as AnyObject) is NSURL`; `(n as AnyObject) as? URL`; `(u as Any) is NSObject`;
  `("http://example.com" as NSString) as? NSURL` through `Any` (`nil`); `(n as Any) as?
  String` (`nil`).
- B6. `AnyHashable`: `AnyHashable(n) == AnyHashable(u)` for equal text (S2 predicts `true`),
  the two `hashValue`s equal, `AnyHashable(n).base is URL` or `is NSURL`; a `Set<AnyHashable>`
  holding both (its count).
- B7. Inside collections: `[u] as NSArray` (the element `is NSURL`, its `absoluteString`);
  `NSArray(object: n) as? [URL]` (non-`nil`, the element's text); `[u: 1] as NSDictionary`
  looked up with `n` and with `u as NSURL` (the value found); `NSDictionary(object: 1, forKey:
  n) as? [URL: Int]`; `Set([u]) as NSSet` and `.contains(n)`.
- B8. Where the two types answer differently for one URL, the bridge does not change the
  answer: for `http://example.com/a/b/` and for the URL of D4, `path`, `lastPathComponent`,
  `pathExtension`, `host`, `user`, `password`, `query`, `fragment` read from `u`, from
  `u as NSURL`, and from `(u as NSURL) as URL` (three values each; the first and third are
  `URL`'s members, the second the class's).
- B9. Objects with no `URL` counterpart (C1 gives an object, `URL(string: "")` is `nil`):
  `NSURL(string: "")! as URL`: its `relativeString`, `absoluteString`, and `== (NSURL(string:
  "")! as URL)`. May end the process; alone in its probe. The same for the object of C8 and for
  an object made from the bytes of E3 that `URL(dataRepresentation:relativeTo:)` rejects.
  Answer: both `NSURL(string: "")!` and `NSURL()` bridge to a `URL` whose relative and absolute
  strings are `""` (`b9_empty_object_as_url`, `b9_init_object_as_url`). Only
  `b9_empty_object_as_url` compares two conversions of the same object. They are equal.
  The object of empty `Data` (third run): without a base its bridge has `relativeString` and
  `absoluteString` `""` (`b9_empty_data_no_base_as_url`); with the base
  `http://example.com/a/` its `relativeString` is `""` and its `absoluteString` the base's text
  (`b9_empty_data_with_base_as_url`). Neither ends the process.
- B10. The results the class declares as `URL` or `URL?` (K1): `NSURL.fileURL(withPath:
  "/nashi/a", isDirectory: false)` bridged back, `=== `-compared with a second call (two
  objects or one), and `n.absoluteURL`, `n.baseURL`, `n.standardized` each `as NSURL?` with
  `isEqual` to the expected object.
- B11. `Optional` and `nil`: `(nil as URL?) as NSURL?` is `nil`; `(u as URL?) as NSURL?` is the
  object; `NSURL(string: "http://exa mple.com") as URL?` follows C2.
- B12. In `b12_subclass` an empty final subclass compiles and inherits
  `init(string:relativeTo:)` (D7). The bridged value keeps the relative text and a base,
  resolves the path against that base and retains the query. Converting it back
  gives the same subclass instance.

### X: together

X1–X5 answers. All creators compare equal (`x1_every_creator`). The parts
initializer uses the query character set for the sampled path and host,
keeping question marks and semicolons and escaping percent and hash.
Nil and empty hosts give an empty authority. An empty scheme succeeds and
a digit-led scheme fails (`x2_domain`, `x2_host_domain`, `x2_path_*`,
`x2_*_host`, `x2_scheme_*`). The file chain returns to an equal starting
URL, derived values leave the receiver unchanged, and formatting gives the
description (`x3_chain`, `x4_*`, `x5_*`).

- X1. One input through every creator that can express it (`http://example.com/a%20b/c?d#e`
  by `init(string:)`, `init(string:relativeTo: nil)`, `init(string:encodingInvalidCharacters:
  false)`, `init(dataRepresentation:relativeTo: nil)`, `URL(string:)! as NSURL`): all pairwise
  `isEqual`, one `Set<NSURL>` count, every part once.
- X2. `init(scheme:host:path:)` (D16): `("http", "example.com", "/a b")`, a `nil` host, an empty
  host, a host with a space and with non-ASCII, a path without a leading slash (`nil`, or
  what), an empty path, a path with `?`, `#`, `%`, `;`, a scheme `file` with a `nil` host
  against `init(fileURLWithPath:isDirectory: false)` of the same path (D11: `isEqual`, and both
  `absoluteString`s), an invalid scheme (`1x`, empty). "Is nil" and `absoluteString`. The
  encoding domain of the path is recorded whole as in F8, one array of 127 entries.
  The encoding domain of the host is recorded as well: `x2_host_domain`, host `a<c>b.example`
  for U+0001 to U+007F, one array of 127 entries; the delimiters `/ ? # @ : [ ] %` hold the
  entry "apart" there and are probed each alone (`x2_host_delimiter_<name>`), as a call that
  may end the process.
  Answer (`x2_host_domain` and `x2_host_delimiter_<name>`, third run): no host of the domain
  ends the process. U+0001 to U+0020, `" < > \ ^ { | }`, U+0060 and U+007F are
  percent-encoded; the other code points outside the delimiters are kept. Of the delimiters, `:` gives `nil`
  (`x2_host_delimiter_colon`); `/`, `?` and `@` are kept as they are, so the text reads
  `http://a/b.example/p` and the like; `#`, `[`, `]` and `%` are percent-encoded.
  Answer for the paths that do not start with `/`: the empty path and `a` ended the process (see
  "Ended the process"). The path `/` gives `http://example.com/` (`x2_path_root`) and `/a` gives
  `http://example.com/a` (`x2_path_slash_a`), neither `nil`.
- X3. A chain: `fileURL(withPath:isDirectory:)`, bridged to `NSURL`, `appendingPathComponent`,
  `appendingPathExtension`, `deletingPathExtension`, `deletingLastPathComponent`: after each
  step `absoluteString`, and at the end `isEqual` to the start.
- X4. An `NSURL` shared by two references: there is no mutating member, so the item records
  only that every deriving member leaves the receiver's `absoluteString` unchanged (before and
  after each call of A1, A4, A5, A6, A7).
- X5. `NSURL` handed to formatting as a `CVarArg`: `String(format: "%@", n)` against
  `description` (a `Bool` and the string), for an absolute URL and a relative URL with a base.

## Boundaries and interactions of each symbol

Where the three kinds of case of §7.6 step 4 lie for each symbol; the item names are those above.

| Symbols | Normal | Boundary | Interaction |
|---|---|---|---|
| `init(string:)` | C2 | C1, C3 | X1, B3 |
| `init(string:encodingInvalidCharacters:)` | C4 | C3, C4 (empty) | X1 |
| `init(string:relativeTo:)` | C5 | C1, C5 (`nil` base) | P5, Q3, B12 |
| `fileURL(withPath:)`, `init(fileURLWithPath:)` | F7 | F3, F7 (`/`) | Q1 |
| `fileURL(withPath:isDirectory:)`, `init(fileURLWithPath:isDirectory:)` | F1 | F2, F3, F4, F8 | X2, X3, B10 |
| `fileURL(withPath:relativeTo:)`, `init(fileURLWithPath:relativeTo:)` | F7 | F7 (`nil` base) | F6 |
| `fileURL(withPath:isDirectory:relativeTo:)`, `init(fileURLWithPath:isDirectory:relativeTo:)` | F6 | F5, F6 (absolute path) | F12 |
| `fileURL(withPathComponents:)` | F10 | F10 (`[]`, `["/"]`) | F10 (slash inside) |
| the two file-system-representation creators | F11 | F11 (relative, bad bytes) | G4 |
| `fileSystemRepresentation`, `getFileSystemRepresentation(_:maxLength:)` | G1 | G2, G3, N14 | G4 |
| the three data creators, `dataRepresentation` | E1 | E3, N12 | E2, X1, B1, N13 |
| `init(scheme:host:path:)` | X2 | X2 (`nil`, empty) | X2 (against the file initializer) |
| `absoluteString`, `absoluteURL`, `baseURL`, `relativeString` | P11 | P12, C1 | C5, B1 |
| `relativePath`, `path` | P3 | P1, P4, N12 | P5, B8 |
| `scheme`, `port`, `host`, `user`, `password`, `query`, `fragment` | P1 (a) | P1 (b, c), P8, P9, N12 | P2, P5, B8 |
| `parameterString` | P6 | P6 (`nil`) | P6 (`path`) |
| `resourceSpecifier` | P7 | P7 (no scheme) | P7 (with `scheme`) |
| `lastPathComponent`, `pathComponents`, `pathExtension` | P10 | P1 (b), P10 (root) | P2, P6 |
| `isFileURL`, `hasDirectoryPath`, `NSURLFileScheme` | F1, F9 | F12 | F2 |
| `appendingPathComponent(_:)`, `appendingPathComponent(_:isDirectory:)` | A1 | A1 (empty), A2 | A3, X3 |
| `appendingPathExtension(_:)` | A4 | A4 (root, empty) | X3 |
| `deletingLastPathComponent`, `deletingPathExtension` | A5, A6 | A5 (root, single), A6 (root) | X3, A9 |
| `standardized`, `standardizingPath`, `resolvingSymlinksInPath` | A7, A8 | A7 (above root), A8 (not a file URL) | A9 |
| `isEqual(_:)`, `hash`, the conformances `Equatable`, `Hashable` | Q1, Q5 | Q4 | Q2, Q3, Q6, B6 |
| `copy(with:)`, the conformance `NSCopying` | Q7 | Q7 (relative with a base) | Q7 (hash) |
| `description`, `debugDescription`, the two description conformances | T1, T3 | T4 | T2, T5, X5 |
| the conformances `CVarArg`, `Sendable`, `SendableMetatype`, `NSObjectProtocol` | K4 | K4 | X5, B5 |
| `init(coder:)`, the conformances `NSCoding`, `NSSecureCoding` | K1 | none here | `Foundation/NSCoding` R9 |
| `encode(with:)` | N11 | N11 (no base) | `Foundation/NSCoding` R9 |
| the six `relativeToURL:` spellings | K2 | none | none |
| `customPlaygroundQuickLook` | K3 | none | none |
| the bridge `URL as NSURL`, `NSURL as URL` | B1, B3 | B9, B11, N13 | B2, B4 to B8, B10, B12, N14 |

## Not probed

Each case is left unobserved on purpose; the inputs that would settle it are named.

- N1. Parsing as apps linked before iOS 17 do (RFC 1738 and 1808, D3): it would need a probe
  host linked against an older SDK, which the pinned oracle does not build.
- N2. Paths that exist only on one side: the removal of `/private` (D31), the resolution of a
  real symbolic link, a tilde expanded to a real home directory (F4 records only the relative
  readings). They would be settled by `standardizingPath` and `resolvingSymlinksInPath` on
  `/private/var` and on a link the probe creates under the temporary directory, recording
  whether the text changed.
- N3. `fileURL(withPath:)` and `appendingPathComponent(_:)` on a path that exists and is a file,
  or is a directory other than `/`: it would be settled by a file and a directory the probe
  creates under the temporary directory, recording only whether the result ends in a slash.
- N4. File reference URLs (a path of the form `/.file/id=…`) through any member of the area,
  the bridge included ([SF] converts a file reference when bridging): the identifiers belong to
  a volume. Settled by `fileReferenceURL()` of a file the probe creates, then `as URL`, then
  `isFileReferenceURL()`.
- N5. The lifetime of the pointer `fileSystemRepresentation` returns (D26): reading it after
  the autorelease pool has drained is undefined; no probe keeps the pointer.
- N6. Several threads bridging one `URL` at once (S1 says a lock makes the object unique): it
  would be settled by two threads each taking `u as NSURL` and comparing the objects.
- N7. Strings of extreme length (megabytes) through any creator, and any timing.
- N8. `customPlaygroundQuickLook`: its value is a case of a deprecated standard-library enum
  that holds the URL's text; only K3 builds it.
- N9. Key-value coding of an `NSURL` belongs to `Foundation/KVC`.
- N10. `NSURL` as a `CVarArg` beyond `%@` (X5): the area that takes the format members.

- Beyond N11, a recording coder could check the values passed for `NS.base` and
  `NS.relative` with and without a base. Nashi encodes the optional base and
  the relative string. To check initializer inheritance beyond B12, pass a keyed
  reader of those fields to an empty subclass's `init(coder:)` and bridge the
  result. Nashi initializes the subclass with the same URL storage as the base class.
- For the embedded NUL file path in F8, only `absoluteString` is observed.
  Read `relativeString` and `path` on the same object to check those fields.

## Ended the process

Each case below ended the oracle host's process on the area's first run
(`nashi-probe-author.md` R64). The probe was removed; the precondition is stated as a property of
the receiver and the inputs, and the probes named bound the case. Of the other calls marked "May end
the process" (C8, F8 with a NUL, F11 with bytes that are not UTF-8, E3, B9 with a space) none ended
it. B9 with empty Data, without and with a base, is probed alone (`b9_empty_data_no_base_as_url`,
`b9_empty_data_with_base_as_url`), and so is each host delimiter of X2
(`x2_host_delimiter_<name>`); on the third run none ended it (B9 and X2 give the values). On
the fourth run neither U+0000 in a string-taking member (F8) nor a byte 0x80 to 0xFF in a C
string (`f11_init_domain_high`, `f11_class_domain_high`) ended it.

- F3. `NSURL.fileURL(withPath: "")`, the class method whose result is declared `URL` (probe
  `f3_class_empty`, removed). Precondition: the path is not
  empty, as D8 requires. Bounded by `f3_init_empty` (one step short: the initializer on the same
  path, which gives the object without handing it out as a `URL`), `f3_empty_not_directory` and
  `f3_empty_directory` (the initializers with `isDirectory:`, which return), and `f3_class_dot`
  (the nearest other input, `.`).
- G3. The property `fileSystemRepresentation` of `NSURL(string: "file:///nashi/a%00b")` (probe
  `g3_property_file_nul_escape`, removed): an `NSInvalidArgumentException`.
  Precondition: the URL's path converts to a file system representation, that is,
  `getFileSystemRepresentation(_:maxLength:)` with room enough answers `true` (S6 states the same
  of [CF]). Bounded by `g3_get_file_nul_escape` (the same receiver through the method, which
  answers `false`), `g3_property_file_nul_escape_path` (one step short: the decoded path of the
  receiver) and `g3_property_file_soh_escape` (the nearest other input, `%01`).
- X2. `NSURL(scheme: "http", host: "example.com", path: "")` and the same with `path: "a"`
  (probes `x2_empty_path` and `x2_path_no_slash`, removed): an `NSInvalidArgumentException`.
  Precondition: the path starts with `/`. The call is the
  probe's first step, so nothing lies one step short; bounded by the nearest absolute paths,
  `x2_path_root` (`/`) and `x2_path_slash_a` (`/a`), and by `x2_basic`.

## Probes

What the probe files of the area are to hold; nothing here is a statement about Apple's
behavior. The counts are the probe author's to add.

- Public probes go in `conformance/probes/Foundation/NSURL/`: the 68 compile probes the
  `api-docs` entries name, and the probes of the items above. Each probe's name begins with the
  item it observes in lower case (`c1_`, `q3_`); each case an item lists has a probe of its
  own; every item of "Unspecified" has at least one public probe.
- The holdout holds about one probe in five; each holdout probe observes the same case of the
  same item as a public probe with other inputs, and no item is observed by the holdout alone.
  The whole-domain arrays (C3, F8, A1, X2) are public; a holdout probe of those items uses
  another surrounding text than the public one.
- No probe depends on time, locale, the network or key-value coding.
- Written: 632 public probes after the fourth run (the 17 of U+0000, the non-ASCII extensions
  and the F10 and F11 domains named in F8 and A4 added to the 615 below); 615 after the third
  run (the 23 of A4, X2 and B9 named in their items added to the 592 below). Before it, 592 public probes, the 68 compile probes and 524 others (9 of them the compile
  questions of K4 to K6). After the first run the six compile probes of K2 and the four probes
  of "Ended the process" were removed, and six probes that bound the ended cases were added
  (`f3_init_empty`, `f3_class_dot`, `g3_property_file_nul_escape_path`,
  `g3_property_file_soh_escape`, `x2_path_root`, `x2_path_slash_a`). K2, answered by the refused
  build, keeps no probe. A probe whose relative readings may hold the working directory or a
  home directory (F3, F4, F5, F6 with a `nil` base, F10 without a root) records the text of
  `relativeString` and `relativePath` only when it is not in absolute form (it does not start
  with `/` or `file:`) and otherwise records only that it is. A force-unwrapped creator that
  gives `nil` records `unwrapped_<name>: false` and ends the probe.

The next oracle run kept the same 632 public probes. `b1_file` now records
both byte arrays alongside their equality (B1). Despite its name,
`q4_components` now compares the URL with an `NSDate` (Q4).

Four N12, four N13 and three N14 probes brought the total to 643.
The latest run adds two N11 probes, two more N12 probes and
`q4_urlcomponents_object`, bringing the total to 648 public probes.

## On the target

`Sources/Foundation/URL/` supplies the class. The bridges for `URL` and
`URLComponents` live in `ThirdParty/swift-foundation/Sources/Foundation/`
(`URLBridging.swift` and `URLComponentsBridging.swift`). The extension in
`Sources/Foundation/ValueTypes/Essentials/NSURLSupport.swift` shares the
vendored parser, file representation routines, resolver and value storage
(ThirdParty/swift-foundation/README.md, `url-reference-storage`).
For malformed data URLs (N12), it uses the component ranges from [SF]
`URL_Parsing.swift` before validation and resolves network references
with [SF] `URL_Resolution.swift`. The target test comparing a URL with
its components follows Q4, S6 and [SF] `URLComponents_ObjC.swift`.

The coding members live in `Sources/Foundation/URL/NSURL.swift`. In
`Foundation/NSCoding`, `k5_secure_coding_types` and `k5_supports_secure_coding`
record true for `NSURL`. In `r9_url_relative` the secure archive of a relative
`URL` decodes as an `NSURL` with a base, relative text `b/c` and absolute text
`https://example.com/a/b/c`. N11 records the archive keys with and without a base.
