<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/URL

Spec memo for the area `Foundation/URL` (PROMPT.md §7.6 step 2). It covers the value type `URL`
and its nested enumeration `URL.DirectoryHint`. Everything below is a summary in our own words;
the pages are cited by URL and not quoted. The pinned oracle is iOS 26.2
(`oracle/ORACLE_ENV.json`).

The area was first written as a baseline area: this memo, the `api-docs` entries, the probes and
their goldens, judged against the toolchain's Foundation. It is now an area of the Nashi target,
where `URL` is the structure of swift-foundation that the module `Foundation` exports (ADR-0041).
"What Nashi declares" states what that leaves to declare and where the exported type is read to
differ from the oracle; "Observed" states what the goldens record for the 41 public probes that
`conformance/PASSING.txt` does not list; "Settled by the second run" states what the goldens of
the 72 probes written for the inputs around them record, and names the twelve probes of the one
domain recorded whole, whose goldens now answer it; "Not probed" keeps the one member left unasked. An answer is given only where a golden is named, and the simulator decides
against any page and against any source (CLAUDE.md).

## Sources

| Tag | Source |
|---|---|
| D-type | https://developer.apple.com/documentation/foundation/url |
| D-member | `https://developer.apple.com/documentation/foundation/url/<member>`, one page per member; the exact URLs are the `url` fields of the area's entries in `api-docs/Foundation.json` |
| D-hint | https://developer.apple.com/documentation/foundation/url/directoryhint and its four case pages |
| D-ref | https://developer.apple.com/documentation/foundation/nsurl (overview only: structure of a URL, the table of components) and https://developer.apple.com/documentation/foundation/referenceconvertible |
| D-swift | the requirement pages of the Swift protocols the type conforms to, under https://developer.apple.com/documentation/swift/ (`customstringconvertible/description`, `customdebugstringconvertible/debugdescription`, `hashable/hash(into:)`, `equatable/==(_:_:)`, `encodable/encode(to:)`, `decodable/init(from:)`) |
| RFC | RFC 3986, which D-member `init(string:)` names as the grammar `URL` parses by since iOS 17: https://www.rfc-editor.org/rfc/rfc3986 (section 5.2 for reference resolution, section 5.4 for the inputs of the `resolve_*` probes) |
| O | oracle observation: the goldens in `conformance/goldens/Foundation/URL/` of the probes named beside the statement |
| SF | Apple's official OSS, swift-foundation at the tag `swift-6.4.3-RELEASE`, read 2026-12-07 in the pinned copy `ThirdParty/swift-foundation` (its `VERSION` names the tag and the commit `5fa10afe`); `S/` stands for `https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/` |
| SF-U | `S/URL/URL.swift`: the public structure, which hands every member to one implementation class |
| SF-I | `S/URL/URL_Impl.swift`: the class the structure uses outside Apple's framework build |
| SF-S | `S/URL/URL_Swift.swift`: a second class with the same members, which the structure can use only inside the framework build |
| SF-P | `S/URL/URL_Parsing.swift` (the parser SF-I is read to use) and `S/URL/URLParser.swift` (the parser SF-S names as its own) |
| SF-R | `S/URL/URL_Resolution.swift`: removal of dot segments |
| SF-T | `S/String/String+Path.swift` and `S/String/Span+Path.swift`: path text helpers, among them the test of a path extension |

The goldens of the probes in `conformance/goldens/Foundation/URL/` are the oracle observations
[O] of this area; every line marked "Unspecified" is settled by the golden of the probes named
beside it, and where a golden and a page disagree the golden decides (PROMPT.md §3); the
disagreements found so far are noted under the page's statement. No Apple OSS was read for the
sections written in M1 ("Behavior the documentation states", "Unspecified", "Probes"); [SF] was
read on 2026-12-07 for "What Nashi declares" only, and nothing in "Observed" rests on it. No page
of developer.apple.com was fetched on 2026-12-07: the 85 entries of the area are unchanged, and
each has a compile probe the oracle built.

## Scope

- In (85 `api-docs` entries): `URL`; its initializers from a string (3), from a file path (the
  current one and the four `fileURLWithPath` forms), from a file system representation, and from
  a data representation; the parts (`scheme`, `port`, and `user`, `password`, `host`, `path`,
  `query`, `fragment` each as a method taking `percentEncoded:` and as an older property;
  `lastPathComponent`, `pathComponents`, `pathExtension`); the representations (`baseURL`,
  `absoluteString`, `absoluteURL`, `relativePath`, `relativeString`, `standardized`,
  `standardizedFileURL`, `dataRepresentation`); `isFileURL`, `hasDirectoryPath`,
  `withUnsafeFileSystemRepresentation(_:)`, `standardize()`, `resolveSymlinksInPath()`,
  `resolvingSymlinksInPath()`; the path edits (`append`/`appending` with `path:`, `component:`,
  `components:`; the four `appendPathComponent` forms; path extensions; deleting the last
  component and the extension); `append(queryItems:)` and `appending(queryItems:)`;
  `customPlaygroundQuickLook`; `URL.DirectoryHint` with its four cases; and the conformances
  `Sendable`, `Equatable`, `Hashable`, `CustomStringConvertible`, `CustomDebugStringConvertible`,
  `Encodable`, `Decodable`, `ReferenceConvertible` of `URL` and `Sendable`, `Equatable`,
  `Hashable` of `URL.DirectoryHint`.
- The conformance members (`description`, `==`, `hash(into:)`, `encode(to:)`, `init(from:)`,
  `ReferenceType`) have no page of their own under the type; they are recorded in `api-docs` with
  `requirementOf` and the protocol's page.
- `Copyable`, `Escapable`, and `SendableMetatype` are also listed on D-type; every struct has them
  without a declaration, so `api-docs` carries no entry for them.
- `NSURL` is in `api-docs` at type level only (`membersTranscribed: false`), because
  `URL.ReferenceType` names it. Its members need the Objective-C runtime of M2 and belong to an
  area of their own.
- Out, each for a later area of its own, with no entry here: members that read the device's file
  system or sandbox layout (the common-directory properties, `currentDirectory()`,
  `homeDirectory`, `homeDirectory(forUser:)`, `init(for:in:appropriateFor:create:)`, resource
  values, bookmarks and alias files, `checkResourceIsReachable()`, the promised-item and
  security-scope members), members that load content (`resourceBytes`, `lines`, `AsyncBytes`),
  the nested types with their own pages (`FormatStyle` and `formatted`, `ParseStrategy` and
  `init(_:strategy:)`, `Template` and `init(template:variables:)`), members that take types of
  other modules (`FilePath` of System, `UTType` of UniformTypeIdentifiers, `URLResource`, the App
  Intents members and conformances, `Transferable`, `CVAttachmentValueRepresentable`,
  `CustomURLRepresentationParameterConvertible`), and `init(fileReferenceLiteralResourceName:)`.
- `URLComponents` and `URLQueryItem` are the area `Foundation/URLComponents`. Probes here use
  `URLQueryItem(name:value:)` as the argument of the two query-item members and
  `URLComponents(url:resolvingAgainstBaseURL:)` in three probes that compare the two types.

## What Nashi declares

Where the target stands. `import Foundation` on the target gives the `URL` of swift-foundation,
exported from `FoundationEssentials`. Of the 85 entries of the area, [SF-U] declares all but four
outside the condition that names Apple's framework build, which the build for the target does
not set:

1. `URL.customPlaygroundQuickLook` is declared only inside that condition [SF-U]. Nashi declares
   it: `Sources/Foundation/URL/URLQuickLook.swift`, an extension of the exported structure in the
   module `Foundation`, a read-only property of type `PlaygroundQuickLook` marked deprecated
   without a version as `api-docs` records, its body `nashiUnimplemented("URL.customPlaygroundQuickLook")`.
   [SF-U] gives all that is known of its value: the case `url` of `PlaygroundQuickLook` holding
   the receiver's `absoluteString`. Only `compile_customPlaygroundQuickLook` names the member,
   and it forms a key path without reading it.
2. `URL: ReferenceConvertible`, `URL.ReferenceType` and the class `NSURL` are inside the same
   condition [SF-U]. They are not declared by this unit: the conformance needs the class and the
   bridge, which are the BACKLOG lines `Foundation/NSURL` and `Foundation/NSURLImplementation`.
   `compile_URL_reference_type` is the one public probe that names them; it is in `PASSING.txt`
   from the baseline and is read not to build on the target until that line lands
   (`docs/known-gaps.md`).

