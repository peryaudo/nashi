<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/URLComponents

Spec memo for the area `Foundation/URLComponents` (PROMPT.md §7.6 step 2). It covers the value
types `URLComponents` and `URLQueryItem`. Everything below is a summary in our own words; the
pages are cited by URL and not quoted. The pinned oracle is iOS 26.2 (`oracle/ORACLE_ENV.json`).

## Sources

| Tag | Source |
|---|---|
| D-type | https://developer.apple.com/documentation/foundation/urlcomponents |
| D-member | `https://developer.apple.com/documentation/foundation/urlcomponents/<member>`, one page per member; the exact URLs are the `url` fields of the area's entries in `api-docs/Foundation.json` |
| D-item | https://developer.apple.com/documentation/foundation/urlqueryitem and its three member pages |
| D-ref | https://developer.apple.com/documentation/foundation/nsurlcomponents , https://developer.apple.com/documentation/foundation/nsurlqueryitem , https://developer.apple.com/documentation/foundation/referenceconvertible |
| D-swift | the requirement pages of the Swift protocols the types conform to, under https://developer.apple.com/documentation/swift/ (`customstringconvertible/description`, `customdebugstringconvertible/debugdescription`, `customreflectable/custommirror`, `hashable/hash(into:)`, `equatable/==(_:_:)`, `encodable/encode(to:)`, `decodable/init(from:)`) |
| OSS | Apple's swift-foundation, https://github.com/swiftlang/swift-foundation/blob/release/6.2/Sources/FoundationEssentials/URL/URLComponents.swift (read only to see which setters end in a fatal error; no behavior below is taken from it without being marked OSS) |
| RFC | RFC 3986, which D-type names as the grammar the type follows: https://www.rfc-editor.org/rfc/rfc3986 |

No oracle observation exists yet for this area; every line marked "Unspecified" is to be settled
by the golden of the probe named beside it, and where a golden and a page disagree the golden
decides (PROMPT.md §3).

## Scope

- In: `URLComponents` (4 initializers, `url`, `url(relativeTo:)`, `string`, 10 components in
  decoded form, 7 in percent-encoded form, 8 `rangeOf…` properties), `URLQueryItem`
  (`init(name:value:)`, `name`, `value`), and the conformances the type pages list: `Sendable`,
  `Equatable`, `Hashable`, `CustomStringConvertible`, `CustomDebugStringConvertible`,
  `CustomReflectable` for both, `Encodable` and `Decodable` for `URLComponents` only,
  `ReferenceConvertible` for both.
- The conformance members (`description`, `==`, `hash(into:)`, ...) have no page of their own under
  the two types; they are recorded in `api-docs` with `requirementOf` and the protocol's page.
- `Copyable`, `Escapable`, and `SendableMetatype` are also listed on the type pages; every struct
  has them without a declaration, so `api-docs` carries no entry for them.
- Out: the members of `NSURLComponents` and `NSURLQueryItem`. The two classes are in `api-docs` at
  type level only (`membersTranscribed: false`), because `ReferenceConvertible.ReferenceType` names
  them; they need the Objective-C runtime of M2 and belong to an area of their own.
- `URL` itself is the area `Foundation/URL`. Probes here use `URL(string:)`,
  `URL(string:relativeTo:)`, `absoluteString`, `relativeString`, `relativePath`, and `baseURL` only
  to observe what `URLComponents` produced.

## Behavior the documentation states

Types and construction
- `URLComponents` is a struct that splits a URL string into its parts and builds a URL string
  from parts, following RFC 3986; D-type warns that `URL` follows older RFCs and may differ. [D-type]
- `init()` makes a value with no component defined. [D-member `init()`]
- `init?(string:)` parses a URL string and gives `nil` for a malformed one. [D-member]
- `init?(string:encodingInvalidCharacters:)` (iOS 17): with `true`, characters that are not valid
  are encoded (percent-encoding, and IDNA for the host) before parsing, and the result is `nil`
  only if the string is still invalid afterwards. [D-member]
- `init?(url:resolvingAgainstBaseURL:)`: with `true`, a relative `URL` is first resolved against
  its base (its absolute form is parsed); with `false`, only the relative part is parsed. [D-member]

Components in decoded form (`scheme`, `user`, `password`, `host`, `port`, `path`, `query`, `fragment`)
- Getters remove percent-encoding where the component can carry it; setters take text that is not
  percent-encoded and add the encoding the component needs. [D-member, each page]
- All are optional except `path`, which is a non-optional `String`. `port` is `Int?`. [declarations]
- Setting `scheme` to a string that is not a valid scheme stops the process; setting a negative
  `port` stops the process. [D-member `scheme`, `port`; OSS: both are fatal errors]
- `user` and `password` exist although RFC 3986 deprecates `user:password`. [D-member]

