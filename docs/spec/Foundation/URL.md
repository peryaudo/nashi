<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/URL

Spec memo for the area `Foundation/URL` (PROMPT.md §7.6 step 2). It covers the value type `URL`
and its nested enumeration `URL.DirectoryHint`. Everything below is a summary in our own words;
the pages are cited by URL and not quoted. The pinned oracle is iOS 26.2
(`oracle/ORACLE_ENV.json`).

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

The goldens of the probes in `conformance/goldens/Foundation/URL/` are the oracle observations
[O] of this area; every line marked "Unspecified" is settled by the golden of the probes named
beside it, and where a golden and a page disagree the golden decides (RULEBOOK R2); the
disagreements found so far are noted under the page's statement. No Apple OSS was read for this memo.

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

## Baseline area

`Foundation` has no target in `Package.swift`, so this is a baseline area (PROMPT_AMENDMENTS item
24, RULEBOOK R61): the unit is this memo, the `api-docs` entries, the probes, and their goldens.
Nothing is declared under `Sources/`. The oracle's build decides whether the names and types in
`api-docs` are right, and the simulator decides every value; on Linux the probes run against the
toolchain's Foundation and a FAIL or TRAP there is recorded, not fixed.
