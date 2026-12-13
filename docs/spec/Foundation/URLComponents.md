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
| D-ref-item | https://developer.apple.com/documentation/foundation/nsurlqueryitem/init(name:value:) , `…/nsurlqueryitem/name` , `…/nsurlqueryitem/value` , https://developer.apple.com/documentation/foundation/nscopying/copy(with:) |
| OSS-pin | the same file at the commit Nashi vendors (ADR-0041), https://github.com/swiftlang/swift-foundation/blob/5fa10afe2b806f979c8a888e8bdeef0b321bf33c/Sources/FoundationEssentials/URL/URLComponents.swift , and the table of allowed characters in `URLParser.swift` beside it; in the repository under `ThirdParty/swift-foundation` |
| D-ref-members | the member pages of `NSURLComponents`, `https://developer.apple.com/documentation/foundation/nsurlcomponents/<member>`; the exact URLs are the `url` fields of the `NSURLComponents.*` entries in `api-docs/Foundation.json` (fetched 2026-12-08) |
| OSS-objc | swift-foundation's `URLComponents_ObjC.swift` at the pinned commit, https://github.com/swiftlang/swift-foundation/blob/5fa10afe2b806f979c8a888e8bdeef0b321bf33c/Sources/FoundationEssentials/URL/URLComponents_ObjC.swift , in the repository under `ThirdParty/swift-foundation` |
| RFC | RFC 3986, which D-type names as the grammar the type follows: https://www.rfc-editor.org/rfc/rfc3986 |

### M1, before the first oracle run (historical)

No oracle observation exists yet for this area; every line marked "Unspecified" is to be settled
by the golden of the probe named beside it, and where a golden and a page disagree the golden
decides (PROMPT.md §3).

### M4 oracle coverage

The oracle has run for U1 to U32 and U34 (A31 covers part of U31). Every public probe under
`conformance/probes/Foundation/URLComponents/` has a golden under
`conformance/goldens/Foundation/URLComponents/`, including the conditional casts and the
class and bits of the resulting optional reference (A33) and the masked descriptions of
direct and bridged query items (A34). Six earlier versions of probes
of a program's own subclass of `NSURLComponents` retired without goldens ("Retired probes").
Three more public probes of such a subclass (`NSURLComponents_subclass_convert_inherited`,
`..._convert_designated`, `..._copy_direct_bits_zero`) were discarded after the simulator's
process ended without recording values on oracle request 001797124854670-89ec35d2
("Ended the process").
N9 and N10 describe the remaining subclass questions. For U31 the oracle recorded
14 additional public goldens after the probe rename (A31 a–d, f). The next six cover
five valid assignments bounding the failures in request 001797128026326-85f7b6ac
and a call with the `url:` label (A31 b, e). Two more record port identity after
assigning a Boolean and after parsing a URL (A31 f). Four more cover setting and
clearing host, fragment, user and password fields (A31 g). N15 describes the remaining gaps.

The goldens of the probes added for U27 to U30 (`bridge_*`, `URLQueryItem_bridge_*`,
`NSURLComponents_class_name`, `NSURLQueryItem_init_class_name`,
`NSURLComponents_subclass_copy_type`, the two `NSURLComponents_subclass_*_init_type` probes,
the four `*_password_*_colon` probes of U29 and `NSStringFromClass_*`), and their holdout goldens under `conformance/goldens/_holdout/`, were
written by the oracle into the item's worktree and are committed by the runner's golden-commit
step, not by an author (§2.3.3). "Answered by the oracle run" states what the goldens record, item by item of
"Unspecified"; where a golden and a page disagree the golden decides (PROMPT.md §3). What no
public golden records is under "Not probed".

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
- M4 also covers the reference types `NSURLComponents` and `NSURLQueryItem`, their initializers
  `init()` and `init(name:value:)` respectively, copying, the query item's `name` and `value`,
  and conversions to and from the structures (T1). A31 records coverage of the additional
  `NSURLComponents` members in T4. The `URL:` initializer spelling remains open (N15). Coding for
  `NSURLQueryItem` remains out of scope (`membersTranscribed: false`).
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
- U22 (was N1). The whole table of what each decoded setter writes for each ASCII character (R68):
  every code 0 to 127 set as `a<c>b` through `user` (with a host), `password` (with a user and
  host), `host`, `path` (as `/a<c>b`, so after the first segment), `query`, `fragment`, and as an
  item name and an item value through `queryItems`, reading the percent-encoded getter (the query
  for the items). Each probe records one array of 128 strings, element `i` for code `i`, with
  `(nil)` for a `nil` getter. Probes: `ascii_table_user`, `ascii_table_password`,
  `ascii_table_host`, `ascii_table_path`, `ascii_table_query`, `ascii_table_fragment`,
  `ascii_table_query_item_name`, `ascii_table_query_item_value`.