Nothing else is declared: the other 81 entries are members the exported structure has, and a
second declaration of a member of a structure of another module would not replace it for a
client of `import Foundation`.

Where the behavior is changed (ADR-0090). The groups O-A to O-I and N-A to N-I are changed in
the copy itself, `ThirdParty/swift-foundation` (its README, `url-oracle-behavior`): O-A and O-C take the rules
of [SF-S]; O-B keeps the appended text's slashes under a not-directory hint; O-D hashes the
relative string alone; O-E and N-E decompose file system text with the HFS Plus set of the copy's
character bitmaps and the standard library's canonical decomposition on the target, and repair a
file system representation's ill-formed UTF-8 with U+FFFD; O-F refuses a colon before the first
slash of a relative reference and escapes the `%` of an escape in a component that is encoded;
O-G splits at the first colon; O-H reads undecodable path text as empty; O-I runs
remove_dot_segments of RFC 3986 section 5.2.4 as written. The probes
`init_filePath_decomposition_*` call `decomposedStringWithCanonicalMapping`, which the target
did not declare (build error on the target); `ThirdParty/swift-foundation/Sources/Foundation/StringNormalization.swift`
declares it: a scalar in the canonical-decomposable set of the copy's character bitmaps
(`_FoundationCShims`) takes its decomposition by the standard library's normalization form D, any
other scalar is kept, and combining marks are put in canonical order. The bitmap and the oracle
agree on every scalar of the twelve goldens, where form D alone also changes U+105C9 and U+105E4
(`init_filePath_decomposition_10000_13FFF`, whose `nfdChanged` lists neither).

Where the exported type is read to differ from the oracle. [SF-U] fixes the implementation class
outside the framework build to the one of [SF-I]. For each group of "Observed" this is what the
sources say; it is a reading, not a run, and the first `make conform FILTER=Foundation/URL` on
the target decides which of the 41 probes fail there and whether others do.