Components in percent-encoded form (`percentEncodedUser`, `…Password`, `…Host`, `…Path`,
`…Query`, `…Fragment`, and `encodedHost`)
- Getters return the component with whatever encoding it has; setters require text that is
  already validly encoded for that component and stop the process otherwise. [D-member]
- `encodedHost` is iOS 16. `percentEncodedHost` is marked deprecated from iOS 27.3 in favor of
  `encodedHost`; on the pinned iOS 26.2 it is available and not yet deprecated. [D-member]
- `;` is legal in a path but D-member recommends encoding it for compatibility with `URL`; the
  setter of `path` is therefore a place where the encoding set is not obvious (see U5).

Query items
- `queryItems` returns the pairs of the query in order; names may repeat. No query gives `nil`; an
  empty query gives an empty array. [D-member `queryItems`]
- Parsing rules stated on the page: an empty pair (leading, trailing, or doubled `&`) is an item
  with an empty name and `nil` value; nothing before `=` is an empty name; nothing after `=` is an
  empty value; no `=` makes the whole pair the name with a `nil` value. [D-member `queryItems`]
- Setting `queryItems` joins the items into a query string; an empty array sets an empty query
  (not `nil`); `nil` removes the query. [D-member `queryItems`]
- `percentEncodedQueryItems` (iOS 11) is the same with names and values kept encoded. Its setter
  requires valid encoding and names free of `&` and `=`, and stops the process otherwise. [D-member]
- `URLQueryItem` is a struct holding `name: String` and `value: String?`, both mutable, made by
  `init(name:value:)`. [D-item]

Output
- `url` and `url(relativeTo:)` give `nil` when (a) there is an authority (user, password, host, or
  port) and the path is neither empty nor starting with `/`, or (b) there is no authority and the
  path starts with `//`. [D-member `url`, `url(relativeTo:)`]
- `string` is the URL string built from the components; optional. [D-member `string`]
- `rangeOf<Component>` (iOS 9) is the range of that component inside the value of `string`, or
  `nil` when the component is absent. Zero-length components are legal and present: the page's
  example `scheme://:@/?#` has empty user, password, host, query, and fragment, and `scheme:` and
  the empty string have an empty path. [D-member `rangeOf…`]

Process-stopping calls are not probed: a probe that stops the host gets no golden (§7.2). They are
the invalid `scheme`, the negative `port`, every percent-encoded setter given invalid encoding
(`encodedHost` included), and `percentEncodedQueryItems` given invalid encoding or a name holding
`&` or `=`.

## Unspecified: confirm with a probe

Probe names are relative to `Foundation/URLComponents/`. Each item is also covered from the
holdout set.

- U1. Which strings `init(string:)` rejects: empty string, a space, a non-ASCII character, a lone
  or malformed `%`, a second `#`, an unclosed `[`, a non-numeric port, a scheme starting with a
  digit. Probes: `init_string_empty`, `init_string_space`, `init_string_invalid_percent`,
  `init_string_second_number_sign`, `init_string_unclosed_bracket`,
  `init_string_scheme_starting_with_digit`, `init_string_non_ascii_host`.
- U2. Whether `init(string:)` behaves as `encodingInvalidCharacters: true` or `false`, and what
  the `true` form does with an existing escape and with a `%` that starts no escape. Probes:
  `init_string_space`, `init_encoding_true_spaces`, `init_encoding_false_spaces`,
  `init_encoding_true_lone_percent`, `init_encoding_true_non_ascii`.
- U3. The values of every property of `URLComponents()`, and its `string` and `url` (an empty
  string and a URL, or `nil`). Probes: `init_empty_defaults`, `init_empty_string`,
  `url_empty_components`, `init_empty_equals_empty_string`.
- U4. Letter case: whether `scheme` and `host` are returned and written as given. Probes:
  `scheme_set_replaces`, `host_set`, `string_preserves_parsed_encoding`.
- U5. Exactly which characters each decoded setter percent-encodes (user, password, host, path,
  query, fragment), including `;`, `+`, `:`, `@`, `/`, `?`, brackets, and non-ASCII. Probes:
  `user_set_encodes`, `user_set_allowed_punctuation`, `password_set_encodes`,
  `password_set_allowed_punctuation`, `path_set_encodes`, `path_set_brackets_and_other_ascii`,
  `path_set_non_ascii`, `path_set_already_encoded_text`, `query_set_encodes`,
  `query_set_allowed_punctuation`, `fragment_set_encodes`, `fragment_set_allowed_punctuation`.
- U6. Host forms: non-ASCII host (IDNA in `encodedHost` and `string`, percent-encoding in
  `percentEncodedHost`, or something else), a Punycode host read through `host`, IPv6 literals
  with and without a zone, an empty host, a host with percent-escapes. Probes:
  `host_set_non_ascii`, `init_string_non_ascii_host`, `encodedHost_get_punycode`,
  `encodedHost_set_punycode`, `host_set_ipv6_literal`, `init_string_ipv6`, `host_ipv6_zone`,
  `host_empty_authority`, `host_get_decodes`, `percentEncodedHost_set`.