- U23 (was N2). A user set as text holding `:`, written out by `string` and parsed again: what
  `user` and `password` read then (the whole text in the user, or split at the first `:`).
  Probe: `user_with_colon_reparsed` (A5's user text).
- U24 (was N3). Whether `percentEncodedUser` and `percentEncodedPassword` accept an unescaped `:`
  (the value stored and `string`), against the escaped form one step short of it. Probes:
  `percentEncodedUser_set_unescaped_colon`, `percentEncodedPassword_set_unescaped_colon` (input
  `a:b`; the call may end the process), `percentEncodedUser_set_escaped_colon`,
  `percentEncodedPassword_set_escaped_colon` (input `a%3Ab`).
- U25 (was N4). `URLQueryItem` with a `nil` value against one with an empty value and the same
  name under `==`. Probe: `URLQueryItem_nil_value_equals_empty_value`.
- U26 (part of N6). The two classes as far as `api-docs` transcribes them. `NSURLComponents()`
  [D-ref, `https://developer.apple.com/documentation/foundation/nsurlcomponents/init()`] makes an
  object of exactly that class; `copy(with:)` gives an `NSURLComponents`, and whether it is the
  receiver itself. `NSURLQueryItem(name:value:)` stores the name and value as given (a `nil`
  value, empty strings, text with `&`, `=`, space, `%`, `+`, non-ASCII); `copy(with:)` gives an
  `NSURLQueryItem` with the same name and value, and whether it is the receiver itself (the class
  is immutable, so either is possible). Each identity probe keeps both objects alive to the end.
  Probes: `NSURLComponents_init_type`, `NSURLComponents_copy_type`,
  `NSURLComponents_copy_distinct`, `NSURLComponents_copy_of_reference_type`,
  `NSURLQueryItem_init`, `NSURLQueryItem_init_nil_value`, `NSURLQueryItem_init_empty_strings`,
  `NSURLQueryItem_init_keeps_text_unencoded`, `NSURLQueryItem_fields_in_components`,
  `NSURLQueryItem_copy_fields`, `NSURLQueryItem_copy_nil_value`, `NSURLQueryItem_copy_identity`.
  The bridging members of the two structures are not public API and no probe calls them (R29);
  the conversions are probed through `as` (U27), which the M1 Linux toolchain could not build and
  the target's build does.
- U27 (was N6). The `as` conversions between each structure and its class [D-ref; OSS-pin]: a
  value through its object and back (full components with escapes and a port, empty components,
  components built by setters with a port beyond 16 bits and a `nil` item value), the class of the
  object a value converts to, `NSURLComponents()` converted to a value, the copy of a converted
  object converted back, the casts `Any as? NSURLComponents` and `Any as? URLComponents`; a query
  item to its object (name and value read through the object), an object with a `nil` value to a
  query item, and empty strings through the object and back. Probes: `bridge_value_round_trip`,
  `bridge_value_round_trip_empty`, `bridge_value_round_trip_after_setters`,
  `bridge_value_to_object_class`, `bridge_object_init_to_value`, `bridge_object_copy_to_value`,
  `bridge_any_dynamic_cast`, `URLQueryItem_bridge_to_object`,
  `URLQueryItem_bridge_from_object_nil_value`, `URLQueryItem_bridge_round_trip_empty_strings`.
- U28 (was N7). The class of the objects the two classes make, by `NSStringFromClass`
  [D-ref, `https://developer.apple.com/documentation/foundation/nsstringfromclass(_:)`]:
  `NSURLComponents()` (A26 shows only that it is not exactly `NSURLComponents`; the candidates are
  [OSS-pin]'s `_NSSwiftURLComponents` or another name), the object a value converts to, and
  `NSURLQueryItem(name:value:)`. A program's own subclass of `NSURLComponents`: the inherited
  `init()` (the object's class and its value), a designated initializer of its own that calls
  `super.init()` (whether it builds, the stored property, the value), and the class of its copy
  (the subclass, another `NSURLComponents`, or the receiver). Probes:
  `NSURLComponents_class_name`, `bridge_value_to_object_class`, `NSURLQueryItem_init_class_name`,
  `NSURLComponents_subclass_copy_type` for the direct cast, and
  `NSURLComponents_subclass_copy_class_name` and `NSURLComponents_subclass_copy_object_bits_zero`
  for the conditional cast after storing the copy as `Any` (A33). One step short of the two retired probes that read the
  value (`NSURLComponents_subclass_inherited_init`, `NSURLComponents_subclass_designated_init`;
  "Retired probes"), with no conversion and no read of the stored property, `NSURLComponents_subclass_inherited_init_type`
  and `NSURLComponents_subclass_designated_init_type`, which record only whether the object is
  exactly of the subclass and is an `NSURLComponents`.
- U29 (was N8). Whether the parser takes an unescaped `:` in a password, as A24 shows the
  percent-encoded setters do: `http://u:a:b@h` through `init(string:)` (the encoded user,
  password and `string`), through `init(string:encodingInvalidCharacters: false)`, and through
  `URL(string:)` (`user`, `password`, `absoluteString`, or `nil`); one step short of it, the
  escaped `http://u:a%3Ab@h` through `init(string:)` and `URL(string:)`. The answers that differ:
  the URL is rejected (`parsed: false`), the colon is kept, or it is escaped to `%3A`. Probes:
  `init_string_password_unescaped_colon`, `init_encoding_false_password_unescaped_colon`,
  `url_password_unescaped_colon`, `init_string_password_escaped_colon`,
  `url_password_escaped_colon` (`password_with_colons` already shows the decoded password
  `a:b:c` through `init(string:)`, A5).
- U30. The name `NSStringFromClass(_:)` [D-ref of U28] gives a Swift class of the program's
  own, which the page does not state for Swift: the module-qualified `Module.Name`, a mangled
  `_Tt…` name, or another form, and whether the kind of declaration changes it. Inputs: a
  top-level root class, a class nested in a struct, a class local to a function, a `private`
  top-level class, a generic class at `Int` and at `String`, top-level subclasses of `NSObject`
  and of `NSURLComponents`, and, for contrast, `NSObject`, `NSURLComponents` and
  `NSURLQueryItem` themselves. Each probe masks the probe host's module name (plain and
  length-prefixed) and a private discriminator's 32-character hash, which differ between builds,
  and records whether the name starts with `_Tt`. Probes: `NSStringFromClass_top_level_class`,
  `NSStringFromClass_nested_class`, `NSStringFromClass_local_class`,
  `NSStringFromClass_private_class`, `NSStringFromClass_generic_class`,
  `NSStringFromClass_NSObject_subclasses`, `NSStringFromClass_framework_classes`.

- U32. Whether `description` and `debugDescription` of an `NSObject` subclass instance, which the
  class page gives only as text of the class name and address, use the same name as
  `NSStringFromClass(_:)` (U30) for each kind of declaration: `<module>.Name` or the mangled
  `_Tt` name, and whether the two properties agree. Inputs: instances of a top-level class, a
  class nested in a type, a class local to a function, a `private` class and a generic class at
  `Int`; the module, the private hash and the address are masked. Probe:
  `NSObject_description_class_kinds` (records `<kind>Description` and `<kind>DebugDescription`).
  The oracle answered it (A32).

- U34. How does the description of an `NSURLQueryItem` distinguish absent and empty
  fields, and does a bridged item use the same format? [OSS-objc] defines no description
  override for the concrete item. The oracle answered the six public cases in A34.

- U31. The members of `NSURLComponents` beyond `init()` and `copy(with:)` (T4). [D-ref-members]
  pairs each with the structure's member of the same name; [OSS-objc] has the object that
  `NSURLComponents()` makes (`_NSSwiftURLComponents`, A28) answer each by its held
  `URLComponents`: the text getters and setters as the value's, `path` set to `nil` storing the
  empty path, `port` as the value's port boxed in an `NSNumber` (and set through its `intValue`),
  each `rangeOf…` as the value's range measured in UTF-16 units of `string` with
  `{NSNotFound, 0}` when `string` or the range is `nil`, and `init?(string:)` and
  `init?(url:resolvingAgainstBaseURL:)` failing where the value's `init?(string:)` fails, the
  latter parsing the URL's `absoluteString` when `resolve` is true and its `relativeString`
  otherwise. A31 records the public observations, including the nil path and port setters.
  N15 lists the remaining gaps. These were the questions for the oracle.
  - (a) whether each getter of an object equals the value's member for the same input string
    (inputs: `https://u:p@h.example:8080/a%20b?q=1&r#f`, `mailto:a@b`, `//h/p`, the empty string),
    and `rangeOfHost` and `rangeOfPort` of the first as `location`/`length` pairs, and of a
    string with non-ASCII host `https://例え.jp/` (UTF-16 against the value's `String.Index`);
  - (b) what a setter does with input the value's percent-encoded setter rejects: a scheme `1a`,
    a port `-1` (`NSNumber(value: -1)`), `percentEncodedUser` `a b` and `percentEncodedHost`
    `[`. Open answers: the property keeps its old value, takes `nil`, takes the text, or the
    process ends (bounded by a probe that records `before` ahead of the assignment and `after`
    following it);
  - (c) whether `NSURLComponents(string: "a b")` is `nil` while
    `NSURLComponents(string: "a b", encodingInvalidCharacters: true)` is not, and what the latter's
    `percentEncodedPath` is;
  - (d) whether `NSURLComponents(url:resolvingAgainstBaseURL:)` of
    `URL(string: "b", relativeTo: URL(string: "https://h/a/"))` gives `string` `https://h/a/b` for
    `true` and `b` for `false`;
  - (e) whether the spelling `NSURLComponents(URL:resolvingAgainstBaseURL:)` compiles at all
    for a Swift caller on the oracle: [D-ref-members] lists it twice under that name, once as a
    designated and once as a convenience initializer imported from the class's factory method,
    beside the lower-case `init?(url:resolvingAgainstBaseURL:)`; open answers: it builds and
    behaves as the lower-case one, it builds with a deprecation or renaming warning, or the
    compiler rejects it as unavailable (a compile probe's diagnostic tells them apart);
  - (f) whether `port` returns a new `NSNumber` each read or the one set (the page declares it
    `@NSCopying`): `===` of two reads after `c.port = n`, and `c.port === n`.
  - (g) how the encoded and decoded fields and `string` change when setting and clearing
    `encodedHost`, `percentEncodedFragment`, `percentEncodedPassword` and the decoded
    `user` and `password` together.

## Answered by the oracle run

Each line states only what the named public golden under
`conformance/goldens/Foundation/URLComponents/` records (iOS 26.2), with the probe's input. `F` is
the string `https://user:pass@example.com:8443/a/b%20c?q=1&r=two%20words#frag%2Fx`. Ranges are
`[lower, upper]` offsets into `string`.

- A1 (U1). `init(string:)` gives `nil` for `1http://example.com` (`init_string_scheme_starting_with_digit`)
  and for `http://[::1/x` (`init_string_unclosed_bracket`). It gives a value for the empty string
  (`init_string_empty`: no scheme, host, query or fragment, empty path, `string` empty), for
  `http://example.com/a b` (`init_string_space`: `string` is `http://example.com/a%20b`), for
  `http://example.com/%zz` (`init_string_invalid_percent`: `percentEncodedPath` is `/%25zz`), for
  `http://example.com/#a#b` (`init_string_second_number_sign`: `percentEncodedFragment` is `a%23b`)
  and for `http://bücher.example/` (`init_string_non_ascii_host`).
- A2 (U2). `init(string:)` therefore encodes what is not valid, as `encodingInvalidCharacters: true`
  does. With `false`, a string with spaces gives `nil` (`init_encoding_false_spaces`) and `F`
  parses as with the one-argument form (`init_encoding_false_valid`). With `true`:
  `http://example.com/100%` has `percentEncodedPath` `/100%25` (`init_encoding_true_lone_percent`);
  spaces in path, query and fragment each become `%20` (`init_encoding_true_spaces`); a non-ASCII
  host becomes its IDNA form and non-ASCII path and query text becomes UTF-8 escapes
  (`init_encoding_true_non_ascii`).
- A3 (U3). `URLComponents()`: every optional component and `queryItems` are `nil`, `path` is empty
  (`init_empty_defaults`); `string` is the empty string (`init_empty_string`); `url` is not `nil`
  and its `absoluteString` is empty (`url_empty_components`); the value equals
  `URLComponents(string: "")` (`init_empty_equals_empty_string`).
- A4 (U4). Case is kept and significant: `HTTP://example.com/` and `http://example.com/` are not
  equal (`equatable_scheme_case`); `string` of `http://example.com/%7Euser/%e9?x=%41` is that same
  text (`string_preserves_parsed_encoding`); `%e9%E9` stays as written
  (`percentEncodedFragment_hex_case_kept`).
- A5 (U5), the decoded setters. Kept unencoded in every one of user, password, query and fragment:
  ASCII letters and digits of the inputs and `-._~!$&'()*+,;=` (`user_set_allowed_punctuation`,
  `password_set_allowed_punctuation`, `query_set_allowed_punctuation`,
  `fragment_set_allowed_punctuation`); query and fragment also keep `:@/?` (same two goldens).
  - user: of `a b:c@d/é?#[]` the `:` stays and space, `@`, `/`, `é`, `?`, `#`, `[`, `]` are
    escaped; `string` is `http://a%20b:c%40d%2F%C3%A9%3F%23%5B%5D@example.com/`
    (`user_set_encodes`). The getter `user` still returns the whole text given.
  - password: of `p@ss:w/rd #?é` the `:` stays and `@`, `/`, space, `#`, `?`, `é` are escaped
    (`password_set_encodes`).
  - path: space, `?`, `#`, `%` are escaped, `/` stays (`path_set_encodes`); `[]{}|\^` and the
    backquote, `<`, `>`, `"` are all escaped (`path_set_brackets_and_other_ascii`); non-ASCII is
    escaped as UTF-8 (`path_set_non_ascii`); the setter does not recognize an escape in its input:
    `/100%25` is stored as `/100%2525` (`path_set_already_encoded_text`).
  - query: space, `é`, `#`, `[`, `]` are escaped, `=` and `&` stay (`query_set_encodes`).
  - fragment: space, `#`, `é` are escaped, `/` and `?` stay (`fragment_set_encodes`).
  - Escapes are written with upper-case hex digits in every golden above.
- A6 (U6). A non-ASCII host, set or parsed: `host` returns the Unicode text, `encodedHost` and
  `string` carry the IDNA form (`xn--bcher-kva.example` for `bücher.example`), and
  `percentEncodedHost` returns UTF-8 escapes (`b%C3%BCcher.example`) (`host_set_non_ascii`,
  `init_string_non_ascii_host`, `encodedHost_get_punycode`, `encodedHost_set_punycode`). A host
  with an escape (`ex%61mple.com`) is decoded by `host` and returned as written by both encoded
  getters (`host_get_decodes`). IPv6: `host` includes the brackets (`init_string_ipv6`,
  `host_set_ipv6_literal`); `[fe80::1%25en0]` reads back through `host` as `[fe80::1%en0]` and
  through both encoded getters as written (`host_ipv6_zone`). `file:///dir/x` has an empty,
  non-`nil` host (`host_empty_authority`). Setting `encodedHost` and then `host` leaves the second
  value in both (`encodedHost_set_then_host_set`).
- A7 (U7). `port = 99999` is stored and written (`port_set_beyond_16_bits`). `http://example.com:/p`
  has a `nil` port while `string` keeps the `:` (`port_empty_in_string`), and `rangeOfPort` of
  `http://example.com:/` is `nil` (`rangeOfPort_zero_length`). `http://example.com/` has a `nil`
  port: none is derived from the scheme (`port_absent`).
- A8 (U8). Escapes that are not UTF-8 (`%FF`): `path` is the empty string (`path_get_invalid_utf8`),
  `query` and `fragment` are `nil` (`query_get_invalid_utf8`, `fragment_get_invalid_utf8`), and the
  item `a=%FF` has the name `a` and a `nil` value (`queryItems_invalid_utf8_value`). The encoded
  getters return the text as written.
- A9 (U9). `+` is not a space, in `query` and in item values (`query_plus_sign_kept`,
  `queryItems_decodes`, `percentEncodedQuery_set`); `;` does not separate items
  (`queryItems_semicolon_not_a_separator`); the query `&a&&=b&c=&` gives the six items the page's
  rules predict (`queryItems_empty_pairs`). The `queryItems` setter escapes `&`, `=`, space and
  non-ASCII inside a name or value and keeps `+` and `;` (`queryItems_set_special_characters`,
  `percentEncodedQueryItems_after_query_items`). An empty array gives the query `""` and the
  string a trailing `?` (`queryItems_set_empty_array`); `nil` removes it (`queryItems_set_nil`).
- A10 (U10). `string` is `nil` for host `example.com` with path `x/y`
  (`string_authority_with_relative_path`), as `url` is (`url_authority_with_relative_path`); `url`
  is `nil` for the path `//x/y` without authority (`url_double_slash_path_without_authority`).
  Only a user: `//user@` and `host` reads as empty (`string_user_without_host`). Host and password
  without user: `//:secret@example.com` and `user` reads as empty (`string_password_without_user`).
  Empty query and fragment: `http://example.com?#` (`string_empty_query_and_fragment`). Only a
  scheme: `x:` (`string_scheme_only`).
- A11 (U11). The path `a:b/c` set on an empty value is stored as `a%3Ab/c`, in `percentEncodedPath`
  and in `string` (`string_colon_in_first_path_segment`); parsing `a:b/c` gives the scheme `a` and
  the path `b/c` (`init_string_colon_in_first_segment`).
- A12 (U12). `string` of a parsed value is the parsed text (`init_string_then_string`,
  `string_preserves_parsed_encoding`); dot segments stay in `path` (`path_dot_segments_kept`).
- A13 (U13). `host = nil`, `encodedHost = nil` and `percentEncodedHost = nil` on
  `http://example.com/p` all give `http:/p` (`host_set_nil`, `encodedHost_set_nil`,
  `percentEncodedHost_set_nil`). `user = nil` or `percentEncodedUser = nil` while a password
  remains: `user` reads as the empty string and `string` keeps `:password@` (`user_set_nil`,
  `percentEncodedUser_set_nil`). `fragment = ""` leaves a trailing `#` (`fragment_set_empty`);
  `nil` removes the delimiter for fragment, query, port, password and scheme (`fragment_set_nil`,
  `query_set_nil`, `port_set_nil`, `percentEncodedPassword_set_nil`, `scheme_set_nil`).
  `path = ""` on `http://example.com/a/b` gives `http://example.com` (`path_set_empty`).
- A14 (U14). For `F`: scheme `[0, 5]`, user `[8, 12]`, host `[18, 29]`, port `[30, 34]`, path
  `[34, 42]`, fragment `[61, 69]` (`rangeOf…_full`); the same value built with setters has password
  `[13, 17]`, query `[43, 60]`, fragment `[61, 67]` (`rangeOf…_after_setters`). For
  `scheme://:@/?#`: password `[10, 10]`, host `[11, 11]`, query `[13, 13]`, fragment `[14, 14]`
  (`rangeOf…_zero_length`). The IPv6 host range covers the brackets (`rangeOfHost_ipv6_literal`:
  `[7, 12]` in `http://[::1]:80/`). The path of the empty string is `[0, 0]` (`rangeOfPath_absent`).
  Absent scheme, user, password, port and query give `nil` (`rangeOf…_absent`). Offsets count the
  escaped text (`rangeOfPath_non_ascii_before`).
- A15 (U15). Unresolved, the relative URL `c/d?x=1` gives its own parts only
  (`init_url_relative_unresolved`); resolved against its base it gives the merged absolute form,
  `http://example.com/a/c/d?x=1` (`init_url_relative_resolved`). An absolute URL gives the same
  value as its string does (`init_url_absolute`, `init_url_absolute_resolving`,
  `init_url_matches_string`).
- A16 (U16). `url(relativeTo:)` with components that have no scheme keeps the base: `baseURL` is
  the base, `relativeString` is the components' own string, and `absoluteString` is the resolved
  form, for a path with query, a query alone and a fragment alone (`url_relative_to_base`,
  `url_relative_to_query_only`, `url_relative_to_fragment_only`). Components with a scheme give a
  URL without base (`url_relative_to_with_scheme`). A `nil` base gives the same as `url`
  (`url_relative_to_nil`).
- A17 (U17). A parsed value equals the one built by setters, and their hashes agree
  (`equatable_parsed_and_built`); `path = "a b"` equals `percentEncodedPath = "a%20b"`
  (`equatable_encoded_and_unencoded_setters`); an absent and an empty query differ
  (`equatable_nil_and_empty_query`). Equality is of the encoded form: `F` decoded from its own
  JSON is not equal to `F`, because the fragment comes back as `frag/x` and not `frag%2Fx`
  (`codable_round_trip`).
- A18 (U18). `description` and `debugDescription` are the value of `string`, empty for an empty
  value (`description_full`, `description_empty`, `debug_description_full`,
  `debug_description_empty`, `debug_description_after_setters`). The mirror has the display style
  `struct` and, for `F`, the children `scheme`, `user`, `password`, `host`, `port`, `path`,
  `queryItems`, `fragment` in that order, each described by its decoded value (`mirror_full`,
  `mirror_after_setters`).
- A19 (U19). Encoded to JSON, `F` is an object keyed by `fragment`, `host`, `password`, `path`,
  `port`, `query`, `scheme`, `user`, with decoded strings and the port as a number
  (`codable_json_shape`); an empty value is `{"path":""}` (`codable_json_shape_empty`).
- A20 (U20). `URLQueryItem`: the description is `name=value`, the name alone for a `nil` value and
  `=` for an empty name with an empty value (`URLQueryItem_description_nil_value`, `URLQueryItem_description_empty_strings`); the debug description
  is the same in the two cases recorded, the `nil` value and the empty strings
  (`URLQueryItem_debug_description_nil_value`, `URLQueryItem_debug_description_empty_strings`). The mirror has the children
  `name` and `value` and the style `struct` (`URLQueryItem_mirror…`). Items with the same name and
  value are equal with equal hashes; a different name or value is unequal (`URLQueryItem_equal`).
  The initializer stores text as given (`URLQueryItem_init_keeps_text_unencoded`).
- A21 (U21). A copy keeps its own state (`copy_is_independent`, `URLQueryItem_copy_is_independent`).
- A22 (U22). Of the ASCII codes 0 to 127, every setter keeps the letters and digits and escapes
  every other code it does not keep, with two upper-case hex digits. Kept besides: user and
  password `!$&'()*+,-.:;=_~` (`ascii_table_user`, `ascii_table_password`); host the same without
  `:` (`ascii_table_host`); path, after its first segment, the user set plus `/` and `@`
  (`ascii_table_path`); query and fragment the path set plus `?` (`ascii_table_query`,
  `ascii_table_fragment`); an item name or value `!$'()*+,-./:;?@_~`, so `&` and `=` are escaped
  there and `+` is kept (`ascii_table_query_item_name`, `ascii_table_query_item_value`). No getter
  is `nil` in any table.
- A23 (U23). The user `a b:c@d/é?#[]`, written out and parsed again, reads as the user `a b` and
  the password `c@d/é?#[]`: the `:` the setter kept splits the user information
  (`user_with_colon_reparsed`).
- A24 (U24). `percentEncodedUser = "a:b"` (with the host `h`) is accepted and stored as given,
  `string` `//a:b@h` (`percentEncodedUser_set_unescaped_colon`); `percentEncodedPassword = "a:b"`
  (user `u`) likewise, `string` `//u:a:b@h` (`percentEncodedPassword_set_unescaped_colon`). The
  escaped `a%3Ab` is kept as written in both (`percentEncodedUser_set_escaped_colon`,
  `percentEncodedPassword_set_escaped_colon`).
- A25 (U25). An item with a `nil` value and one with an empty value under the same name are not
  equal (`URLQueryItem_nil_value_equals_empty_value`).
- A26 (U26). `NSURLComponents()` is an object of a class other than `NSURLComponents`
  (`NSURLComponents_init_type`); its copy is an `NSURLComponents` and not the receiver
  (`NSURLComponents_copy_type`, `NSURLComponents_copy_distinct`), also when made through
  `URLComponents.ReferenceType` (`NSURLComponents_copy_of_reference_type`).
  `NSURLQueryItem(name:value:)` keeps the name and value as given: `n` and `v`, a `nil` value,
  empty strings, `a b&c=` and `%41+é` (`NSURLQueryItem_init`, `NSURLQueryItem_init_nil_value`,
  `NSURLQueryItem_init_empty_strings`, `NSURLQueryItem_init_keeps_text_unencoded`), and its fields
  set as an item give the query `a%20b=c%26d` (`NSURLQueryItem_fields_in_components`); its copy is
  an `NSURLQueryItem` with the same name and value, a `nil` value included, and not the receiver
  (`NSURLQueryItem_copy_fields`, `NSURLQueryItem_copy_nil_value`, `NSURLQueryItem_copy_identity`).
- A27 (U27). A value through its object and back is equal to it and keeps its encoded
  components: `https://u%40x:p%3Aq@example.com:8443/a%20b/c?q=1&r=two%20words#frag%2Fx` with the
  port 8443 (`bridge_value_round_trip`); the empty value, with `nil` scheme, host and query and
  the empty path (`bridge_value_round_trip_empty`); and a value built by setters with the port
  70000, the path `a b` and the items `k` (no value) and `x=y&z`, which reads back
  `http://h:70000/a%20b?k&x=y%26z` with two items, the first value `nil`
  (`bridge_value_round_trip_after_setters`). A converted value is an object of a class other
  than `NSURLComponents`, named `_NSSwiftURLComponents` (`bridge_value_to_object_class`).
  `NSURLComponents()` converts to the empty value (`bridge_object_init_to_value`); the copy of
  the object of `ftp://h/p?q#f` converts to a value equal to it (`bridge_object_copy_to_value`).
  `Any` holding the value casts to `NSURLComponents`, and `Any` holding its object casts to
  `URLComponents` with the same `string` (`bridge_any_dynamic_cast`). A query item converts to an
  object with its name and value, `a b&c` and `d=e%`, of a class other than `NSURLQueryItem`
  (`URLQueryItem_bridge_to_object`); an object with a `nil` value converts to an equal item with a
  `nil` value (`URLQueryItem_bridge_from_object_nil_value`), and empty strings go through the
  object and back (`URLQueryItem_bridge_round_trip_empty_strings`).
- A28 (U28). `NSURLComponents()` is an object of the class `_NSSwiftURLComponents`
  (`NSURLComponents_class_name`), and `NSURLQueryItem(name:value:)` one of `_NSSwiftURLQueryItem`
  (`NSURLQueryItem_init_class_name`). The copy of an object of a program's own subclass of
  `NSURLComponents`, made by its inherited `init()` and copied with a direct
  `copy(with: nil) as AnyObject` cast, is neither of that subclass nor an
  `NSURLComponents`, and is not the receiver (`NSURLComponents_subclass_copy_type`), nor an
  object of `NSObject` or of nine other classes and protocols
  (`NSURLComponents_subclass_copy_is_object_kinds`, `NSURLComponents_subclass_copy_is_value_kinds`);
  its goldens fit a null reference (A33). Both answers contradict what U26 reads in [D-ref]: the
  initializers make objects of other classes, and `copy(with:)`, documented to return a new
  instance, returns no `NSURLComponents` for that subclass. The
  object the inherited `init()` makes is exactly of that subclass and is an `NSURLComponents`
  (`NSURLComponents_subclass_inherited_init_type`), and so is the object a designated
  initializer of the subclass's own makes after calling `super.init()`
  (`NSURLComponents_subclass_designated_init_type`).
- A29 (U29). `http://u:a:b@h` parses through `init(string:)` and through
  `init(string:encodingInvalidCharacters: false)` with the encoded user `u`, the encoded password
  `a:b` and `string` as given (`init_string_password_unescaped_colon`,
  `init_encoding_false_password_unescaped_colon`), and through `URL(string:)` with the user `u`,
  the password `a:b` and `absoluteString` as given (`url_password_unescaped_colon`): both parsers
  end the user at the first `:`. The escaped `http://u:a%3Ab@h` keeps `a%3Ab` as the encoded
  password, decoded `a:b` (`init_string_password_escaped_colon`), and `URL(string:)` gives the
  user `u` and the password `a%3Ab` (`url_password_escaped_colon`).
- A30 (U30). `Foundation/NSCoding/compile_func_NSStringFromClass` checks the shared
  declaration in `api-docs/Foundation.json`. The following probes also answer the
  `NSObject` and top-level Swift class questions in [NSCoding Y13](NSCoding.md).
  `NSStringFromClass(_:)` gives `<module>.URLComponentsProbeTopLevelRoot` for a
  top-level root class, not mangled (`NSStringFromClass_top_level_class`), and the same
  `Module.Name` form for top-level subclasses of `NSObject` and of `NSURLComponents`
  (`NSStringFromClass_NSObject_subclasses`); `NSObject`, `NSURLComponents` and `NSURLQueryItem`
  give their own names (`NSStringFromClass_framework_classes`). Every other kind tested here
  gives the mangled `_Tt` name: `_TtCV<mangledModule>29URLComponentsProbeOuterStruct5Inner` for a
  class nested in a struct (`NSStringFromClass_nested_class`), `_TtCF<mangledModule>60probe_…FC8ProbeKit8RecorderT_L_5Local`
  for a class local to the probe function (`NSStringFromClass_local_class`),
  `_TtC<mangledModule>P33_<hash>30URLComponentsProbePrivateClass` for a `private` top-level class
  (`NSStringFromClass_private_class`), and `_TtGC<mangledModule>25URLComponentsProbeGenericSi_` and
  `…SS_` for a generic class at `Int` and at `String`, which differ
  (`NSStringFromClass_generic_class`). The page [D-ref of U28] does not state this for Swift; the
  goldens agree with `copySwiftV1DemangledName` of Apple's objc4
  (https://github.com/apple-oss-distributions/objc4, runtime/objc-runtime-new.mm), which reads
  only the `_TtC<module><class>` form of a top-level class as `Module.Class`.
- A31 (U31). The public probes of concrete `NSURLComponents` objects record the following.
  - `NSURLComponents_members_getters` parses
    `https://u:p@example.com:8080/a/b?x=1&y=2#frag`. Both `string` and the URL's
    `absoluteString` equal the input. The scheme is `https`, user `u`, password `p`, host
    `example.com`, integer port 8080, path `/a/b`, query `x=1&y=2` and fragment `frag`.
  - `NSURLComponents_members_ranges` uses the same text with query `x=1`. In that component
    order the location and length pairs are (0,5), (8,1), (10,1), (12,11), (24,4),
    (28,4), (33,3) and (37,4). A new object's host range has location `NSNotFound`
    (recorded as −1) and length 0.
  - `NSURLComponents_members_init_failable` gets nil for `http://a b`. With the URL
    `https://example.com/x?y=1` and resolution off it reads host `example.com` and query `y=1`.
  - `NSURLComponents_members_setters` builds `http://example.org:81/p%20q?a=b#f`
    with path `/p q`. The encoded path is `/p%20q` and the integer port is 81.
    Assigning nil clears the port and makes the path read as an empty string.
  - `NSURLComponents_members_query_items` sets the pairs (`a b`, `c&d`) and (`e`, nil).
    It reads `a b=c&d&e` and `a%20b=c%26d&e` as the decoded and encoded queries.
    Both item arrays have two elements.
  - (a) `NSURLComponents_members_getters_equal_value` records the input string unchanged
    for all four U31 (a) inputs. Scheme, user, password, host, path, percent-encoded path,
    query, fragment and integer port match the value type. For the first input,
    `NSURLComponents_members_ranges_port` gives host (12,9) and port (22,4).
    For `https://例え.jp/`, `NSURLComponents_members_ranges_non_ascii_host` gives
    host (8,14) and path (22,1).
  - `NSURLComponents_members_ranges_nil_string` sets path `b` on `https://h/a`.
    The string becomes nil and the path range is (NSNotFound,0). A new object's path
    has length zero and a location other than NSNotFound.
    `NSURLComponents_members_percent_encoded_path_nil` clears the encoded path of
    `https://h/a` and reads an empty encoded path and string `https://h`.
  - (b) The invalid assignments in U31 (b) ended the process (see "Ended the process",
    request 001797128026326-85f7b6ac). `NSURLComponents_members_setter_valid_scheme`,
    `…_setter_valid_user` and `…_setter_valid_host` read back `a1`, `a%20b` and `[::1]`
    respectively from the scheme, percent-encoded user and percent-encoded host.
    `NSURLComponents_members_port_zero_step` and `…_port_int64_max_step` read back
    0 and Int64.max. For 42.75, NaN, positive infinity and Double.greatestFiniteMagnitude,
    `…_port_fraction`, `…_port_nan`, `…_port_infinity` and `…_port_greatest_finite` record
    the port's `intValue` as 42, 0, Int64.max and Int64.max respectively.
  - (c) `NSURLComponents_members_init_encoding_invalid` gets an object for `a b` both
    with the plain initializer and with `encodingInvalidCharacters: true`. The latter
    reads `a%20b` as its encoded path.
  - (d) For `b` relative to `https://h/a/`, `NSURLComponents_members_init_url_resolving_true`
    reads string `https://h/a/b` and `…_init_url_resolving_false` reads `b`.
    Starting from components for `b`, `NSURLComponents_members_url_relativeTo` records
    absolute string `https://h/a/b` and relative string `b` with that base. The plain
    URL's absolute string is `b`.
  - (e) `compile_NSURLComponents_init_url_resolvingAgainstBaseURL` binds the lower-case
    initializer. Despite its name, `compile_NSURLComponents_initWithUppercaseURLBase`
    also calls `url:` and records a non-nil result for `https://h/a` with resolution on.
    Neither golden establishes whether the upper-case spelling compiles (N15).
  - (f) In `NSURLComponents_members_port_identity`, after assigning `NSNumber(value: 80)`
    the getter returns that same object, two reads are identical and `intValue` is 80.
    In `NSURLComponents_members_port_bool`, assigning `NSNumber(value: true)` gives
    a different object with `intValue` 1. Two reads return the same object.
    In `NSURLComponents_members_port_parsed_identity`, parsing `https://h:81/`
    gives the same object on two reads. Its `objCType` passes the probe's integer
    check. Both the original and the copy read 81 through `intValue`.
  - (g) Each of these probes reads nil from the properties it clears.
    - `NSURLComponents_members_encoded_host` initially reads `h.example`. Setting
      `encodedHost` to `xn--r8jz45g.jp` preserves that spelling in the getter and
      `https://xn--r8jz45g.jp/p`, while `host` reads `例え.jp`. Clearing it leaves `https:/p`.
    - `NSURLComponents_members_percent_encoded_fragment` reads `a%20b` as fragment
      `a b`. Setting the encoded fragment to `x%2Fy` preserves the escape in the
      getter and `https://h/p#x%2Fy`. The fragment reads `x/y`. Clearing the encoded
      fragment leaves `https://h/p`.
    - `NSURLComponents_members_percent_encoded_password` reads `p%20w` as password
      `p w`. Setting the encoded password to `q%3Ar` preserves the escape in the
      getter and `https://u:q%3Ar@h/p`. The password reads `q:r`. Clearing the encoded
      password leaves `https://u@h/p`.
    - `NSURLComponents_members_user_password_setters` reads back the assigned user
      `a b` and password `c:d`. Their encoded forms are `a%20b` and `c:d`, giving
      `https://a%20b:c:d@h/p`. Clearing both leaves `https://h/p`.
- A32 (U32). `description` and `debugDescription` of an `NSObject` subclass instance are the
  same text, `<` the name `NSStringFromClass(_:)` gives (A30) `: 0x` the address `>`, for each
  kind: `<<module>.URLComponentsDescTop: 0x<address>>` for a top-level class,
  `<_TtCC<mangledModule>22URLComponentsDescOuter6Nested: 0x<address>>` for a class nested in a
  class, the `_TtCF…L_5Local` name for a local class, `_TtC<mangledModule>P33_<hash>24URLComponentsDescPrivate`
  for a `private` class and `_TtGC<mangledModule>24URLComponentsDescGenericSi_` for a generic
  class at `Int` (`NSObject_description_class_kinds`). Implemented by `describe` in
  `Sources/Foundation/Root/Description.swift`, which uses `NSStringFromClass(_:)`.

- A34 (U34). `NSURLQueryItem_description_nonempty_value` records
  `<_NSSwiftURLQueryItem <addr>> {name = a, value = b}`.
  The probes replace hexadecimal addresses with `<addr>`. A nil value prints as
  `(null)` (`NSURLQueryItem_description_nil_value`), while an empty value leaves
  the space after the equals sign followed immediately by the closing brace
  (`NSURLQueryItem_description_empty_value`). An empty name leaves the space before
  the comma in `{name = , value = (null)}` (`NSURLQueryItem_description_empty_name_nil_value`).
  `URLQueryItem_bridge_to_object_description_nil_value` and
  `URLQueryItem_bridge_to_object_description_nonempty_value` give the same masked text
  as direct construction for name `a` with nil and `b`, respectively. The masking uses
  `StringProtocol.replacingOccurrences` with `.regularExpression` (Foundation/String,
  `replacing_regex`).

## Not probed

The following gaps include the answers from later runs where a public golden now exists.

- N1 to N4 are now the items U22 to U25, which the oracle run answered (A22 to A25).
- N5. The units of the ranges when `string` is not ASCII; no input is known that makes it so.
- N6 to N8 are now the items U27 to U29 (A27 to A29). A31 covers the concrete object members of T4.
- N9. For `final class Sub: NSURLComponents {}`, A33 answers the class and zero-bit
  questions for the conditional cast from `Any`. Whether a direct
  `let object = Sub().copy(with: nil) as AnyObject` has zero reference bits on iOS remains
  open. A probe checking the word of that direct result for zero would settle it.
  The target uses a null reference for the direct result, consistent with A28.
  Public probe `NSURLComponents_subclass_copy_direct_bits_zero` (key `directReferenceBitsAreZero`)
  asked this; on oracle request 001797124854670-89ec35d2 it ended the process and has no
  golden ("Ended the process").
- N10. A program's own subclass of `NSURLComponents` without a copy (`final class Sub:
  NSURLComponents {}`, and a `Sub` with a designated `init(tag:)` that calls `super.init()`):
  what the conversion of its object to `URLComponents` (`s as NSURLComponents as URLComponents`)
  does, and whether the designated case keeps its stored property. The initializers return
  normally on the oracle and make objects of exactly `Sub` that are `NSURLComponents`
  (A28, the two `…_type` goldens). The four public probes that went further
  (`NSURLComponents_subclass_inherited_init`, `NSURLComponents_subclass_designated_init` and the
  two `…_init_convert` probes) never got a golden and are retired ("Retired probes"); no public
  probe of the area observes the conversion now. [D-ref] documents `init()` as the class's
  initializer; it is the designated one on the target, so a subclass's own designated initializer
  that calls `super.init()` keeps its object and its stored properties (the target's `tag` reads
  7), as the target test program checks. The conversion of either object to `URLComponents` is
  `nashiUnimplemented` in all three conversions: no golden records it, and swift-foundation reads
  such an object's own properties, which have no storage on this subclass (T4). Only an object of
  `_NSSwiftURLComponents` hands over its value. Oracle request 001797124854670-89ec35d2 reports
  that `NSURLComponents_subclass_convert_inherited` and `..._convert_designated` ended the
  process on an uncaught Objective-C exception before recording; no value of the conversion is
  recorded ("Ended the process" lists the inputs and bounding probes).
- N11. A program's own subclass of `NSURLQueryItem` (`final class Sub: NSURLQueryItem {}`, and a
  `Sub` with a designated `init(tag:)` that calls `super.init(name:value:)` and writes the
  required `init?(coder:)`). The oracle's fourth run answered it: the inherited initializer and
  the designated one make objects of exactly `Sub` that are `NSURLQueryItem`s
  (`NSURLQueryItem_subclass_inherited_init_type`, `NSURLQueryItem_subclass_designated_init_type`)
  with the name and value given, a `nil` value staying `nil`, and the designated case keeping
  `tag` 7 (`..._inherited_init_fields`, `..._inherited_init_nil_value`,
  `..._designated_init_fields`). The copy of such an object is the receiver itself
  (`NSURLQueryItem_subclass_copy_type`: of `Sub`, an `NSURLQueryItem`, `===` the receiver), with
  name `n` and value `v` (`NSURLQueryItem_subclass_copy_fields`), and its class name is that of
  the local `Sub` (`NSURLQueryItem_subclass_copy_class_name`). This differs from the copy of an
  `NSURLQueryItem(name:value:)` object, which is a new object (`NSURLQueryItem_copy_identity`),
  and from the copy of a subclass of `NSURLComponents` (A28). Implemented: `NSURLQueryItem`'s
  `copy(with:)` answers the receiver, and `_NSSwiftURLQueryItem` overrides it with a new object.
  The designated case needs the type `NSCoder` to build; it is declared, without members, in
  `Sources/Foundation/ValueTypes/Essentials/NSCoding.swift` until the line `Foundation/NSCodingSources`.
  `NSURLQueryItem_subclass_copy_class_name` now masks the module and the private-discriminator
  hash as `NSStringFromClass_local_class` does; the oracle's fifth run rewrote its golden,
  which records the masked name `_TtCF<mangledModule>70probe_…FC8ProbeKit8RecorderT_L_3Sub`. `init?(coder:)` of
  `NSURLQueryItem` itself stays undeclared ("On the target", T1), so on the target a subclass
  with a designated initializer of its own builds also without writing it; no probe observes
  that compiler diagnostic.
- A33 (U28, N9). The copy of an object of a program's own subclass of `NSURLComponents`
  (receiver: `final class Sub: NSURLComponents {}` made by `Sub()`; input: `copy(with: nil)`),
  held as `Any`: the first word of the `Any` is zero
  (`NSURLComponents_subclass_copy_any_payload_zero`), the value casts to `AnyObject?` and to no
  `Int`, `String`, `URLComponents` or `NSURLComponents` (`NSURLComponents_subclass_copy_any_kinds`),
  and `copied as? AnyObject` is not `nil` (`NSURLComponents_subclass_copy_optional_is_nil`).
  The conditional cast `(copied as? NSURLComponents) != nil` evaluates to `false`
  (`NSURLComponents_subclass_copy_null_reference`, key `copyCastsToComponents`).
  Taken as `AnyObject` straight from the call, the copy is of none of the classes and protocols of A28.
  With the intermediate `Any`, the result of `copied as? AnyObject` has a nonzero word
  (`NSURLComponents_subclass_copy_object_bits_zero` records `optionalReferenceBitsAreZero`
  as `false`). Its wrapped object's class name is `NSNull`
  (`NSURLComponents_subclass_copy_class_name`, key `copyClassName`).
  These observations fit a null `id` returned by the Objective-C method `copyWithZone:`.
  Apple's Swift standard library
  (https://github.com/swiftlang/swift, `stdlib/public/core/BridgeObjectiveC.swift`,
  `_bridgeAnyObjectToAny`) turns a null `id` that an Objective-C method declared non-null
  returns as `Any` into a nil `AnyObject?` inside the `Any`, whose first word is zero.
  Implemented: as in Apple's framework, where [OSS-objc] extends an Objective-C `NSURLComponents`
  from Swift, the head is a class of Objective-C
  (`Sources/Foundation/URLComponents/include/Foundation/NSURLComponents.h`, `NSURLComponents.m`):
  allocating the head itself gives an object of the Swift subclass `_NSSwiftURLComponents`,
  which holds the value and copies it, and the head's `copyWithZone:` returns nil. A program's
  call of `copy(with:)` is then the imported Objective-C method, and the compiler bridges its
  result on the target through `_bridgeAnyObjectToAny` for `Any`. A direct `as AnyObject` on
  the target gives the null reference itself, consistent with the failed type checks in A28.
  Those checks do not determine the reference bits on iOS (N9).
  On the target the `as? AnyObject` of the `Any` gives the runtime's placeholder of an absent
  value, `NSNull` (`stdlib/public/stubs/OptionalBridgingHelper.mm` of the same repository),
  matching the class name recorded by the oracle.

- N13. The oracle's sixth run established that converting a caller's subclass of
  `NSURLQueryItem` to `URLQueryItem` reads the subclass's `name` and `value` overrides.
  Before conversion, `NSURLQueryItem_subclass_convert_built` confirms that upcasting
  preserves identity and `NSURLQueryItem_subclass_override_built` records the overridden
  fields. All three conversion probes record `converted: true`.
  A plain subclass converts to an item equal to `URLQueryItem(name: "n", value: "v")`
  (`NSURLQueryItem_subclass_convert_fields`) and preserves a `nil` value
  (`NSURLQueryItem_subclass_convert_nil_value`). The subclass in
  `NSURLQueryItem_subclass_override_convert` receives the same `"n"` and `"v"` at initialization
  and converts to an item equal to `URLQueryItem(name: "over-n", value: "over-v")`.
  All three target bridges from `NSURLQueryItem` read the object's properties.

- N12. A class with an `@objc(Name)` attribute, by `NSStringFromClass(_:)`: the Linux toolchain
  has no Objective-C interop and rejects `@objc`, so no probe source builds on both (R41).

- N14. The public goldens for equality, hashing and descriptions in A17, A18 and A20
  cover the structures. For the concrete reference classes, [OSS-objc] compares stored
  values, converts other instances of the corresponding base class before comparison,
  and returns the stored value's hash. It also gives `_NSSwiftURLComponents` the stored
  value's description. The target follows these definitions, subject to N10 for a
  caller's components subclass. Compare independent bridges and copies with `isEqual(_:)`,
  check hash agreement within the process and record the objects' descriptions.
  A34 settles the masked description of concrete query items. The target uses the
  object's address in lowercase hexadecimal with a `0x` prefix as in A32, and inserts
  the fields verbatim. To check these choices, compare the address to the object's
  pointer before masking and record a copied item with name `a b` and value `%2B&`.
  Also compare a bridged item with an empty value to the direct case.

- N15. U31 (e) remains open. Renaming `compile_NSURLComponents_init_URL_resolvingAgainstBaseURL`
  to `compile_NSURLComponents_initWithUppercaseURLBase` preserved the `URL:` call.
  A subsequent edit changed the label to `url:` before the first golden for that probe (A31 e). Its
  `source_sha256` matches the revised source. A rejected call would stop the build
  without a golden. To settle the question, record the oracle compiler's response
  to `NSURLComponents(URL: u, resolvingAgainstBaseURL: true)` with
  `u = URL(string: "https://h/a")!` before adding a compile probe for that spelling.
  Nashi declares the `URL:` initializer but leaves it unimplemented. Its api-docs
  entry has no compile probe. The implemented members delegate to the value type
  [OSS-pin] with the path, integer port and range conversions of [OSS-objc].
  - A31 (f) covers assigned Int and Boolean objects and a parsed port. The target
    reuses an ordinary integer number, boxes other conversions as Int and keeps a
    stable box for each parsed or bridged port. To check the remaining identity
    assumptions, compare two reads after bridging a value with a port, and compare
    reads with the assigned number for 42.75 and Int64.max. A31 (b) records only
    their integer values. The discarded `NSURLComponents_members_port_subclass_intvalue`
    probe had no golden. Nashi leaves assignment of an `NSNumber` subclass unimplemented.
    To check subclass conversion, assign a fully initialized
    NSNumber subclass overriding `intValue` and compare the returned object and value.
    A negative integer conversion (-1, UInt64.max) ends the oracle's process
    ("negative port number"); see "Ended the process".
  - To check mutation across bridges, copy a bridged object, change its encoded path
    and compare the earlier value and copy with a fresh conversion. For the strict
    initializer, check `a b` with `encodingInvalidCharacters: false`.

## Ended the process

Oracle request 001797124854670-89ec35d2 ran three public probes of a program's own subclass of
`NSURLComponents` that each ended the simulator's process before recording anything, so no value
is recorded for any of their inputs:

- `NSURLComponents_subclass_convert_inherited` (receiver: `final class Sub: NSURLComponents {}`
  made by `Sub()`; call: `s as NSURLComponents as URLComponents`) and
  `NSURLComponents_subclass_convert_designated` (receiver: a final `Sub` with a stored `tag` and a
  designated `init(tag:)` that calls `super.init()`, made by `Sub(tag: 7)`; same call). Each ended
  on an uncaught `NSInvalidArgumentException` ("scheme only defined for abstract class"),
  which Swift code cannot catch. Precondition as far as it
  is known: converting to `URLComponents` an object of a class the program derives from
  `NSURLComponents` without overriding its component properties. Bounding probes, which return
  normally on the oracle: `NSURLComponents_subclass_inherited_init_type`,
  `NSURLComponents_subclass_designated_init_type` (the objects are built, of exactly `Sub`) and
  `NSURLComponents_subclass_upcast` (the upcast to `NSURLComponents` returns the receiver). The
  step that stops is therefore the conversion itself or a read it makes of the object;
  Unspecified: confirm with a probe whether reading one component property (`s.string`) of such
  an object, without any conversion, also ends the process (it returns a value, or it stops), and
  whether a subclass that overrides `string` (and every component property) converts (a value
  equal to the overrides, or a stop).
- `NSURLComponents_subclass_copy_direct_bits_zero` (receiver: `final class Sub:
  NSURLComponents {}` made by `Sub()`; call: `s.copy(with: nil) as AnyObject`, then a load of the
  first word of the resulting reference). It ended the process with no exception named in the
  job's detail. Bounding probes, which return normally: the A33 probes, which hold the same
  copy as `Any` (`NSURLComponents_subclass_copy_any_payload_zero` and the others of A33).
  Unspecified: confirm with a probe whether the stop comes from the direct `as AnyObject` of the
  copy (a probe that only makes that cast and records `true` after it: returns, or stops) or from
  the load of its word. N9 stays open.

Oracle request 001797128026326-85f7b6ac ran five probes that each ended the process on an uncaught
`NSInvalidArgumentException` before recording; they never had a golden and were discarded:

- Assigning `port` an `NSNumber` that is negative as a signed 64-bit value (receiver: `NSURLComponents`
  from `"http://h/"` or `NSURLComponents()`; inputs: `-1`, `UInt64.max`): "negative port number".
- Assigning an invalid string to `scheme` (`"1a"`), `percentEncodedUser` (`"a b"`) or
  `percentEncodedHost` (`"["`) of an `NSURLComponents` from `"http://h/"`: "invalid characters in ...".
  Precondition: assigning a value the component's syntax does not allow, or a negative port.
  Bounding probes: `NSURLComponents_members_port_zero_step`, `..._port_int64_max_step`,
  `..._setter_valid_scheme`, `..._setter_valid_user`, `..._setter_valid_host`, and the existing
  `port_*` probes.

The discarded `NSURLComponents_members_port_subclass_intvalue` probe ended the oracle
host with an `NSNumber` subclass lacking a designated initializer (discard commit
`7e097af5f`). This leaves the behavior of the port setter for a properly initialized
subclass open (N15).

The target also stops on unconditional conversion of a nil `NSURLQueryItem` to
`URLQueryItem` (T1).
[OSS-pin] unwraps it by force. No golden records that conversion.

## Retired probes

Six public probes of a program's own subclass of `NSURLComponents` had no golden after the
oracle's third, fourth and fifth runs and are no longer in the tree (PROMPT.md 7.2 item 5):
`NSURLComponents_subclass_copy_class_name` and `..._copy_class_name_only` (N9),
`..._inherited_init`, `..._designated_init`, `..._inherited_init_convert` and
`..._designated_init_convert` (N10). Why each stopped is not recorded, so none of their calls is
stated under "Ended the process". The calls the `…_type` goldens (A28) leave as candidates are the
conversion `s as NSURLComponents as URLComponents` of the subclass's object (receiver: a final
subclass of `NSURLComponents`, with no copy of its own or with a designated `init(tag:)`; no
inputs), and in the copy probes `NSStringFromClass(type(of: copied))` or `copied is NSNull` on
the result of `copy(with: nil)`. Steps short of those calls, which have goldens: the `…_type`
probes and `NSURLComponents_subclass_upcast` (the upcast returns the receiver, still of `Sub`).
The current `NSURLComponents_subclass_copy_class_name` reuses the retired name. It reads
the class after a conditional cast from `Any`, as described in A33. The companion bits
probe also examines that conditional cast. The direct reference bits remain open (N9).
Two public probes, `NSURLComponents_subclass_convert_inherited` and
`NSURLComponents_subclass_convert_designated`, asked the conversion again under new names; on
oracle request 001797124854670-89ec35d2 both ended the process on an uncaught Objective-C
exception ("Ended the process"), so the conversion of such an object stops the process on the
oracle and N10's value questions have no recorded answer. A31 records the U31 behavior probes.

## Probes

- Compile probes (§7.5 item 2) typically bind a symbol to a variable of its documented
  type and record `compiled: true`. For the `NSURLComponents` URL initializers,
  `api-docs` links the `url:` spelling to its binding probe and leaves `compileProbe`
  null for `URL:`. The separate `compile_NSURLComponents_initWithUppercaseURLBase`
  also calls the `url:` initializer (A31 e, N15).
  The conformances are checked by `compile_URLComponents_conformances`
  and `compile_URLQueryItem_conformances`, and `ReferenceType` by the two `…_reference_type`
  probes, which need `NSURLComponents` and `NSURLQueryItem` to exist as types.
- The behavior probe plan calls for at least three per symbol (a plain case, a boundary,
  an interaction with another member or with `URL`, `JSONEncoder`, `Set`), plus the probes
  of U1–U21. For T4, A31 groups the 30 public `NSURLComponents_members_*` probes by
  the questions they answer. Several check multiple getters or ranges together.
- About one probe in five is in the holdout tree, spread over every symbol group above; compile
  probes are all public.
- Every item of "Unspecified" is also covered from the holdout set with other inputs than the
  public probes'; what each holdout probe does is written only under `conformance/holdout/`.
- No probe depends on time, locale, the network, or the file system. The one `file:` URL is
  built from a string and never opened.

## What was checked on Linux, and what was not

- All probes of the area were built and run once on Linux through `tools/conform` before the
  holdout share was moved out. The Linux toolchain's own Foundation resolves `import Foundation`
  there in M1, so this run says that the probes compile and finish without stopping the host
  against an implementation of the same API; it is not an oracle observation and no value from it
  is recorded here.
- One probe did not build in that run: `compile_URLQueryItem_reference_type` (the toolchain's
  Foundation has no `URLQueryItem.ReferenceType`). D-item lists the conformance and the
  oracle records `compiled: true`.
- On 2026-12-12 `make conform FILTER=Foundation/URLComponents` reported
  `Foundation/URLComponents: public 329/329 PASS` against the Nashi target. This includes
  the reference type (T1), both user and password setters (T2), and the class and reference
  bits observed after conditionally casting a subclass copy from `Any` to `AnyObject` (A33).
- After the bridge changes in N14, the judge again reported
  `Foundation/URLComponents: public 329/329 PASS`. The separate target program
  `URLComponents` printed only `checks: 40`. It checked equality and hashing for independent
  objects and copies, as well as the components description. With `item-description` it
  trapped at `NSURLQueryItem.description`.
  Those were Linux results before the description probes of A34.
- With the six A34 probes, `make conform FILTER=Foundation/URLComponents` reported
  `Foundation/URLComponents: public 335/335 PASS` on the Nashi target. The separate
  `URLComponents` program printed `checks: 40` and, with `item-description`, `checks: 5`.
  The latter checks compare the unmasked address with each object's pointer and verify
  both fields for direct, bridged and copied items. The oracle probes mask the address
  and cover direct and bridged items only (N14).
- With the 31 compile probes and five behavior probes for the additional
  `NSURLComponents` members (T4, A31), `make conform FILTER=Foundation/URLComponents`
  reported `Foundation/URLComponents: public 371/371 PASS` on the Nashi target.
  The three discarded probes under "Ended the process" are outside this count.
- After the integer port identity change, `make conform FILTER=Foundation/URLComponents`
  reported `Foundation/URLComponents: public 391/391 PASS` on the Nashi target.
  The 20 additional probes comprise 19 behavior probes and one compile probe (A31).
  The latter exercises a second use of `url:` (N15).
- With the Boolean and parsed port probes (A31 f), `make conform FILTER=Foundation/URLComponents`
  reported `Foundation/URLComponents: public 393/393 PASS` on the Nashi target.
- With the four setter probes for host, fragment and credentials (A31 g), the flow's
  `make conform FILTER=Foundation/URLComponents` run reported
  `Foundation/URLComponents: public 397/397 PASS` on the Nashi target.

## On the target (M4)

### Module placement in M1 (historical)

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

### M4 target

The section "Module placement in M1" that stood here is superseded by ADR-0041: on the Nashi
target the module `Foundation` exports Apple's swift-foundation, vendored at the commit of
`toolchain/PINS.json` under `ThirdParty/swift-foundation` (tag OSS-pin in "Sources"), and
`URLComponents` and `URLQueryItem` are that code. Three public probes are outside
`conformance/PASSING.txt` at the baseline (`docs/known-gaps.md`); they name what the area lacks.

- T1. `compile_URLQueryItem_reference_type`, and on the target its sibling
  `compile_URLComponents_reference_type`: the conformance to `ReferenceConvertible` and the two
  classes. [D-ref] gives `NSURLComponents` (iOS 7) and `NSURLQueryItem` (iOS 8) as subclasses of
  `NSObject` that conform to `NSCopying`, and each structure's page lists `ReferenceConvertible`.
  [OSS-pin] holds the conformances and the bridging members only in the part compiled for Apple's
  own framework. Nashi declares the base classes in `Sources/Foundation/URLComponents/`.
  The concrete classes and bridges adapted from [OSS-objc] and [OSS-pin] build into
  `Foundation` from `ThirdParty/swift-foundation/Sources/Foundation/URLComponentsBridging.swift`
  (ADR-0099, `url-components-bridging`).
  - `NSURLComponents`: the class and `copy(with:)`. Its initializers and properties are
    transcribed since T4.
  - `NSURLQueryItem`: the class, `init(name:value:)`, the read-only `name` and `value`, and
    `copy(with:)` [D-ref-item]. Its page also lists `NSSecureCoding` with `init(coder:)`; those
    are not declared and not transcribed (`docs/known-gaps.md`). The target has only the names
    of `NSCoder` and the coding protocols (N11). A conformance would also make `init(coder:)` a
    required initializer, which every subclass with a designated initializer of its own must
    then write (N11). Declaring it belongs with that line, together with a probe of a subclass.
  - `URLComponents` and `URLQueryItem`: `ReferenceType` and the four members of
    `_ObjectiveCBridgeable`. These have no documentation page; names and types are those of
    [OSS-pin] (PROMPT §2.3a), as `api-docs` records with that URL. [OSS-pin] also states what
    they do: a value converts to an object that carries it, an object converts back by its
    encoded components (scheme, encoded user, password, host, path, query, fragment, and the
    port), a `nil` object converts to an empty `URLComponents`, and a query item converts by name
    and value. A27 records the round trips and dynamic casts. N10 covers the remaining
    question about converting a caller's own subclass.
  - On the target, `_NSSwiftURLComponents` returns its stored `URLComponents` on conversion.
    `NSURLQueryItem` stores a `URLQueryItem` and converts through its accessors (N13).
    `NSURLComponents()`, `NSURLQueryItem(name:value:)`, a copy and a conversion make objects of the subclasses
    `_NSSwiftURLComponents` and `_NSSwiftURLQueryItem`, under those Objective-C names (A26 to
    A28): allocating the Objective-C head `NSURLComponents` itself gives an object of
    `_NSSwiftURLComponents`, which holds the value (A33); `init(name:value:)` is the designated
    initializer of `NSURLQueryItem` and sets the class of an object made for exactly that class to
    the subclass, which adds no storage; `NSStringFromClass(_:)` [D-ref of U28] gives that name, for a top-level Swift class without
    one its name qualified by the module, and for any other Swift class the runtime's mangled
    `_Tt` name (A30). A program's own subclass gets an object of its own
    class from the inherited initializer and from a designated initializer of its own. The target models the copy of such an
    `NSURLComponents` subclass as a null reference (A33). The copy of such a subclass of `NSURLQueryItem`
    is the receiver (N11). The unconditional conversion of a `nil` `NSURLQueryItem` to
    `URLQueryItem` ends the process on the target ([OSS-pin] unwraps it by force).
    T4 covers the other members of `NSURLComponents`.
  - `NSURL` is declared only by name so that the probes of N9 can test a copy with `is NSURL`
    (`Sources/Foundation/URLComponents/ReferenceClassNames.swift`). The page
    https://developer.apple.com/documentation/foundation/nsurl lists no `init()` of its own; the
    class inherits that of `NSObject`
    (https://developer.apple.com/documentation/objectivec/nsobject-swift.class/init()), and the
    override the declaration needs is recorded in `api-docs` as `NSURL.init()` with that page and
    no compile probe, its body `nashiUnimplemented("NSURL.init()")`. When the area `Foundation/URL`
    or `Foundation/NSURL` declares the class with its members, this declaration goes and the entry
    moves to that area.
  - Objective-C selectors are not written on the declarations. The Objective-C side of [D-ref-item]
    spells the members `initWithName:value:`, `name`, `value`, and `copyWithZone:` is
    `NSCopying`'s; attaching them is the implementer's, where the target's bridge of `String`
    allows it.
- T2. `user_set_encodes` and `password_set_encodes`: the oracle keeps `:` unescaped when text is
  set through `user` and through `password` (A5). [OSS-pin] differs: its table of characters
  allowed in a user and in a password is the same for both and holds letters, digits and
  `-._~!$&'()*+,;=`, without `:`, so the setters of the pinned code write `%3A`. Everything else
  in the two goldens (the escapes of space, `@`, `/`, `?`, `#`, `[`, `]` and non-ASCII, and the
  getter returning the text given) agrees with that table. What the implementation needs is the
  oracle's set for these two setters: the pinned set plus `:`. Whether the parser's validation of
  a user or password (the percent-encoded setters, and `init(string:)`, where the first `:` of the
  user information already separates the two) should change with it is not observed: N2, N3.
  `password_get_decodes` and `percentEncodedPassword_set` show only that an escaped `%3A` in a
  password is kept as written and decoded by the getter. The oracle has since answered N2 and N3
  (A23, A24): the setters keep `:`, the percent-encoded setters accept it, and the parser splits
  the user information at the first `:`. Implemented by a vendored table of its own, the user and
  password table plus `:`, with which `URLComponents` encodes and validates a user and a password
  in its setters and its parser (`ThirdParty/swift-foundation/README.md`, `url-userinfo-colon`).
  The tables of the user and the password stay as upstream has them, because
  `addingPercentEncoding(withAllowedCharacters:)` with `.urlUserAllowed` and `.urlPasswordAllowed`
  reads them and escapes `:` on the oracle (`Foundation/String`, `percent_add_user_set` and
  `percent_add_password_set`). What the parser's own validation does with `:` is U29, which the
  oracle answered (A29): `URLComponents`' parser already ends the user at the first `:`; the
  vendored parser of `URL(string:)` took the last, and takes the first since
  `ThirdParty/swift-foundation/README.md`, `url-oracle-behavior`. The area
  `Foundation/URL` is not in `conformance/TARGET_AREAS.txt`, so on the target's build only
  `url_password_unescaped_colon` and `url_password_escaped_colon` of this area judge that change
  in public probes (A29). Listing `Foundation/URL` belongs to that area's own item.
- T4. The initializers and properties of `NSURLComponents` ([D-ref-members]) are transcribed
  into `api-docs`. The 32 entries reference 31 distinct compile probes. The additional
  compile probe in A31 (e) brings the public total for these members to 32.
  The extension in
  `Sources/Foundation/URLComponents/NSURLComponentsMembers.swift` declares them on
  `NSURLComponents` (U31, A31, N15). The concrete object protects its value with a mutex
  [OSS-objc]. Reads, copies and bridges take snapshots. Setters update one field under
  the lock. For an exact `NSNumber`, the object reads `intValue` before locking and
  updates the integer and its box together (A31 f, N15).
  - The declarations sit in an extension, so a program's own subclass cannot override them; on
    the oracle they are open members of an Objective-C class. Moving them into the class body
    (as `open`) remains an implementation gap for caller-defined subclasses (N10).
  - The initializers are declared `convenience`; [D-ref-members] does not say which are
    designated, except that it lists one `init(URL:resolvingAgainstBaseURL:)` page as
    `convenience`. With `init()` the one designated initializer (A28, N10), a subclass that writes
    a designated initializer of its own does not inherit them. [OSS-objc] overrides
    `init?(string:)` and `init?(url:resolvingAgainstBaseURL:)` in `_NSSwiftURLComponents`, which
    on Apple's side makes them designated or at least overridable; no golden says whether a
    subclass inherits them.
  - `init?(URL:resolvingAgainstBaseURL:)`: two pages share this Swift name (one designated, one
    convenience, both from the factory method); one entry and one declaration stand for both
    (U31 e).
  - `port`: the page marks it `@NSCopying`, which Swift accepts only on stored properties; the
    declaration leaves it out, and `api-docs` records the declaration without it (U31 f).
  - `percentEncodedHost` is deprecated at 27.3 on every platform, as is the structure's member;
    the declaration says so with `@available(…, deprecated: 27.3)`.
  - `url(relativeTo:)` and `string`, `url` and the `rangeOf…` are read-only; the rest are
    read-write, as [D-ref-members] states.
- T3. Every other public golden of the area is listed in `conformance/PASSING.txt` at the
  baseline, where the judge ran the Linux toolchain's Foundation, not the target's build. The
  area is listed in `conformance/TARGET_AREAS.txt` since the item `Foundation/URLComponents`, so
  `make conform` judges every public probe on the target's build.