| Group | What [SF] is read to do outside the framework build |
|---|---|
| O-A path extension | [SF-I] tests the argument with the extension test of [SF-T] before any encoding; the string form of that test lists a space, a slash and twelve direction and isolate marks (U+200F among them), and the span form [SF-I] calls was read only down to the call of its scalar check; [SF-I] also returns the URL unchanged when the last path component is empty, which is the case of a path of slashes only |
| O-B slash with a not-directory hint | [SF-I] turns `.notDirectory` and `isDirectory: false` into a request whose comment says trailing slashes are stripped; the routine that applies it was not read |
| O-C deleting | for a last component `..` [SF-I] writes the path up to and including that component and then `/../`; for a last component `.` it writes the path up to and including the dot and then `./`; the branch for consecutive slashes was not read |
| O-D hashing | not read in [SF-I] |
| O-E file system text | the canonical decomposition of an appended or created file path is inside the framework condition in [SF-I]; outside it the text is percent-encoded as given |
| O-F creating from a string | the parser of [SF-I] in [SF-P] ends the scheme at the first character a scheme may not hold and goes on to read the string as a relative reference; a first character that is not a letter means no scheme. How it encodes a component that holds both an escape and an invalid character was not read |
| O-G password | the parser of [SF-I] splits user and password at the last colon before the last `@` [SF-P] |
| O-H undecodable path | not read |
| O-I standardizing | [SF-I] removes dot segments with the RFC 1808 option of [SF-R], whose comments say that leading `..` segments are kept and that a relative path is kept from becoming absolute, and it leaves alone a URL whose flags do not mark it decomposable (the flag's definition was not read) |
| O-J quick look | point 1 above |

[SF-S] is in the same copy and is compiled, though the structure does not use it outside the
framework build. Read the same way, it agrees with the goldens where [SF-I] does not in these
points: it percent-encodes the extension before the test of [SF-T], and the string helper it
calls gives `/.<extension>` for the path `/` (O-A); its appending keeps a trailing slash of the
argument under any hint (O-B); its deleting keeps a last component `..` and adds a slash, and
removes a last component `.` (O-C); its hash takes the relative string alone and its equality the
relative string and the base (O-D); its parser in [SF-P] splits at the first colon (O-G). Its
standardizing uses the same RFC 1808 option as [SF-I], so O-I is not explained by it.

How the goal's `Sources/Foundation/` and these bodies in `ThirdParty/swift-foundation` were
reconciled is decided by ADR-0090: the 39 behavior probes of "Observed" call members whose bodies
are in that copy, so the changes of behavior are made there as its README's change `url-oracle-behavior`, and only
the members the exported structure lacks are declared under `Sources/Foundation/` (points 1 and
the `decomposedStringWithCanonicalMapping` declaration above). Each change rests on [SF] (official
OSS) or on the goldens, and none depends on a probe's name or input (PROMPT.md §2.3.1).

## Availability and deprecation

- `URL` and most members: iOS 8.0. `hasDirectoryPath`, `dataRepresentation`, and
  `init(dataRepresentation:relativeTo:isAbsolute:)`: iOS 9.0. The `percentEncoded:` methods,
  `init(filePath:directoryHint:relativeTo:)`, `DirectoryHint`, the `append`/`appending` forms with
  `path:`, `component:`, `components:`, and `queryItems:`: iOS 16.0.
  `init(string:encodingInvalidCharacters:)`: iOS 17.0. [D-member, each page]
- Marked deprecated from iOS 27.3 (so available and not yet deprecated on the pinned iOS 26.2;
  recorded with `deprecated: true` and `deprecatedAt`, as `URLComponents.percentEncodedHost` is):
  the four `init(fileURLWithPath:…)` forms, the properties `fragment`, `host`, `path`, `password`,
  `query`, `user`, and the four `appendPathComponent`/`appendingPathComponent` forms. Each page
  names its replacement. [D-member]
- `customPlaygroundQuickLook` is deprecated without a version and announced for removal from
  Swift; it has only its compile probe. [D-member]

## Behavior the documentation states

Creating from a string
- `init?(string:)` and `init?(string:relativeTo:)`: for apps linked on iOS 17 or later the string
  is parsed by RFC 3986, the same rules as `URLComponents`; characters that are not valid are
  percent-encoded (IDNA-encoded in the host) first, and the result is `nil` only when the string
  is still not a URL afterwards. [D-member `init(string:)`, `init(string:relativeTo:)`]
- `init?(string:encodingInvalidCharacters:)`: with `true` it behaves the same way; with `false`
  nothing is encoded and a string that is not strictly valid gives `nil`. [D-member]
- `init?(string:relativeTo:)` keeps the string as a relative part and the second argument as the
  base it extends. [D-member; D-ref "Structure of a URL": a URL is a string plus an optional base,
  and is absolute when the string is fully resolved without one]

Creating a file URL
- `init(filePath:directoryHint:relativeTo:)` makes a `file` URL from a path string; the hint
  defaults to `.inferFromPath` and the base to `nil`. [D-member]
- `DirectoryHint`: `.isDirectory` and `.notDirectory` state the answer, `.inferFromPath` decides by
  a trailing slash, `.checkFileSystem` asks the file system. [D-hint]
- The `fileURLWithPath` forms: an empty path means `.`; the forms with `isDirectory:` do no file
  system access, the forms without it may look at the file system to decide whether the path is a
  directory. [D-member]
- `init(fileURLWithFileSystemRepresentation:isDirectory:relativeTo:)` takes a NUL-terminated C
  string in canonical UTF-8. [D-member]

Parts
- `user`, `password`, `host`, `query`, `fragment` `(percentEncoded:)` return the component, with
  its percent-encoding when the argument is `true` (the default) and decoded when `false`, and
  `nil` when the URL has no such component by RFC 3986. `path(percentEncoded:)` is the same but
  not optional: an empty path gives an empty string. [D-member]
- The older properties of the same six names give the component "if the URL conforms to RFC
  3986" and are said to resolve against the base URL. `port` and `scheme` have only the property
  form; `port` is also said to resolve against the base. [D-member]
- `lastPathComponent`, `pathExtension`: an empty string when the path is empty. `pathComponents`:
  an empty array when the path is empty; D-ref's table gives `["/", "script.ext"]` for the path
  `/script.ext`. [D-member, D-ref]

Representations
- `baseURL` is `nil` for a URL that is itself absolute. `absoluteURL` is the same value for an
  absolute URL. `relativeString` equals `absoluteString` when there is no base or the URL is
  absolute. `relativePath` is the path without resolving against the base, and an empty string
  for an empty path. [D-member]
- `standardized` gives a URL whose path has its `.` and `..` segments resolved.
  `standardizedFileURL` and `standardize()` do so for file URLs; for other URLs the first returns
  the same URL and the second does nothing, by their pages. [D-member] The simulator does resolve
  the dot segments of an `http` URL in `standardize()`: `http://example.com/a/./b/../c` becomes
  `http://example.com/a/c` (`standardize_dot_segments`). [O]
- `resolvingSymlinksInPath()` / `resolveSymlinksInPath()` act on file URLs only. [D-member]
- `dataRepresentation` is the bytes of `relativeString` in UTF-8, except for a URL made by
  `init(dataRepresentation:relativeTo:isAbsolute:)`, which gives back the bytes it was made from.
  That initializer gives `nil` when no URL can be formed, and warns that bytes that are not a
  legal ASCII URL string may misbehave. [D-member] For a URL parsed from text with a non-ASCII
  character, the bytes are the text as given, not percent-encoded: `http://example.com/café`
  (`dataRepresentation_non_ascii_was_encoded`). [O]
- `isFileURL`: the scheme is `file`. `hasDirectoryPath`: the path denotes a directory. [D-member]
- `withUnsafeFileSystemRepresentation(_:)` hands the closure the path as a NUL-terminated C string
  in canonical UTF-8, or `nil` when the URL has no such representation, and returns what the
  closure returns; the pointer is valid only inside the closure. [D-member]

Editing the path and the query
- `append(path:)`/`appending(path:)` add text to the path without encoding the `/` in it;
  `append(component:)`/`appending(component:)` encode a `/` in the argument for URLs that are not
  file URLs and leave it for file URLs. The hint defaults to `.inferFromPath`. The `components:`
  forms take a variadic list. All are generic over `StringProtocol`. [D-member]
- `appendingPathComponent(_:isDirectory:)`: with `true` the result ends in `/`, with `false` it
  does not (the page's example appends `second` to `http://www.example.com/first/`). The forms
  without `isDirectory:` may look at the file system for file URLs. [D-member]
- `appendPathExtension(_:)`/`appendingPathExtension(_:)`: nothing happens for a URL with an empty
  path, and nothing happens when the extension holds characters that cannot be in an extension
  (the page names Unicode right-to-left marks). [D-member] The simulator appends an extension
  holding U+200F, percent-encoded: `http://example.com/a/b.t%E2%80%8Fxt`
  (`appendingPathExtension_right_to_left_mark`). [O]
- `deleteLastPathComponent()`/`deletingLastPathComponent()` either remove a component or append
  `/..`; `deletePathExtension()`/`deletingPathExtension()` remove an extension; all four leave a
  URL with an empty path as it is. [D-member]
- `append(queryItems:)`/`appending(queryItems:)` add the items to the query. [D-member]

## Unspecified: confirm with a probe

Probe names are relative to `Foundation/URL/`; the ones named are public. A name ending in `_*`
stands for every public probe with that prefix.

- U1. Which strings `init(string:)` rejects and how it rewrites the ones it accepts: the empty
  string, spaces and control characters in each component, non-ASCII text in the path, query,
  fragment, and host, a `%` that starts no escape, a second `#`, brackets, a malformed scheme,
  port, or IPv6 literal, and whether existing escapes and their hex-digit case are kept. Probes:
  `init_string_empty`, `init_string_space_in_path`, `init_string_space_in_host`,
  `init_string_newline_in_path`, `init_string_non_ascii_path`, `init_string_non_ascii_host`,
  `init_string_lone_percent`, `init_string_invalid_percent_digits`,
  `init_string_valid_percent_kept`, `init_string_percent_lowercase_hex_kept`,
  `init_string_second_number_sign`, `init_string_unclosed_bracket`,
  `init_string_brackets_in_path`, `init_string_scheme_starting_with_digit`,
  `init_string_port_non_numeric`, `init_string_ipv6_invalid_text`, and the other `init_string_*`.
- U2. What `encodingInvalidCharacters: false` rejects that `true` encodes, and whether `true`
  encodes a `%` that is already part of an escape. Probes: `init_string_encoding_true_space`,
  `init_string_encoding_false_space`, `init_string_encoding_true_lone_percent`,
  `init_string_encoding_false_lone_percent`,
  `init_string_encoding_true_existing_escape_and_space`,
  `init_string_encoding_true_non_ascii_host`, `init_string_encoding_false_non_ascii_host`,
  `init_string_encoding_false_brackets_in_path`, `init_string_encoding_true_empty`.
- U3. `init(string:relativeTo:)`: whether an absolute string keeps the base, what an empty string
  gives, a `nil` base, a base that is itself relative or has no scheme. Probes:
  `init_string_relativeTo_absolute_string_keeps_or_drops_base`,
  `init_string_relativeTo_empty_string`, `init_string_relativeTo_empty_string_nil_base`,
  `init_string_relativeTo_nil_base`, `init_string_relativeTo_relative_base_chain`,
  `init_string_relativeTo_base_without_scheme`, `init_string_relativeTo_invalid_string`.
- U4. Reference resolution in `absoluteString`: whether it follows RFC 3986 section 5.2 exactly
  (dot segments, climbing above the root, a reference that repeats the base's scheme, an empty
  reference, a base without a path, an opaque base). Probes: every `resolve_*`, among them
  `resolve_above_root`, `resolve_same_scheme_relative_path`, `resolve_empty_reference`,
  `resolve_base_without_path`, `resolve_base_scheme_only_path`,
  `resolve_reference_percent_encoded_dots`.
- U5. File URL construction: which characters of a path are percent-encoded (space, `%`, `?`, `#`,
  `;`, other punctuation, non-ASCII, composed versus decomposed text), whether an existing escape
  is encoded again, whether dot segments and doubled slashes are kept, what each hint does with
  and without a trailing slash, and what a relative or empty path gives with and without a base.
  Probes: `init_filePath_space_encoded`, `init_filePath_percent_encoded`,
  `init_filePath_existing_escape_encoded_again`, `init_filePath_question_mark_encoded`,
  `init_filePath_semicolon`, `init_filePath_reserved_punctuation`,
  `init_filePath_brackets_and_other_ascii`, `init_filePath_non_ascii`,
  `init_filePath_non_ascii_decomposed`, `init_filePath_dot_segments_kept`,
  `init_filePath_double_slashes`, `init_filePath_not_directory_with_trailing_slash`,
  `init_filePath_is_directory_with_trailing_slash`, `init_filePath_infer_trailing_dot`,
  `init_filePath_relativeTo_directory_base`, `init_filePath_relativeTo_http_base`,
  `init_filePath_relativeTo_absolute_path_ignores_base`, `init_filePath_relativeTo_empty_path`,
  `init_filePath_relative_without_base`, `init_filePath_empty_without_base`,
  `init_filePath_scheme_and_host`. A relative path without a base is resolved against the
  process's working directory, which differs per machine: those probes record only
  `relativeString`, `relativePath`, and whether a base exists.
- U6. The older file initializers: the same questions for `init(fileURLWithPath:…)`, and what the
  forms without `isDirectory:` decide for a path that does not exist and for `/`. Probes:
  `init_fileURLWithPath_absent_path`, `init_fileURLWithPath_absent_path_trailing_slash`,
  `init_fileURLWithPath_root`, `init_fileURLWithPath_empty`,
  `init_fileURLWithPath_isDirectory_empty`, `init_fileURLWithPath_isDirectory_true_empty` (the
  empty path with `isDirectory:` false and true, which need not give the same text),
  `init_fileURLWithPath_isDirectory_true_trailing_slash`,
  `init_fileURLWithPath_isDirectory_false_trailing_slash`,
  `init_fileURLWithPath_isDirectory_question_mark`, `init_fileURLWithPath_relativeTo_empty_path`,
  `init_fileURLWithPath_isDirectory_relativeTo_file_base`,
  `init_fileSystemRepresentation_plain`, `init_fileSystemRepresentation_non_ascii`,
  `init_fileSystemRepresentation_invalid_utf8_bytes`. The absolute paths these probes let the
  library look up are `/`, a directory on both sides, and paths under `/nashi-probe-absent`,
  which exist on neither side. `init_fileURLWithPath_empty`,
  `init_fileURLWithPath_relativeTo_empty_path`, and `init_fileURLWithPath_relative_absent_path`
  give an empty or relative path to forms without `isDirectory:`, so the lookup is made against
  the process's working directory; the golden `./` for the empty path assumes that the working
  directory is a directory, and a relative path under `nashi-probe-absent` assumes that no such
  entry exists there.
- U7. The parts of a URL: what the `percentEncoded:` default is in practice, what `false` returns
  when the escapes are not valid UTF-8, whether an empty component (`scheme://:@/?#`) is `nil` or
  empty, and whether the method forms read the base of a relative URL as the property forms are
  said to. Probes, for each of `user`, `password`, `host`, `path`, `query`, `fragment`:
  `<part>_method_default_full`, `<part>_method_true_full`, `<part>_method_false_full`,
  `<part>_property_full`, `<part>_method_true_empty`, `<part>_method_false_empty`,
  `<part>_property_empty`, `<part>_method_true_absent`, `<part>_property_absent`,
  `<part>_method_true_relative_to_base`, `<part>_method_false_relative_to_base`,
  `<part>_property_relative_to_base`, `<part>_method_false_invalid_utf8`,
  `<part>_property_invalid_utf8`. In the `query_*_relative_to_base` probes the reference has a
  query of its own, so they read the same with or without the base; the base question for the
  query is settled by `query_method_true_fragment_only_reference_to_base`,
  `query_method_false_fragment_only_reference_to_base`, and
  `query_property_fragment_only_reference_to_base`, whose reference is a fragment alone: RFC 3986
  section 5.2.2 gives such a reference the query of the base, so an accessor that resolves
  returns the base's query and one that does not returns `nil`. No reference can be given a
  fragment by its base, so the `fragment_*_relative_to_base` probes cannot tell the two apart.
- U8. Host forms: a non-ASCII host through each of the three accessors (IDNA or Unicode text), a
  Punycode host, an IPv6 literal with and without a zone (brackets or not), a percent-encoded
  host, letter case, a `file` URL with no host and with `localhost`. Probes:
  `host_method_true_non_ascii`, `host_method_false_non_ascii`, `host_property_non_ascii`,
  `host_method_false_punycode`, `host_method_true_ipv6`, `host_method_false_ipv6`,
  `host_property_ipv6`, `host_method_false_ipv6_zone`, `host_method_false_percent_encoded`,
  `host_method_true_uppercase`, `host_property_file_no_host`, `host_method_false_file_localhost`.
- U9. Path forms: whether the property `path` drops a trailing slash that the method keeps, how
  each treats `%2F`, `;` parameters, doubled slashes, and an opaque URL such as `mailto:`.
  Probes: `path_property_trailing_slash`, `path_method_false_trailing_slash`,
  `path_method_true_trailing_slash`, `path_property_encoded_slash`,
  `path_method_false_encoded_slash`, `path_property_semicolon_parameters`,
  `path_property_double_slashes`, `path_property_opaque_mailto`, `path_property_file_directory`,
  `path_method_false_no_path`, `path_property_root`.
- U10. `scheme` and `port`: letter case of the scheme, a scheme inherited from the base, an empty
  port, leading zeros, `0`, values beyond 16 and beyond 64 bits, and that no default port is
  derived from the scheme. Probes: `scheme_uppercase_kept_or_lowered`, `scheme_relative_to_base`,
  `scheme_absent`, `port_empty`, `port_zero`, `port_leading_zeros`, `port_beyond_16_bits`,
  `port_beyond_64_bits`, `port_absent_no_default_for_https`, `port_relative_to_base`.
- U11. `lastPathComponent`, `pathComponents`, `pathExtension`: a trailing slash, the root, `.` and
  `..`, doubled slashes, an escaped `/` or `.`, a hidden file, a name ending in `.`, an extension
  holding a space, `;` parameters, a relative URL with a base (resolved or not), and whether
  `pathComponents` of an empty path is really empty. Probes: `lastPathComponent_*`,
  `pathComponents_*`, `pathExtension_*`, among them `pathComponents_no_path`,
  `pathComponents_root`, `pathComponents_double_slashes`, `pathComponents_encoded_slash`,
  `pathComponents_relative_to_base`, `lastPathComponent_trailing_slash`,
  `pathExtension_hidden_file`, `pathExtension_trailing_dot`, `pathExtension_extension_with_space`,
  `pathExtension_trailing_slash`.
- U12. The representations for the inputs the pages do not mention: `baseURL` of a URL made from
  an absolute string with a base and of a base that is itself relative, `absoluteURL` (base
  dropped, equal to the receiver or not), `relativePath` (decoded or not, trailing slash, invalid
  UTF-8), and that `absoluteString` keeps the text of an absolute URL byte for byte. Probes:
  `baseURL_absolute_string_with_base`, `baseURL_base_is_itself_relative`,
  `absoluteURL_relative_to_base`, `absoluteURL_absolute`, `relativePath_encoded_space_decoded`,
  `relativePath_trailing_slash`, `relativePath_invalid_utf8`, `relativePath_relative_to_base`,
  `absoluteString_preserves_hex_case`, `absoluteString_preserves_host_case`,
  `absoluteString_keeps_default_port`, `absoluteString_keeps_dot_segments_when_absolute`,
  `absoluteString_base_without_scheme`, `relativeString_absolute_string_with_base`.
- U13. Standardizing: what `standardized` does to a URL that is not a file URL, to a path that
  climbs above the root, to doubled slashes, to escaped dots, to a relative URL with a base
  (whether the result keeps the base), and whether `standardizedFileURL` and `standardize()` leave
  a URL that is not a file URL alone as their pages say. Probes: `standardized_dot_segments`,
  `standardized_above_root`, `standardized_double_slashes`, `standardized_encoded_dots`,
  `standardized_trailing_double_dot`, `standardized_relative_to_base`,
  `standardized_relative_no_scheme`, `standardized_file`, `standardizedFileURL_dot_segments`,
  `standardizedFileURL_file`, `standardizedFileURL_relative_to_base`, `standardize_dot_segments`,
  `standardize_file`, `standardize_relative_to_file_base`.
- U14. Resolving symlinks where no file exists: whether the path text is otherwise changed (dot
  segments, a trailing slash, a base). Probes: `resolvingSymlinksInPath_not_a_file_url`,
  `resolvingSymlinksInPath_absent_path`, `resolvingSymlinksInPath_absent_path_dot_segments`,
  `resolvingSymlinksInPath_absent_path_trailing_slash`,
  `resolvingSymlinksInPath_relative_to_absent_base`, `resolveSymlinksInPath_absent_path`.
- U15. Data representation: an empty `Data`, bytes that are not ASCII or not UTF-8, a NUL byte, a
  space, what `isAbsolute: true` changes when a base is given, and whether the original bytes come
  back. Probes: `init_dataRepresentation_empty`, `init_dataRepresentation_empty_with_base`,
  `init_dataRepresentation_byte_0xFF`, `init_dataRepresentation_utf8_non_ascii`,
  `init_dataRepresentation_zero_byte`, `init_dataRepresentation_space`,
  `init_dataRepresentation_relative_with_base_is_absolute_true`,
  `init_dataRepresentation_absolute_with_base_is_absolute_false`,
  `dataRepresentation_round_trip_byte_0xFF`, `dataRepresentation_round_trip_space`,
  `dataRepresentation_relative_to_base`, `dataRepresentation_non_ascii_was_encoded`.
- U16. `isFileURL` and `hasDirectoryPath`: scheme letter case, a scheme inherited from a base, a
  path ending in `.` or `..`, an escaped trailing slash, the root, an empty path, and a file URL
  made with a hint that contradicts its trailing slash. Probes: `isFileURL_uppercase_scheme`,
  `isFileURL_relative_to_file_base`, `isFileURL_no_scheme`, `isFileURL_scheme_starts_with_file`,
  `hasDirectoryPath_trailing_double_dot`, `hasDirectoryPath_trailing_single_dot`,
  `hasDirectoryPath_encoded_trailing_slash`, `hasDirectoryPath_root`, `hasDirectoryPath_no_path`,
  `hasDirectoryPath_empty_reference_to_directory_base`,
  `hasDirectoryPath_from_filePath_not_directory_trailing_slash`.
- U17. The file system representation of a URL that is not a file URL, of a relative URL, of a
  directory (trailing slash kept or not), of escapes that decode to `/`, NUL, or invalid UTF-8,
  and of a URL with a query. Probes: `withUnsafeFileSystemRepresentation_http`,
  `withUnsafeFileSystemRepresentation_http_no_path`,
  `withUnsafeFileSystemRepresentation_relative_no_scheme`,
  `withUnsafeFileSystemRepresentation_relative_to_file_base`,
  `withUnsafeFileSystemRepresentation_file_directory_trailing_slash`,
  `withUnsafeFileSystemRepresentation_file_encoded_slash`,
  `withUnsafeFileSystemRepresentation_file_encoded_zero_byte`,
  `withUnsafeFileSystemRepresentation_file_invalid_utf8`,
  `withUnsafeFileSystemRepresentation_file_with_query`.
- U18. Appending to the path: what is percent-encoded in the argument (space, `?`, `#`, `%`, an
  existing escape, non-ASCII), a leading, trailing, or doubled slash, an empty argument, `..`,
  each hint with and without a trailing slash (and `.checkFileSystem` on a URL that is not a file
  URL), a receiver with no path, with a query and fragment, without a scheme, that is opaque, or
  that is relative with a base (what the result's base is), and which component of a
  `components:` list the hint and the encoding apply to. Probes: every `appending_path_*`,
  `append_path_*`, `appending_component_*`, `append_component_*`, `appending_components_*`,
  `append_components_*`, among them `appending_path_leading_slash`, `appending_path_existing_escape`,
  `appending_path_empty`, `appending_path_hint_not_directory_trailing_slash`,
  `appending_path_hint_check_file_system_http`, `appending_path_to_no_path`,
  `appending_path_query_and_fragment_kept`, `appending_path_to_relative_with_base`,
  `appending_path_to_mailto`, `appending_component_inner_slash`, `appending_component_to_file`,
  `appending_component_leading_slash`, `appending_components_slash_inside`,
  `appending_components_slash_inside_file`, `appending_components_empty_among`,
  `appending_components_hint_is_directory_applies_to_last`.
- U19. The older appending forms: the same questions, whether a `/` inside the argument is kept,
  and what the forms without `isDirectory:` decide for a URL that is not a file URL and for a file
  path that does not exist. Probes: `appendingPathComponent_*`, `appendPathComponent_*`,
  `appendingPathComponent_isDirectory_true_*`, `appendingPathComponent_isDirectory_false_*`,
  `appendPathComponent_isDirectory_true_*`, `appendPathComponent_isDirectory_false_*`, among them
  `appendingPathComponent_inner_slash`, `appendingPathComponent_trailing_slash`,
  `appendingPathComponent_empty`, `appendingPathComponent_to_absent_file`,
  `appendingPathComponent_isDirectory_false_trailing_slash`,
  `appendingPathComponent_isDirectory_true_empty`,
  `appendingPathComponent_isDirectory_documented_example_true`.
- U20. Path extensions: which arguments count as unusable beyond the one the page names (empty, a
  leading dot, a space, a `/`, a dot inside), where the extension goes when the path ends in `/`,
  in `.`, or in `..`, and what the root path does. Probes: `appendingPathExtension_*`,
  `appendPathExtension_*`, among them `appendingPathExtension_right_to_left_mark`,
  `appendingPathExtension_empty`, `appendingPathExtension_leading_dot`,
  `appendingPathExtension_space`, `appendingPathExtension_slash`,
  `appendingPathExtension_trailing_slash`, `appendingPathExtension_root`,
  `appendingPathExtension_no_path`, `appendingPathExtension_dot_dot_last_component`.
- U21. Deleting: when `deletingLastPathComponent()` removes and when it appends `..` (the root, a
  single relative component, `..`, `.`), whether a trailing slash is left, what happens to the
  query and fragment and to a relative URL's base; for `deletingPathExtension()`, a hidden file, a
  name ending in `.`, a directory path, an escaped dot, an extension with a space. Probes:
  `deletingLastPathComponent_*`, `deleteLastPathComponent_*`, `deletingPathExtension_*`,
  `deletePathExtension_*`, among them `deletingLastPathComponent_root`,
  `deletingLastPathComponent_relative_single`, `deletingLastPathComponent_relative_double_dot`,
  `deletingLastPathComponent_trailing_slash`, `deletingLastPathComponent_until_past_root`,
  `deletingLastPathComponent_relative_with_base`, `deletingPathExtension_hidden_file`,
  `deletingPathExtension_name_ending_with_dot`, `deletingPathExtension_trailing_slash`,
  `deletingPathExtension_encoded_dot`, `deletingPathExtension_query_and_fragment_kept`.
- U22. Query items: the separator used after an existing, an empty, or an `&`-terminated query,
  what an empty list does, how a `nil` value, an empty value, and an empty name are written,
  which characters of names and values are encoded, whether existing query text is rewritten,
  where the fragment ends up, and whether a relative URL takes over its base's query. Probes:
  `appending_queryItems_*`, `append_queryItems_*`, among them `appending_queryItems_to_empty_query`,
  `appending_queryItems_to_query_ending_with_ampersand`, `appending_queryItems_empty_list`,
  `appending_queryItems_nil_value`, `appending_queryItems_empty_name`,
  `appending_queryItems_special_characters`, `appending_queryItems_existing_query_text_kept`,
  `appending_queryItems_fragment_kept_after_query`,
  `appending_queryItems_then_URLComponents_reads_back`. Whether a relative URL takes over its
  base's query is not settled yet: `appending_queryItems_to_empty_reference_with_base_query` and
  `append_queryItems_to_empty_reference_with_base_query` record only that
  `URL(string: "", relativeTo:)` is `nil` on the simulator [O], and
  `appending_queryItems_to_relative_with_base_query` uses a reference with a query of its own
  (`c?own=1`), which gives `http://example.com/a/c?own=1&k=v` under either answer. A probe whose
  reference has no query of its own (such as `#f` against `http://example.com/a/b?base=1`) is
  still to be written.
- U23. Equality and hashing: by text or by meaning (scheme and host case, hex-digit case, an
  escaped unreserved character, a default port, a trailing slash, an empty query, dot segments),
  and how the base takes part (relative with a base against the absolute form, the same relative
  text with other bases, another split of the same absolute URL). Probes: `equal_*` and, for the
  same pairs, `hash_*` (which record only whether two hash values agree and the size of a set,
  never a hash value), `hash_dictionary_key`, `hash_into_matches_equal_values`,
  `equal_parsed_and_filePath`, `equal_appended_and_parsed`.
- U24. `description` and `debugDescription`: the text for an absolute URL, a relative URL with a
  base, a base that is itself relative, and a file URL. Probes: `description_*`,
  `debugDescription_*`.
- U25. The `Codable` form: what `JSONEncoder` writes (a string or a keyed container, the absolute
  or the relative text), what an encoder without a special case for `URL` receives from
  `encode(to:)` (observed through `PropertyListEncoder` and `PropertyListSerialization`: the
  keys, and the nesting of the base), whether a base survives each round trip, and which error
  decoding gives for an empty string, a string with a space, a string that is not a URL, a
  number, `null`, and an object. Probes: `codable_json_shape_*`, `codable_plist_shape_*`,
  `codable_json_round_trip_*`, `codable_plist_round_trip_*`, `codable_json_decode_*`,
  `codable_json_dictionary_key`, `codable_json_in_struct`.
- U26. `DirectoryHint` as a value: equality and hashing of the four cases. Probes:
  `DirectoryHint_isDirectory_equals_itself`, `DirectoryHint_isDirectory_differs_from_notDirectory`,
  `DirectoryHint_set_of_all_cases`, `DirectoryHint_dictionary_key`,
  `DirectoryHint_switch_is_exhaustive_over_four`.
- U27. Value semantics (a copy does not follow later changes) and agreement with `URLComponents`
  on the same text. Probes: `copy_is_independent`, `copy_is_independent_query_items`,
  `components_from_url_match_parts`, `init_string_agrees_with_URLComponents_on_space`.

## Observed

What the goldens of the 41 public probes that `PASSING.txt` does not list record, with the
passing probes that bound each answer. Every `append…`/`delete…`/`standardize()` probe named
with its non-mutating twin records the same text as the twin. All inputs are those of the named
probes; nothing here is a rule the oracle was seen to follow beyond them.

- O-A. Path extensions (`appendingPathExtension_space`, `_right_to_left_mark`, `_root` and the
  three `appendPathExtension_*` twins). On `http://example.com/a/b` the argument `t xt` gives
  `…/a/b.t%20xt` and `t` U+200F `xt` gives `…/a/b.t%E2%80%8Fxt`: both are appended,
  percent-encoded. On `http://example.com/` the argument `txt` gives `http://example.com/.txt`.
  Bounds from passing probes: the URL comes back unchanged for the empty argument
  (`_empty`), for `t/xt` (`_slash`), for `txt.` (`_trailing_dot`) and for a URL without a path
  (`_no_path`); `.txt` is appended as it is, giving `b..txt` (`_leading_dot`); `a?b`, `100%`
  and non-ASCII letters are appended percent-encoded (`_question_mark`, `_percent`,
  `_non_ascii`); a path ending in a slash gets the extension before the slash
  (`_trailing_slash`, `_file_directory`).
- O-B. A trailing slash under a hint that says "not a directory"
  (`appending_path_hint_not_directory_trailing_slash`,
  `appendingPathComponent_isDirectory_false_trailing_slash` and their two mutating twins). On
  `http://example.com/a/b`, `appending(path: "c/", directoryHint: .notDirectory)` and
  `appendingPathComponent("c/", isDirectory: false)` both give `http://example.com/a/b/c/`: the
  slash of the argument stays. Bound: `appending(component: "c/", directoryHint: .notDirectory)`
  gives `…/a/b/c%2F` (`appending_component_hint_not_directory_trailing_slash`, passing).
- O-C. Deleting the last component (`deletingLastPathComponent_double_dot_last`,
  `_single_dot_last`, `_double_slashes` and the three `deleteLastPathComponent_*` twins).
  `http://example.com/a/..` gives `http://example.com/a/../`; `http://example.com/a/.` gives
  `http://example.com/a/`; `http://example.com/a//b.txt//` gives `http://example.com/a/`.
  Bounds: without a scheme, `..` gives `../../` and `.` gives `../`
  (`_relative_double_dot`, `_relative_single_dot`, passing), so the `..` that is added there
  is not added to a path that starts at the root of an `http` URL.
- O-D. Hashing against a base (`hash_same_relative_different_base`,
  `hash_relative_and_same_string_without_base`). `c` relative to `http://example.com/a/b` and
  `c` relative to `http://example.org/a/b` are unequal, have the same `hashValue`, and make a
  set of two; the same holds for `c` with that base and `c` with none. Bound:
  `hash_relative_with_base_and_absolute` (passing) records different hash values for `c` with
  the base and `http://example.com/a/c`. The goldens record only agreement, never a hash value.
- O-E. File system text. `URL(filePath:)` and `URL(fileURLWithPath:isDirectory:)` given a path
  with the composed letter U+00E9 write it decomposed, `e%CC%81`
  (`init_filePath_non_ascii`, `init_fileURLWithPath_isDirectory_non_ascii`); the decomposed
  input gives the same text (`init_filePath_non_ascii_decomposed`, passing).
  `init(fileURLWithFileSystemRepresentation:)` does not decompose: the composed bytes give
  `caf%C3%A9` (`init_fileSystemRepresentation_non_ascii`, passing), and the byte 0xFF between
  valid bytes gives `%EF%BF%BD`, the encoding of U+FFFD, with the bytes around it kept
  (`init_fileSystemRepresentation_invalid_utf8_bytes`). `withUnsafeFileSystemRepresentation`
  of `file:///nashi/caf%C3%A9`, a URL made from a string, hands over the decomposed text
  `/nashi/cafe` U+0301 (`withUnsafeFileSystemRepresentation_file_encoded_non_ascii`); of
  `file:///nashi/a%FFb` it hands over a pointer that is not nil to an empty string
  (`_file_invalid_utf8`). Bounds: `%2F` and `%00` stay escaped in that text
  (`_file_encoded_slash`, `_file_encoded_zero_byte`, passing).
- O-F. Creating from a string. With `encodingInvalidCharacters: true`,
  `http://example.com/a%20b c` becomes `http://example.com/a%2520b%20c`
  (`init_string_encoding_true_existing_escape_and_space`): in a path that holds a character to
  encode, the `%` of a valid escape is encoded too. `1http://example.com`,
  `my_app://example.com/` and `ht%74p://example.com/` give `nil`
  (`init_string_scheme_starting_with_digit`, `_scheme_with_underscore`,
  `init_string_percent_in_scheme`). Bounds from passing probes: `a+b.c-d://example.com/` is kept
  (`init_string_scheme_with_plus_dot_minus`); `a:b/c`, `a/b:c`, `example.com/path` and
  `example.com:8080/path` are not `nil` (`init_string_relative_path_colon_in_first_segment`,
  `_colon_in_later_segment`, `init_string_no_scheme`, `_no_scheme_with_port_like`). The three
  refused strings share this: the text before the first colon holds no slash and is not a scheme
  of RFC 3986 section 3.1, so by section 4.2 it cannot be the first segment of a relative
  reference either. That reading fits the goldens, and the inputs written to separate it from another rule
  agree with it ("Settled by the second run", N-F).
- O-G. A second colon in the user information. `http://u:p:q@example.com/` is accepted with its
  text unchanged (`init_string_colon_in_password`, passing), and `password(percentEncoded: false)`
  is `p:q` (`password_method_false_colon_inside`).
- O-H. A path whose escapes are not UTF-8. For `http://example.com/a%FFb` the property `path`
  and `relativePath` are the empty string (`path_property_invalid_utf8`,
  `relativePath_invalid_utf8`); `path(percentEncoded: false)` is the empty string too
  (`path_method_false_invalid_utf8`, passing).
- O-I. Standardizing a path that climbs or is relative (`standardized_above_root`,
  `_relative_no_scheme`, `_relative_leading_double_dot`, `_relative_to_base`,
  `_relative_to_base_climbing`, and `standardize_above_root`, `_relative_no_scheme`,
  `_relative_leading_double_dot`, `_relative_to_base`, `_relative_to_file_base`):

  | Receiver | Result |
  |---|---|
  | `http://example.com/../../a` | `http://example.com/a` |
  | `a/../b` | `/b` |
  | `../a/./b` | `a/b` |
  | `c/../d` relative to `http://example.com/a/b` | `relativeString` `/d`, the same base, `absoluteString` `http://example.com/d` |
  | `../../d` relative to `http://example.com/a/b/c` | `relativeString` `d`, the same base, `absoluteString` `http://example.com/a/b/d` |
  | `c/../d` relative to `file:///nashi/a/b` (`standardize()`) | `relativeString` `/d`, the same base, `absoluteString` `file:///d` |

  Each result path, and each of the passing `standardized_*` and `standardize_*` probes
  (`_dot_segments`, `_double_slashes`, `_trailing_double_dot`, `_trailing_single_dot`,
  `_file`, `_file_trailing_slash`, `_encoded_dots`, `_query_and_fragment_kept`), is what the
  routine of RFC 3986 section 5.2.4 gives when it is run on the receiver's own path text, the
  path of the relative string and not the path merged with the base: `a/../b` leaves that
  routine as `/b`, and leading `../` segments are dropped. The base is kept and is not
  standardized, so the result can name another resource than the receiver did (rows 4 to 6).
  `standardizedFileURL` is another member: it leaves every URL that is not a file URL as it is
  and resolves a relative file URL against its base (`standardizedFileURL_*`, all passing).
- O-J. `compile_customPlaygroundQuickLook` built on the oracle: the property exists with the type
  `PlaygroundQuickLook`.

## Settled by the second run

The open inputs of the first run (N-A to N-I) were probed in this unit with 72 public probes
(R59), and the oracle answered every one: the goldens are in `conformance/goldens/Foundation/URL/`
(commit `29a96a28a`). Each line below names its goldens and states their answer; an implementer
takes these answers as oracle facts. None of the 72 is in `conformance/PASSING.txt` yet. The
holdout tree gains 18 probes for these lines, each running the statements of one of the public
probes below on other input text.

- N-A. Path extension.
  - Direction marks: every mark is appended percent-encoded, as U+200F is, never refused:
    U+061C (`appendingPathExtension_arabic_letter_mark`, `…/b.t%D8%9Cxt`), U+200E
    (`_left_to_right_mark`), U+202A to U+202E (`_embedding_and_override_marks`) and U+2066 to
    U+2069 (`_isolate_marks`), each recorded on `http://example.com/a/b` with the argument
    `t` mark `xt`.
  - On a file URL, made from a string or by `URL(filePath:)`, `t xt` gives `…/b.t%20xt`,
    `t` U+200F `xt` gives `…/b.t%E2%80%8Fxt`, and `t` U+00E9 `xt` is appended decomposed,
    `…/b.te%CC%81xt` (`_space_file_string`, `_space_filePath`,
    `_right_to_left_mark_file_string`, `_right_to_left_mark_filePath`, `_non_ascii_file_string`,
    `_non_ascii_filePath`). The file URL made from a string decomposes too.
  - Root paths: `http://example.com//` with `txt` gives `http://example.com/.txt/`, the extension
    put before the last slash (`_double_slash_root`); `file:///` gives `file:///.txt`
    (`_file_root`).
  - `a b.c` is appended as `…/b.a%20b.c` (`_space_before_dot`); `a.b/c`, an extension holding a
    slash, leaves the URL unchanged, `http://example.com/a/b` (`_slash_after_dot`).
- N-B. A trailing slash under `.notDirectory` is kept as given: `c//` appended to
  `http://example.com/a/b` gives `…/a/b/c//` (both slashes), and `c/` appended to
  `file:///nashi/a` gives `file:///nashi/a/c/`, by `appending(path:directoryHint:)`
  (`appending_path_hint_not_directory_double_trailing_slash`, `_trailing_slash_file`) and by
  `appendingPathComponent(_:isDirectory: false)`
  (`appendingPathComponent_isDirectory_false_double_trailing_slash`, `_trailing_slash_file`).
- N-C. Deleting the last component appends `../` when the last segment is `..`, and removes a
  `.` segment as a component:

  | Receiver | `deletingLastPathComponent()` | Golden |
  |---|---|---|
  | `http://example.com/a/../..` | `http://example.com/a/../../` | `deletingLastPathComponent_double_dot_twice` |
  | `http://example.com/..` | `http://example.com/../` | `_root_double_dot` |
  | `http://example.com/.` | `http://example.com/` | `_root_single_dot` |
  | `a/..` | `a/../../` | `_relative_segment_double_dot` |
  | `a/.` | `a/../` | `_relative_segment_single_dot` |
  | `file:///nashi/a/..` | `file:///nashi/a/../` | `_file_double_dot_last` |
  | `http://example.com//` | `http://example.com/` | `_root_double_slash` |
  | `http://example.com/a//` | `http://example.com/` | `_trailing_double_slash` |

  So a `..` is added under an authority too, and empty segments before the end are dropped
  with the last component.
- N-D. Hashing: equal relative strings hash alike whatever the bases, for both pairs recorded
  (`hash_filePath_relative_different_base`: `c` made by `init(filePath:directoryHint:relativeTo:)`
  against `/nashi/a/` and `/probe/b/`; `hash_query_reference_different_base`: `?q` against two
  bases): `equal` false, `sameHashValue` true, the set holds both (2). These pairs support the
  rule and cannot prove it.
- N-E. File system text.
  - (a) `URL(filePath:)` decomposes U+AC00 into the jamo U+1100 U+1161
    (`init_filePath_hangul_syllable`), keeps U+212B ANGSTROM SIGN as written although its
    canonical decomposition is U+0041 U+030A (`init_filePath_angstrom_sign`, `a%E2%84%ABb`),
    and keeps the compatibility ligature U+FB01 (`init_filePath_ligature`). The decomposition is
    therefore neither Unicode's compatibility decomposition nor its canonical one: it is a variant
    that exempts some scalars. Which scalars it exempts is a domain no rule of the memo generates,
    so it is recorded whole (R68) by the twelve public probes
    `init_filePath_decomposition_0080_3FFF` to `init_filePath_decomposition_2C000_2FFFF`, one per
    0x4000 scalars from U+0080 to U+2FFFF, which holds every scalar with a canonical
    decomposition (surrogates are skipped). Each makes `URL(filePath: "/nashi/a" + s + "b",
    directoryHint: .notDirectory)` for every scalar `s`, decodes the percent escapes between
    `a` and `b`, and records as runs `[first, last]` the scalars the oracle's
    `decomposedStringWithCanonicalMapping` changes (`nfdChanged`), those the file system text
    changes (`fsChanged`), those where the two differ (`fsDiffersFromNFD`, the exempt set and any
    other difference), every scalar whose file system text differs from both, with that text
    (`fsDiffersFromBoth`), and the scalars whose `absoluteString` did not have the expected form
    (`unparsed`). Their goldens answer it: over the whole scan the file system text of a
    scalar is its canonical decomposition outside U+2000 to U+2FFF, U+F900 to U+FAFF and
    U+2F800 to U+2FAFF and the scalar itself inside them, with no scalar whose text differs from
    both (`fsDiffersFromBoth` empty and `unparsed` empty in all twelve); `fsDiffersFromNFD` is
    exactly the scalars of those three ranges that `nfdChanged` lists (for example
    `init_filePath_decomposition_0080_3FFF` from U+2000, `_C000_FFFF` from U+F900,
    `_2C000_2FFFF` U+2F800 to U+2FA1D). These are the ranges Apple's Technical Note TN1150 leaves
    undecomposed in HFS Plus names
    (https://developer.apple.com/library/archive/technotes/tn/tn1150.html). Two holdout probes repeat
    the scan on other surrounding text for parts of the domain.
  - (b) A file URL decomposes the text it is given: `appending(path: "café")` on
    `file:///nashi/a` gives `file:///nashi/a/cafe%CC%81` (`appending_path_non_ascii_file`),
    while `http` keeps it composed (`appending_path_non_ascii`), and `appendingPathExtension` as
    in N-A. Reading does not decompose: for `file:///nashi/caf%C3%A9` the property `path`,
    `lastPathComponent` and `pathComponents` give the composed U+00E9 as written
    (`path_property_file_encoded_non_ascii`, `lastPathComponent_file_encoded_non_ascii`,
    `pathComponents_file_encoded_non_ascii`, which record scalar values).
  - (c) `file:///nashi/a%FFb`: `path` and `lastPathComponent` are empty
    (`path_property_file_invalid_utf8`, `lastPathComponent_file_invalid_utf8`).
  - (d) `init(fileURLWithFileSystemRepresentation:isDirectory:relativeTo:)` puts one U+FFFD for
    each ill-formed byte, and one for a truncated sequence: 0xFF 0xFE gives `%EF%BF%BD%EF%BF%BD`
    (`init_fileSystemRepresentation_two_invalid_bytes`), 0xE2 0x82 before `a` gives one
    `%EF%BF%BD` (`init_fileSystemRepresentation_truncated_sequence`).
- N-F. Creating from a string.
  - (a) `1http`, `./1http://example.com` and `a_b/c:d` parse, as relative strings kept as written;
    `1http:x` is `nil` (`init_string_digit_start_no_colon`, `_digit_scheme_after_dot_slash`,
    `_underscore_before_slash_then_colon`, `_digit_start_colon_opaque`): the reading of O-F holds.
  - (b) `-a://x`, `a~b://x` and `a b://x` are `nil`, with `init(string:)`, which encodes
    invalid characters by default, and with `init(string:encodingInvalidCharacters: false)` (`init_string_scheme_starting_with_minus`,
    `_scheme_with_tilde`, `_scheme_with_space`, and the same with `encoding_false_`). So `a b://x`
    is `nil` even when encoding is allowed: a space in a scheme is not encoded.
  - (c) With `encodingInvalidCharacters: true` each component encodes its own invalid
    characters and an escape already written in another component is kept, never encoded again
    (no `%2520`): `http://example.com/a%20b?q=c d` and `http://example.com/a b?q=c%20d` both give
    `http://example.com/a%20b?q=c%20d`; the same for the fragment (`…/a%20b#c%20d`) and the user
    (`http://u%20v@example.com/a%20b`) (`init_string_encoding_true_path_escape_query_space`,
    `_path_space_query_escape`, `_path_escape_fragment_space`, `_path_space_fragment_escape`,
    `_user_escape_path_space`, `_user_space_path_escape`).
- N-G. `http://u:p:q@example.com/`: the user is `u` and the password `p:q`, from
  `user(percentEncoded: false)`, the property `password` and `URLComponents`
  (`user_method_false_colon_in_password`, `password_property_colon_inside`,
  `URLComponents_colon_in_password`): the first colon splits.
- N-H. `http://example.com/a%FFb`: `lastPathComponent` is empty, `pathComponents` is
  `["/", ""]`, and `pathExtension` of `…/a%FFb.txt` is empty (`lastPathComponent_invalid_utf8`,
  `pathComponents_invalid_utf8`, `pathExtension_invalid_utf8`). `c` relative to `http://example.com/a%FFb/` has
  `path` empty, `relativePath` `c` and `absoluteString` `http://example.com/a%FFb/c`
  (`path_property_relative_to_invalid_utf8_base`).
- N-I. Standardizing (each golden records the relative string, the absolute string and the
  base):

  | Receiver | `relativeString` | `absoluteString` | base | Golden |
  |---|---|---|---|---|
  | `a/..` | `/` | `/` | none | `standardized_relative_up_to_empty` |
  | `..` | empty | empty | none | `_relative_double_dot_only` |
  | `.` | empty | empty | none | `_relative_single_dot_only` |
  | `./a` | `a` | `a` | none | `_relative_dot_slash` |
  | `a/b/../../../c` | `/c` | `/c` | none | `_relative_climb_past_start` |
  | `file:/nashi/a/../b` | `file:///nashi/b` | `file:///nashi/b` | none | `_file_no_authority` |
  | `nashi://` | `nashi:///` | `nashi:///` | none | `_scheme_empty_authority` |
  | `mailto:a/../b` | `mailto:a/../b` | `mailto:a/../b` | none | `_opaque_mailto` |
  | `?q` against `http://example.com/a/../b` | `?q` | `http://example.com/a/../b?q` | `http://example.com/a/../b` | `_query_reference_to_base` |
  | `#f` against the same base | `#f` | `http://example.com/a/../b#f` | the same | `_fragment_reference_to_base` |

  The routine of RFC 3986 section 5.2.4 gives each of these paths (O-I); an empty result is the
  empty string, not the unchanged URL. An empty authority is written out (`file:///`,
  `nashi:///`), an opaque URL is unchanged, and a reference with an empty path keeps its base
  unstandardized.

- N-H2 / N-F2 / N-I2 (probes added after review; the oracle answered them on 2026-12-08).
  Undecodable text empties its own path component and the whole path text: the components of
  `http://example.com/ok/a%FFb` are `/`, `ok`, `` (`pathComponents_invalid_utf8_after_valid_component`;
  the `_before_` form gives `/`, ``, `ok`, and the `_file_` forms agree), `lastPathComponent` of
  `http://example.com/a%FFb/c.txt` is `c.txt` (`lastPathComponent_invalid_utf8_earlier_component`
  and its `_file_` form), and its `pathExtension` is `` (`pathExtension_invalid_utf8_earlier_component`
  and its `_file_` form), as are `path` and `relativePath` (`path_property_invalid_utf8_earlier_component`,
  `_later_component`, `relativePath_invalid_utf8_earlier_component`). With
  `encodingInvalidCharacters: true` the `%` of an escape is encoded in a query, fragment, user or
  password as in a path: `http://example.com/?q=a%20b c` gives `http://example.com/?q=a%2520b%20c`
  (`init_string_encoding_true_query_escape_and_space`; `_fragment_`, `_user_`, `_password_`
  agree). A standardized path that starts with two slashes and has no authority is written as it
  is, with no `/.` before it: `a/..//b` and `/a/..//b` give `//b`, and `file:/a/..//b` gives
  `file:////b` (`standardized_relative_double_slash_after_dot_dot`, `_absolute_path_`,
  `_file_no_authority_`), so upstream's guard that writes `/.` there is removed (README, `url-oracle-behavior`).

## Not probed

- N-J. The value of `customPlaygroundQuickLook`: not asked, because the member is deprecated
  and announced for removal; [SF-U] is the only statement of it.

## Probes

- Compile probes (§7.5 item 2), 71, all public, named `compile_<symbol>`; each only binds the
  symbol to a variable of its documented type (a key path for a property, a function type for an
  initializer or a method, a closure taking `inout URL` for a mutating method) and records
  `compiled: true`. `api-docs` names the compile probe of each symbol in `compileProbe`. The
  conformances and their members are checked by `compile_URL_conformances`,
  `compile_URL_reference_type` (which needs `NSURL` to exist as a type), and
  `compile_DirectoryHint_conformances`; the default arguments by
  `compile_percentEncoded_default_arguments` and `compile_append_default_directoryHint`.
- Behavior probes: at least three per symbol (a plain case, boundaries, an interaction with a
  base URL, with another member, or with `URLComponents`, `JSONEncoder`, `Set`), plus the probes
  of U1–U27. A mutating member is probed with the same inputs as its non-mutating twin.
- Holdout: about one probe in five is in the holdout tree. Every holdout probe is a member of a
  family that also has public members: it runs the same statements as a public probe of the same
  prefix on other input text (most carry the suffix `_other`). The one exception is the empty
  path given to `init(fileURLWithPath:isDirectory:)` with `true`: the empty string has no other
  spelling, so the holdout repeats the input of `init_fileURLWithPath_isDirectory_true_empty`.
- No probe depends on time, locale, or the network. Paths are made-up text (`/nashi/…`,
  `/probe/…`); the members that may look at the file system are given `/`, a path under
  `/nashi-probe-absent`, or (the three U6 probes named there) an empty or relative path, which
  depends only on the working directory being a directory without a `nashi-probe-absent` entry.
- Process-stopping calls: none is documented for this area, and none is probed on purpose.
  `init_fileSystemRepresentation_invalid_utf8_bytes` passes bytes the page does not allow; if the
  simulator stops there, the probe gets no golden and is discarded in step 5.
- The deprecated members compile with a warning at most, which is not an error.

## State on the target

The area is not yet listed in `conformance/TARGET_AREAS.txt`; the unit that makes its probes
pass on the target adds the line. With the line added for one run (`make conform
FILTER=Foundation/URL`, 2026-12-08, after the changes of ADR-0090 and the bitmap-based
decomposition above), 1432 of the 1438 public probes pass on the target, the 41 of "Observed" and
the 72 of "Settled by the second run" among them; the six that fail are the six below. Listing it now makes six probes of `PASSING.txt` fail on the
target (`make conform FILTER=Foundation/URL` with the line, 2026-12-08): the five
`codable_plist_shape_*` probes call `PropertyListSerialization` (BACKLOG
`Foundation/PropertyListSources`) and `compile_URL_reference_type` needs `NSURL`
(`Foundation/NSURLImplementation`), so the line waits for those two items. Until then the probes are built with the official toolchain,
and neither the 41 probes of "Observed" nor the 72 of "Settled by the second run" are listed in
`conformance/PASSING.txt` (`docs/known-gaps.md`). Meanwhile `make check` holds each rule of
README `url-oracle-behavior` and the declaration of `decomposedStringWithCanonicalMapping` through the unit
test `URLTests.testTheChangedRulesHold` (`Sources/Foundation/Bridge/Tests/URLTests.swift`), which
builds and runs the program `Sources/Foundation/URL/Tests/Programs/URLs` on the target: 153 checks
of the rules of O-A to O-I and N-A to N-I on input text of its own. No process-stopping call
is known for the area: no golden of it records one, so no trap message and no crash record
belongs in this memo. One domain of this area has one datum per point that no rule
generates (R68): the set of scalars that the file system text of `URL(filePath:)` leaves
undecomposed (N-E (a)), recorded whole by the twelve `init_filePath_decomposition_*` probes. The
other answers above are text transformations that the stated rules generate.