- U7. Port forms: `0`, a value above 65535, an empty port after `:`, leading zeros, and that no
  default is derived from the scheme. Probes: `port_set_beyond_16_bits`, `port_empty_in_string`,
  `rangeOfPort_zero_length`, `port_absent`.
- U8. What a decoded getter returns when the escapes are not valid UTF-8 (`%FF`): `nil`, an empty
  string, or the raw text. Probes: `path_get_invalid_utf8`, `query_get_invalid_utf8`,
  `fragment_get_invalid_utf8`, `queryItems_invalid_utf8_value`.
- U9. Query item details the page leaves open: `+` is or is not a space; `;` is or is not a
  separator; a second `=` in a pair; how the setter encodes `&`, `=`, `+`, `;`, space, and
  non-ASCII in names and values; an empty name. Probes: `queryItems_decodes`,
  `queryItems_semicolon_not_a_separator`, `queryItems_set_special_characters`,
  `queryItems_empty_pairs`, `percentEncodedQueryItems_after_query_items`,
  `percentEncodedQuery_set`, `query_plus_sign_kept`.
- U10. `string` in the cases where the page for `url` says `nil` (the page for `string` says
  nothing), and for partial authorities: user without host, password without user, port without
  host, an empty query and fragment. Probes: `string_authority_with_relative_path`,
  `url_double_slash_path_without_authority`, `string_user_without_host`,
  `string_password_without_user`, `string_empty_query_and_fragment`, `string_scheme_only`.
- U11. A relative path whose first segment holds `:` and no scheme: how `string` keeps it from
  reading as a scheme. Probes: `string_colon_in_first_path_segment`,
  `init_string_colon_in_first_segment`.
- U12. Whether `string` reproduces the parsed text byte for byte (hex-digit case, escapes of
  characters that need none) and whether dot segments are kept. Probes:
  `string_preserves_parsed_encoding`, `init_string_then_string`, `path_dot_segments_kept`,
  `percentEncodedFragment_hex_case_kept`.
- U13. Setting a component to `nil` versus `""`, and what removing the user does while a password
  remains. Probes: `user_set_nil`, `host_set_nil`, `fragment_set_empty`, `query_set_nil`,
  `percentEncodedUser_set_nil`, `encodedHost_set_nil`, `path_set_empty`.
- U14. The ranges: units and positions for every component of a full URL, after building with
  setters, after a component whose percent-encoded form is longer than its decoded form, for an
  IPv6 host (brackets inside or outside the range), and the absent and zero-length cases. Probes:
  `rangeOfHost_full`, `rangeOfPort_full`, `rangeOfPath_full`, `rangeOfScheme_absent`,
  `rangeOfHost_zero_length`, `rangeOfQuery_zero_length`, `rangeOfScheme_one_character`,
  `rangeOfUser_after_setters`, `rangeOfFragment_after_setters`, `rangeOfHost_ipv6_literal`,
  `rangeOfPath_non_ascii_before`, and their siblings for the other components.
  `rangeOfPath_absent` parses the empty string and is, despite its name, a zero-length case: the
  path is always present, so no input is known that could make `rangeOfPath` `nil`, and none is
  probed. The probes convert each range to offsets counted in UTF-16 units of `string`. In every
  one of them `string` is ASCII, because a non-ASCII component is written percent-encoded
  (`rangeOfPath_non_ascii_before` shows the offsets counting the encoded bytes of the user), so
  UTF-8, UTF-16, and `Character` offsets coincide and the probes do not tell the units apart.
- U15. `init(url:resolvingAgainstBaseURL:)`: the components of an unresolved relative URL, the
  resolved path (dot segments, merge with the base), a `file:` URL's host. Probes:
  `init_url_relative_unresolved`, `init_url_relative_resolved`, `init_url_absolute`,
  `init_url_matches_string`.
- U16. `url(relativeTo:)`: whether the result keeps the base (`baseURL`, `relativeString`) or is
  already absolute, with path, query-only, and fragment-only components, with components that
  carry their own scheme, and with a `nil` base. Probes: `url_relative_to_base`,
  `url_relative_to_query_only`, `url_relative_to_fragment_only`, `url_relative_to_with_scheme`,
  `url_relative_to_nil`.
- U17. Equality and hashing: equal after parsing versus building, after encoded versus decoded
  setters; whether scheme case, hex-digit case, or an empty versus absent query make two values
  differ. Probes: `equatable_parsed_and_built`, `equatable_encoded_and_unencoded_setters`,
  `equatable_scheme_case`, `equatable_nil_and_empty_query`, `equatable_different_component`,
  `hashable_in_set`, `hashable_dictionary_key`. Hash values themselves are per-process and are
  never recorded.
- U18. `description`, `debugDescription`, and the children of `customMirror` (labels, values,
  display style), for a full value, an empty value, and a value built with setters. Probes:
  `description_full`, `description_empty`, `debug_description_full`, `debug_description_empty`,
  `debug_description_after_setters`, `mirror_full`, `mirror_after_setters`.
- U19. The `Codable` form: which keys and value types `encode(to:)` writes (observed through
  `JSONEncoder` with sorted keys and unescaped slashes), for a full and an empty value, and that
  decoding gives back an equal value. Probes: `codable_json_shape`, `codable_json_shape_empty`,
  `codable_round_trip`.
- U20. `URLQueryItem`: equality (a `nil` and an empty value), hashing, `description`,
  `debugDescription`, and mirror children with a value, with a `nil` value, and with an empty
  name and value, and that the initializer stores text without encoding it. Probes:
  `URLQueryItem_equal`, `URLQueryItem_in_set`, `URLQueryItem_dictionary_key`,
  `URLQueryItem_description`, `URLQueryItem_description_nil_value`,
  `URLQueryItem_description_empty_strings`, `URLQueryItem_debug_description_nil_value`,
  `URLQueryItem_debug_description_empty_strings`, `URLQueryItem_mirror`,
  `URLQueryItem_mirror_nil_value`, `URLQueryItem_mirror_empty_strings`,
  `URLQueryItem_init_keeps_text_unencoded`.
- U21. Value semantics of both structs (a copy does not follow later changes). Probes:
  `copy_is_independent`, `URLQueryItem_copy_is_independent`.

## Probes

- Compile probes (§7.5 item 2), one per symbol, named `compile_<symbol>`; each only binds the
  symbol to a variable of its documented type (a key path for a property, a function type for an
  initializer or method) and records `compiled: true`. `api-docs` names the compile probe of each
  symbol in `compileProbe`. The conformances are checked by `compile_URLComponents_conformances`
  and `compile_URLQueryItem_conformances`, and `ReferenceType` by the two `…_reference_type`
  probes, which need `NSURLComponents` and `NSURLQueryItem` to exist as types.
- Behavior probes: at least three per symbol (a plain case, a boundary, an interaction with
  another member or with `URL`, `JSONEncoder`, `Set`), plus the probes of U1–U21.
- About one probe in five is in the holdout tree, spread over every symbol group above; compile
  probes are all public.
- No probe depends on time, locale, the network, or the file system. The one `file:` URL is
  built from a string and never opened.

## What was checked on Linux, and what was not

- All probes of the area were built and run once on Linux through `tools/conform` before the
  holdout share was moved out. The Linux toolchain's own Foundation resolves `import Foundation`
  there in M1, so this run says that the probes compile and finish without stopping the host
  against an implementation of the same API; it is not an oracle observation and no value from it
  is recorded here.
- One probe did not build in that run: `compile_URLQueryItem_reference_type` (the toolchain's
  Foundation has no `URLQueryItem.ReferenceType`). D-item lists the conformance, so the probe
  stays and the oracle decides.

## Module placement in M1 (decision for the supervisor to record as an ADR)

- Situation: step 3 of §7.6 asks for public declarations with `nashiUnimplemented` bodies. §6.4
  puts them in `Sources/Foundation/`, but until M2 the package is built with the unmodified
  toolchain (before M2 only pure Swift was to be written), whose own `Foundation` module is what
  ProbeKit, the hosts, and every probe import. `Package.swift` has no `Foundation` target, a target
  of that name would shadow the toolchain's module for the whole package, and `Package.swift` is a
  critical path this role does not edit.
- Decision: the declarations are written to `Sources/Foundation/URLComponents.swift` in the shape
  §6.4 and R8 ask for, checked by `tools/lint-integrity` against `api-docs/Foundation.json`, and
  left outside every target. `harness/build-request` builds the package without compiling them.
  They refer to `URL`, which the area `Foundation/URL` declares; `ReferenceConvertible` is left
  off the declarations until `NSObject` exists (M2).
- Consequence for step 6: in M1 the Linux side of this area's probes runs against the toolchain's
  Foundation. Whether M1 implements value types in a module of another name, re-exports
  swift-foundation (§6.1 asks to reuse it for value types), or defers implementation to M2 is a
  decision above this unit.
- Rejected: adding a `Foundation` target now (breaks every other target's `import Foundation`
  before M2); putting the declarations in `NashiRuntime` (wrong module, and §7.5 item 5 would no
  longer see them); writing no declarations (step 3 would be skipped silently).
- `api-docs/Foundation.json` is one file shared by every Foundation area. This unit's commit holds
  only this area's entries; units that merge in another order will meet in that file.
