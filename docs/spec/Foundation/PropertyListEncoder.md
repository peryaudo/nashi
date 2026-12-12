<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/PropertyListEncoder

Spec memo for the class `PropertyListEncoder` (PROMPT.md §7.6 step 2). Every statement is an
own-words summary of the cited page; nothing is quoted. "Unspecified" marks what the pages do
not say; each such item names the public probes that ask the oracle. Probe names are relative
to `conformance/probes/Foundation/PropertyListEncoder/`; holdout probes are counted but never
named here (PROMPT.md §7.4). The pinned oracle is iOS 26.2 (`oracle/ORACLE_ENV.json`). Each of
the 280 public probes has a golden; the statements marked "Observed" are taken from those
goldens and name the one they rest on (PROMPT.md §2.1 item 4). An item of "Unspecified" without such
a statement is answered by the goldens of the probes it names and by nothing in this memo.

The area was written as a baseline area (PROMPT.md §7.6), judged against the
toolchain's Foundation. Since 2026-12-07 it is being brought to the Nashi target
(`conformance/TARGET_AREAS.txt`, PROMPT.md §6.3): "What Nashi declares" says where the eight symbols
come from there, and "For the implementer" what the probes need of the target beyond them. The
sections "Linux, before the oracle" and the two "After ... review" sections are the record of
the baseline unit and are kept as written.

## Sources

Fetched 2026-11-24 from developer.apple.com, one page at a time, 1.5 seconds apart. `E/` stands
for `https://developer.apple.com/documentation/foundation/propertylistencoder/`, `S/` for
`https://developer.apple.com/documentation/foundation/propertylistserialization/`.

| Tag | Page |
|---|---|
| [E] | https://developer.apple.com/documentation/foundation/propertylistencoder |
| [init] | E/init() |
| [enc] | E/encode(_:) |
| [encP] | E/encode(_:configuration:)-4biuh (provider type) |
| [encV] | E/encode(_:configuration:)-5ee8q (configuration value) |
| [fmt] | E/outputformat |
| [info] | E/userinfo |
| [alias] | https://developer.apple.com/documentation/foundation/propertylistdecoder/propertylistformat |
| [PF] | S/propertylistformat and below it `xml`, `binary`, `openstep`, `init(rawvalue:)` |
| [PLS] | https://developer.apple.com/documentation/foundation/propertylistserialization |
| [write] | S/data(frompropertylist:format:options:) |
| [read] | S/propertylist(from:options:format:) |
| [EE] | https://developer.apple.com/documentation/swift/encodingerror/invalidvalue(_:_:) |
| [EC] | https://developer.apple.com/documentation/swift/encodingerror/context |

The pages of `Encoder`, `EncodableWithConfiguration`, `EncodingConfigurationProviding`, and
`CodingUserInfoKey` were read for `docs/spec/Foundation/JSONEncoder.md` (its tags [Enc], [EWC],
[ECP], [CUK]); what is taken from them here is what that memo says of them.

Read 2026-12-07 for the target, Apple's official open sources (PROMPT.md §2.1 item 4), each at
the tag `swift-6.4.3-RELEASE`:

| Tag | Source |
|---|---|
| [OSS-E] | swiftlang/swift-foundation, `Sources/FoundationEssentials/PropertyList/PlistEncoder.swift`, https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/PropertyList/PlistEncoder.swift (the copy under `ThirdParty/swift-foundation/`, whose `VERSION` names that tag) |
| [OSS-D] | the same repository, `Sources/FoundationEssentials/PropertyList/PlistDecoder.swift`, https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/PropertyList/PlistDecoder.swift |
| [OSS-S] | swiftlang/swift-corelibs-foundation, `Sources/Foundation/PropertyListSerialization.swift`, https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/Foundation/PropertyListSerialization.swift |

[alias] and [PF] were fetched again on 2026-12-07 for the direction of the type alias (see
"For the implementer").

Where a golden and a page disagree, the golden decides (PROMPT.md §3); the same holds between a
golden and an open source.

## Scope

- In: 8 entries of `api-docs/Foundation.json` with `"area": "Foundation/PropertyListEncoder"`:
  the class and its `Sendable` conformance, `init()`, `encode(_:)`, the two
  `encode(_:configuration:)` overloads, `outputFormat`, and `userInfo`.
- The two `encode(_:configuration:)` overloads share a `name`; an entry is identified by `name`
  together with `declaration` and `url`.
- Out: `PropertyListDecoder.PropertyListFormat` [alias], the type alias under which [fmt] names
  the type of `outputFormat`, and the enumeration `PropertyListSerialization.PropertyListFormat`
  [PF] it stands for, with its three cases and `init(rawValue:)`. They belong to the areas of
  `PropertyListDecoder` and `PropertyListSerialization`. The probes use the three cases and
  `rawValue`, because the property cannot be exercised without them.
- Out: `PropertyListSerialization` itself. The probes of binary output call
  `propertyList(from:options:format:)` [read] and `data(fromPropertyList:format:options:)`
  [write] to make the binary output readable (see "Probes"); what those two do is the business
  of their own area.
- Out: the conformances to `TopLevelEncoder` (Combine) and `NetworkEncoder` (Network), which
  [E] lists. They need a module other than Foundation.
- Not in `api-docs`: `Copyable`, `Escapable`, and `SendableMetatype`, which [E] lists under
  "Conforms To"; the compiler derives them and there is nothing to declare.
- Out: the protocols `Encoder`, the three container protocols, `CodingKey`, `EncodingError`,
  `EncodableWithConfiguration`, and `EncodingConfigurationProviding`. The probes implement and
  call them, because what the encoder hands to a value is observable only through them.
- Nothing in this area is deprecated.

## Documented behavior

The type [E] [init]
- A class whose instances turn values of `Encodable` types into a property list. Declared
  `class PropertyListEncoder`, iOS 8.0; conforms to `Sendable`.
- `init()` makes an encoder that can be used again and again, with the default formatting.

Encoding [enc] [EE] [EC]
- `encode(_:)` takes any `Encodable` value and returns the property list as `Data`.
- It throws: whatever error the value or a nested value throws while encoding itself, and
  `EncodingError.invalidValue` when the value cannot be written as a property list.
- `invalidValue` carries the value that was tried and a context [EE]; a context has a coding
  path, a debug description, and an optional underlying error [EC].
- Observed (golden of `error_from_value`, and likewise `error_from_value_binary`,
  `error_from_dictionary_value`, `error_from_nested_value`, `configuration_instance_error`,
  `configuration_type_error`): the error a value throws does not come out of `encode(_:)` as
  itself, as [enc] reads; the call throws `invalidValue` with an empty coding path. The
  golden decides (PROMPT.md §3). What that error keeps of the value's own error is U43.

Encoding with a configuration [encP] [encV]
- Two overloads for values of `EncodableWithConfiguration` types, both iOS 17.0, both returning
  `Data` and throwing. One takes the configuration value itself; the other takes the type of an
  `EncodingConfigurationProviding` whose configuration type is the value's. Their pages have
  no description.

Output format [fmt] [alias] [PF]
- `outputFormat` decides which property list format the encoder writes. Its type is written
  `PropertyListDecoder.PropertyListFormat`, an alias of
  `PropertyListSerialization.PropertyListFormat`.
- That enumeration has three cases: `xml`, `binary`, and `openStep`, the old ASCII format.
  [PF] says of `openStep` that it cannot be written, only read. Its raw value is a `UInt`.

User info [info]
- `userInfo` is a dictionary from `CodingUserInfoKey` to any sendable value with which the
  caller hands context to the encoding; it is declared `@preconcurrency`. `Encoder` has a
  property of the same name, which is where a value being encoded reads it.

What a property list is [PLS]
- [PLS] describes a property list as an array or a dictionary that holds only data, strings,
  arrays, dictionaries, dates, and numbers. There is no kind for "no value".

## Unspecified: confirm with a probe

Each item is followed by the public probes that record it and by what in their inputs tells
the open answers apart.

A new encoder
- U1. Which format a new encoder has ([init] says only "default"): `init_default_output_format`
  records the case and the raw value of the property; `init_default_output_array` and
  `init_default_output_bytes` record what the encoder then writes.
- U2. Whether the user info of a new encoder is empty: `init_default_user_info`.

The format `openStep`
- U3. [PF] says the format cannot be written; no page says what `encode(_:)` does when the
  property holds it: throw (and which error, with which description), write another format, or
  write nothing. `format_openstep_encode_array`, `format_openstep_encode_dictionary`,
  `format_openstep_encode_string`, `format_openstep_encode_empty_array`, and
  `configuration_instance_openstep` record the kind of the error, its debug description and
  coding path or its Cocoa error code, and whether there was output;
  `format_openstep_then_xml` records what output there is. Observed (golden of
  `format_openstep_encode_array`): `invalidValue` with the same description as for a value
  that is no container (U6) and no output. `format_openstep_error_underlying_array` and
  `format_openstep_error_underlying_dictionary` record the underlying error of that context
  (its kind, and its description, coding path, or Cocoa code), which is what can tell this
  error from the one of U6.
- U4. Whether the property keeps `openStep` when it is set: `format_set_and_read_back_openstep`.

Values that are not an array or a dictionary
- U5. [enc] says a value that cannot be a property list throws `invalidValue`, and [PLS] says a
  property list is an array or a dictionary. Whether a number, a string, a boolean, a date,
  data, a URL, or a UUID as the whole value throws, in either format: `top_level_int`,
  `top_level_string`, `top_level_bool`, `top_level_double`, `top_level_date`, `top_level_data`,
  `top_level_url`, `top_level_uuid`, and `top_level_int_binary`, `top_level_string_binary`,
  `top_level_bool_binary`, `top_level_double_binary`, `top_level_date_binary`,
  `top_level_data_binary`, `binary_bytes_top_level_string`. The same through the configuration
  overloads: `configuration_instance_top_level_int`, `configuration_type_top_level_int`.
- U6. What such an error carries: `top_level_error_details_int`,
  `top_level_error_details_string`, `top_level_error_details_date`,
  `top_level_error_details_nil` record the description, the length of the coding path, whether
  there is an underlying error, and the type and text of the attached value. Observed (their
  goldens): one description for all four, an empty path, and an underlying error, so the
  specific reason, if it is stated anywhere, is in the underlying error. What that is:
  `top_level_error_underlying_int`, `top_level_error_underlying_string`,
  `top_level_error_underlying_date`, `top_level_error_underlying_nil`,
  `top_level_error_underlying_bool`, `top_level_error_underlying_encodes_nothing` (a value whose
  `encode(to:)` asks for no container), and `top_level_error_underlying_int_binary` record its
  kind (the probe's own error, an
  `EncodingError` and its case, a `CocoaError`, or another), and for an `EncodingError` its
  description, its coding path, and whether it names a further error, for a `CocoaError` its
  code. The inputs differ in kind (integer, string, date, nil, boolean, nothing encoded) so
  that a description that names the kind shows it, and together they reach every sentence the
  domain has (see "Observed after the reviews").
- U7. A value whose `encode(to:)` asks for no container, or asks for one and writes nothing, as
  the whole value and as an element: `container_value_encodes_nothing`,
  `container_value_encodes_nothing_binary`, `container_value_encodes_nothing_in_array`,
  `container_value_encodes_nothing_in_dictionary`, `container_unused_keyed`,
  `container_unused_unkeyed`, `container_unused_single`, `container_nested_unused`.

No value
- U8. A property list has no kind for nil. What is written for a nil element, a nil dictionary
  value, `encodeNil` in each kind of container, an optional passed to `encode(_:forKey:)`, and
  nil as the whole value: `nil_array_optionals`, `nil_array_optional_strings`,
  `nil_array_optionals_binary`, `nil_binary_bytes`, `nil_dictionary_optional_values`,
  `nil_keyed_encode_nil`, `nil_keyed_encode_nil_binary`, `nil_keyed_optional_encode`,
  `nil_unkeyed_encode_nil`, `nil_single_value_in_array`, `nil_top_level`,
  `nil_top_level_binary`.
- U9. If nil is written as a marker string, whether a real string with the same text can be
  told from it. `nil_beside_null_marker_string` puts the string `$null` beside a nil and
  `nil_null_marker_string_alone` has the string without a nil. The text `$null` is a guess at
  the marker; if the golden of `nil_array_optionals` shows another marker, or none, this item
  needs a probe with that text and stays open until then.
- U10. A nil member of a synthesized conformance, and `encodeIfPresent`:
  `nil_struct_optional_nil`, `nil_struct_optional_present`, `nil_keyed_encode_if_present`.

The XML format
- U11. The exact text: the declaration and document type at the head, the indentation, the end
  of the output, and the encoding of the bytes: `xml_array_ints`, `xml_array_nested`,
  `xml_deep_nesting`, `xml_dictionary_nested`, `xml_dictionary_in_array`, `xml_struct_nested`,
  `xml_output_bytes`, `xml_output_bytes_non_ascii`.
- U12. Empty containers and the empty string: `xml_empty_array`, `xml_empty_dictionary`,
  `xml_empty_struct`, `xml_array_empty_nested`, `xml_string_empty`, `xml_key_empty`.
- U13. The order of the keys: as declared or written, or sorted, and sorted how.
  `xml_struct_key_order` declares `zeta`, `alpha`, `mid`; `xml_key_order_written_order` writes
  `m`, `z`, `a`. Observed (golden of `xml_key_order_written_order`): the keys come out `a`,
  `m`, `z`, so XML output is sorted and not in writing order. `dict_two_string_keys` does
  not bear on this item: a Swift dictionary has no writing order (its iteration order follows
  the hash seed of the process), so that probe shows only that two keys of a dictionary come
  out in one fixed order, which holds because the output is sorted. The sort: `xml_key_order_case`
  (both cases of two letters), `xml_key_order_digits` (`10`, `9`, `1`: as numbers or as text),
  `xml_key_order_non_ascii`, `xml_key_order_prefixes`. Each key's value is its place in the
  writing order, so the text shows which key went where.
- U14. Which characters of a string and of a key are escaped and how: `xml_string_escapes`,
  `xml_string_quotes`, `xml_string_entity_like`, `xml_string_cdata_end`, `xml_key_escapes`.
  Characters outside ASCII and outside the basic plane, a decomposed letter, and white space
  at the ends: `xml_string_non_ascii`, `xml_string_emoji`, `xml_string_decomposed`,
  `xml_string_whitespace`.
- U15. A control character that XML 1.0 cannot hold: written raw, escaped, dropped, or an
  error: `xml_string_control_character`.
- U16. Integers: the limits of `Int64`, a `UInt64` above them, and the narrower types:
  `xml_integer_small`, `xml_integer_limits`, `xml_uint64_above_int64`, `xml_uint64_max`,
  `xml_small_integer_types`.
- U17. How a `Double` is written: without a fraction, with one, with an exponent, with the
  shortest digits or seventeen, negative zero, the limits: `xml_double_whole`,
  `xml_double_fraction`, `xml_double_exponent`, `xml_double_precision`,
  `xml_double_negative_zero`, `xml_double_limits`.
- U18. Infinities and NaN, for which this encoder has no strategy: an error or a text, and
  which: `xml_double_infinity`, `xml_double_nan`, `xml_float_infinity_nan`,
  `binary_infinity_nan`. The text of `binary_infinity_nan` is what `PropertyListSerialization`
  writes for what it read (see "Probes"), not what the encoder stored. The stored bytes, which
  show the width and the bit pattern of the NaN: `binary_bytes_infinity`,
  `binary_bytes_negative_infinity`, `binary_bytes_nan`, `binary_bytes_float_infinity`,
  `binary_bytes_float_nan`.
- U19. Whether a `Float` gets its own shortest digits or those of the `Double` it widens to:
  `xml_float_values` (0.1 as a float differs from 0.1 as a double from the eighth digit on).
- U20. Booleans: `xml_bool_values`, `xml_struct_basic`.
- U21. Whether a `Date` becomes the format's own date or the number `Date` encodes itself as,
  and what becomes of fractions of a second (0.75 s tells truncating from rounding, -0.75 s
  tells truncating from rounding down): `xml_date_reference_zero`, `xml_date_fraction`,
  `xml_date_negative_fraction`, `xml_date_before_reference`, `xml_date_epoch`,
  `xml_date_present_day`, `xml_date_in_struct`. Years of five digits and before year 1:
  `xml_date_year_ten_thousand`, `xml_date_before_year_one`.
- U22. Whether `Data` becomes the format's own data or the array of bytes `Data` encodes
  itself as, its Base-64 padding, and whether long data is broken into lines and how those are
  indented: `xml_data_basic`, `xml_data_empty`, `xml_data_padding`, `xml_data_long`,
  `xml_data_long_nested`, `xml_data_slice`, `xml_data_in_struct`; an array of `UInt8` for
  contrast: `xml_byte_array`.
- U23. The forms of `Decimal`, `URL` (also relative to a base), `UUID`, a set, a range, and
  enumerations: `xml_decimal`, `xml_url`, `xml_url_relative`, `xml_uuid`, `xml_set_single`,
  `xml_range`, `xml_enum_raw_string`, `xml_enum_raw_int`, `xml_enum_with_payload`.

Dictionaries
- U24. Keys that are not strings: integers (and their order, and a negative one), a
  string-backed enumeration, doubles: `dict_int_keys`, `dict_int_keys_order`,
  `dict_negative_int_key`, `dict_enum_keys`, `dict_double_keys`, `dict_int_keys_binary`.
  `dict_int_keys_order` hands the encoder its two keys in an order that differs from process
  to process, like every dictionary of more than one key; its recorded text is fixed only
  where the output is sorted, and it shows how integer keys sort (10 and 9: as numbers or as
  text), not a writing order.

The binary format
- U25. The bytes at the head: `format_binary_header`, `binary_bytes_empty_array`.
- U26. How many bytes an integer takes (inputs on both sides of 2^8, 2^16, and 2^32), a
  negative one, the least `Int64`, and the greatest `UInt64`: `binary_bytes_array_small_ints`,
  `binary_bytes_int_widths`, `binary_bytes_negative_int`, `binary_bytes_int64_min`,
  `binary_bytes_uint64_max`, with `binary_integer_limits` and `binary_uint64_max` for the
  values read back.
- U27. Whether a `Float` takes four bytes or eight: `binary_bytes_float` beside
  `binary_bytes_double`.
- U28. How strings are stored (ASCII, outside ASCII, outside the basic plane, empty, fifteen
  characters and more): `binary_bytes_string_ascii`, `binary_bytes_string_non_ascii`,
  `binary_bytes_string_emoji`, `binary_bytes_string_empty`, `binary_bytes_string_long`.
- U29. Whether equal values are stored once: `binary_bytes_repeated_strings`,
  `binary_bytes_repeated_ints`, `binary_bytes_repeated_doubles`,
  `binary_bytes_key_equal_to_value`. The output is shorter when they are.
- U30. Whether a date keeps its fraction of a second: `binary_bytes_date`.
- U31. The order of the keys in the bytes: writing order, ascending, descending, or another
  fixed order. `binary_bytes_two_key_dictionary` writes `b` before `a`. Observed (its golden):
  `b` is stored before `a`, which rules out the ascending sort of XML output but not a
  descending sort. `binary_bytes_three_keys_unordered` writes `m`, `z`, `a`,
  `binary_bytes_three_keys_ascending` writes `a`, `m`, `z`, and
  `binary_bytes_three_keys_descending` writes `z`, `m`, `a`: writing order gives three
  different key sequences, either sort gives one, and each value is the key's place in the
  writing order. The `binary_*` probes without `bytes` in their name do not show the order,
  because the XML they record is sorted by `PropertyListSerialization`.
- U32. The remaining shapes, in bytes: `binary_bytes_bool`, `binary_bytes_data`,
  `binary_bytes_data_long`, `binary_bytes_empty_dictionary`,
  `binary_bytes_one_key_dictionary`, `binary_bytes_long_array`, `binary_bytes_nested_array`.
- U33. Whether binary output holds the same values as XML output of the same input:
  `format_same_value_both_formats`, and each `binary_*` probe without `bytes` in its name
  beside the `xml_*` probe of the same input.

The encoder a value is handed
- U34. The coding path below a key and an array index, with the string and integer of the
  index element: `container_coding_path_nested`, `container_coding_path_two_keys`,
  `container_coding_path_top_level`, `container_coding_path_binary`.
- U35. The same key written twice (the two values differ): `container_keyed_duplicate_key`.
- U36. Which part of a coding key with an integer value becomes the key (the string is `name`,
  the integer 7): `container_int_coding_key`.
- U37. `superEncoder()`: the key it writes under, its place in an unkeyed container, and what
  is left when it is never written to: `container_super_encoder_keyed`,
  `container_super_encoder_keyed_binary`, `container_super_encoder_for_key`,
  `container_super_encoder_unkeyed`, `container_super_encoder_unused`,
  `container_super_encoder_unused_unkeyed`, `container_class_inheritance`.
- U38. The count of an unkeyed container, and whether `encodeNil()` and a nested container
  advance it: `container_unkeyed_count`, `container_unkeyed_count_after_nil_and_nested`.
- U39. Two keyed containers asked of one encoder: `container_same_keyed_container_twice`.

Errors and reuse
- U40. Whether a failed call leaves output or changes the encoder: `error_from_nested_value`,
  `error_after_partial_output`, `error_leaves_encoder_usable`.
- U43. [enc] says the value's error is thrown; the goldens show `invalidValue` instead (see
  "Documented behavior"). Whether the context of that error names the value's own error as
  its underlying error, and the very same one, or drops it, and what the description and the
  coding path are when the value that threw was an element or a dictionary value:
  `error_underlying_from_value`, `error_underlying_from_value_binary`,
  `error_underlying_from_nested_value`, `error_underlying_from_dictionary_value`,
  `error_underlying_configuration_instance`, `error_underlying_configuration_type`. The
  probe's error carries a number, each probe throws another one, and the probe records the
  number found in the underlying error, so an error that was dropped or replaced shows.

User info
- U41. Whether the encoder a value is handed holds exactly the caller's entries (the value
  records the count), also below the top and in `superEncoder()`: `userinfo_visible_in_encode`,
  `userinfo_absent_in_encode`, `userinfo_visible_in_nested`,
  `userinfo_visible_in_super_encoder`. The last one writes, through an unkeyed container of
  the encoder `superEncoder()` returned, the string found under the caller's key and then
  `userInfo.count` of that encoder, so an encoder with the entry and others beside it gives
  another integer than one with the entry alone.

Encoding with a configuration
- U42. [encP] and [encV] have no description. That the value's
  `encode(to:configuration:)` gets the configuration, that the provider overload uses the
  provider's static value, and that format, user info, and errors behave as in `encode(_:)`:
  `configuration_instance_basic`, `configuration_instance_zero`,
  `configuration_instance_binary`, `configuration_instance_error`,
  `configuration_instance_user_info`, `configuration_type_basic`, `configuration_type_binary`,
  `configuration_type_error`, `configuration_type_user_info`,
  `configuration_type_matches_instance`.

## Not probed

A probe that ends the process gets no golden (PROMPT.md §7.2), and a probe must give the same
values on every run (PROMPT.md §7.1), so these stay open; an implementation may do whatever
the documentation permits (PROMPT.md §3):

- Misuse of the encoder a value is handed: a second value written into a single-value
  container, or a container of another kind asked for after one was written to. The pages name
  no outcome.
- One encoder used from several threads at once, which `Sendable` permits.
- Whether `PropertyListEncoder` can be subclassed: [E] shows `class` and says nothing about
  `open`. [OSS-E] declares it `open`. A probe would be a subclass that overrides
  `encode(_:)`; it builds or it does not, and a probe that does not build gets no golden.
- The conformances to `TopLevelEncoder` and `NetworkEncoder` (see "Scope").
- A format made from a raw value that no case has: `init(rawValue:)` of the enumeration is
  failable [PF], so there is no such value to assign.

If the oracle's three runs of a key-order probe (U13, U31) do not agree, the order is not
fixed and the probe is quarantined by the rules of PROMPT.md §7.2; this section is then where
that is recorded.

## Probes

380 probes: 280 public and 100 holdout (26.3%).

| Group | Public | Holdout | What |
|---|---|---|---|
| `compile_*` | 7 | 0 | one per `api-docs` entry or shared, see below |
| `init_*` | 7 | 2 | defaults, reference semantics |
| `format_*` | 15 | 5 | `outputFormat` read back, on the output, `openStep` |
| `xml_*` | 76 | 29 | the text of XML output for each kind of value |
| `nil_*` | 17 | 8 | nil in every place it can be written |
| `top_*` | 23 | 7 | values that are not an array or a dictionary, and their errors |
| `container_*` | 26 | 8 | the encoder and the containers a value is handed |
| `dict_*` | 10 | 3 | dictionaries and their keys |
| `error_*` | 12 | 5 | errors thrown by the value, and what comes out of them |
| `binary_*` | 55 | 16 | binary output: its bytes (`binary_bytes_*`) and its values read back |
| `reuse_*` | 4 | 1 | one encoder used again |
| `userinfo_*` | 15 | 7 | `userInfo` |
| `configuration_*` | 13 | 9 | both `encode(_:configuration:)` overloads |

- Every `api-docs` entry has a compile probe (PROMPT.md §7.5 item 2), named under
  `compileProbe`; all 7 are public since `api-docs` names them. A compile probe binds the
  member to a function type, a key path, or a local generic function of the documented type
  and records one value. The class and its `Sendable` conformance share
  `compile_type_PropertyListEncoder`. `compile_outputFormat` binds the key path under the
  alias of [alias] and again under the enumeration's own name, so the build shows that the
  two are one type.
- What the compile probes cannot show: `@preconcurrency` on `userInfo`. It rests on [info].
  Nor do they show `throws` on the three `encode` methods: `compile_encode`,
  `compile_encode_configuration_instance`, and `compile_encode_configuration_type` call the
  member with `try` inside a local generic function, and `try` before a call that cannot
  throw is only a warning; a build that passes cannot show the opposite either, since a
  function that does not throw converts to a throwing function type. That the methods throw
  rests on [enc], [encP], [encV] and on the behavior probes whose goldens record a thrown
  error (`top_level_int`, `configuration_instance_error`, `configuration_type_error`).
- Every member has at least three behavior probes: a normal case, a boundary (an empty
  container, a value that is no container, nil, the limits of the number types, `openStep`),
  and an interaction with another member (the format together with user info, a configuration
  together with the format and with user info, one encoder used with two formats).
- Most probes record four values through one helper: `format`, which is `binary` when the
  output starts with the bytes of `bplist`, `text` otherwise, and `none` without output;
  `text`; `error`, one of `none`, `invalidValue`, `own` (the error the probe's own type
  threw), `other`; and `path`, the string values of the coding path of an `invalidValue`.
- `text` of XML output is the output itself as UTF-8. `text` of binary output is not the
  encoder's: the probe has `PropertyListSerialization` read the output and write what it read
  as XML, so that the kinds of the values (integer, real, boolean, string, date, data) show as
  element names without the probe asking an `NSNumber` what it is (`nashi-probe-author.md` R58).
  Such a probe therefore also depends on those two methods; the `binary_bytes_*` probes do not, they
  record the output as hexadecimal digits. Only the `binary_bytes_*` probes are evidence of what the
  encoder stored (widths, bit patterns, the order of keys); a `binary_*` probe without `bytes`
  in its name shows which values and kinds a reader finds in the output, and a failure of one
  may lie in `PropertyListSerialization`.
- Some probes of the first set record more than one thing under separate keys:
  `reuse_same_result` and `reuse_same_result_binary` (whether two outputs are equal, and the
  text of a third), `userinfo_remove_all` and `userinfo_survives_format_change` (the property
  and what an encode sees), `error_leaves_encoder_usable` (the failed call and the next one),
  `xml_small_integer_types` (six integer types). They keep their goldens; a difference names
  the key that differs, and each of those behaviors also has a probe of its own
  (`reuse_two_encoders_same_output`, `userinfo_remove`, `userinfo_set_and_read_back`,
  `error_from_value`, `xml_integer_small`).
- Key names that a struct could not have, and keys in a chosen writing order, are encoded by a
  type that writes the given names through a keyed container with the index of each name as
  its value.
- Probes with more than one key record the order the encoder gives them. Should that order
  turn out not to be fixed (see "Not probed"), those probes go the way of the key-order probes
  and the single-key probes still cover the forms; most probes have one key or none for that
  reason.
- Holdout: each of the 100 holdout probes is made of the statements of one public probe of
  the same group with other literal values of the same kind (other integers, other strings,
  other key names, another date with the same fraction, another provider with another factor,
  another optional type for a nil, one element more in an array, the same assignments in
  another order). No holdout probe calls a member or uses a format that its public probe does
  not (`nashi-probe-author.md` R60). The public probes that have such a counterpart include boundary
  and "Unspecified" cases: `outputFormat` and `userInfo` read back, also after a whole dictionary
  was assigned; two references to one encoder; nil in an array, in a dictionary, through
  `encodeNil`, through `encodeIfPresent`, as a struct member, as the whole value, and in the
  binary bytes; values that are not containers, in both formats, and the details and the
  underlying error of their error; `openStep`, its underlying error, `openStep` followed by
  `xml`, and `openStep` through a configuration; key order by case and by digits, in XML and
  in the binary bytes with two and with three keys; escapes in strings and keys; a control
  character; a `UInt64` above `Int64`; float digits; the infinities in XML and in the binary
  bytes, and a NaN in the binary bytes; date fractions on both sides of the reference date
  and a year of five digits; data padding, a data slice, long data; empty arrays in an array;
  integer widths, repeated strings, and float width in the binary bytes; duplicate keys;
  `superEncoder()` in a keyed and an unkeyed container and unused; user info at the top,
  below it, and in `superEncoder()`; errors after partial output and the underlying error of
  an error the value threw; and both configuration overloads in both formats, with user
  info, with a value that is no container, and with their errors. The public probes without
  a counterpart are the compile probes and the rest of each group; among them are the probes
  that have no input to vary (the defaults of a new encoder, a value that encodes nothing at
  the top, unused containers, the empty containers at the top, negative zero).
- No probe depends on the clock, the default locale, the default time zone, the network, or
  the file system. Dates are built from fixed intervals; the one locale used (for parsing a
  `Decimal`) is `en_US_POSIX`.

## Linux, before the oracle

`tools/conform --no-write --holdout --filter Foundation/PropertyListEncoder` built and ran the
probes on Linux against the toolchain's Foundation on 2026-11-24, to see that the sources
compile and end. That run was no judgment: it came before the goldens, and the comparator
answered `NO_GOLDEN` for all 326 probes (259 public, 67 holdout). The runner wrote a result
document with status `ran` for each of the 326; none failed to build and none ended the
process. No probe was changed after that run. What the toolchain's Foundation recorded is not
a source of this memo (PROMPT.md §2.1 item 4) and nothing above is taken from it.

## After the first review

The review of the first 326 probes and their goldens found items the goldens did not settle.
54 probes were added for them, 21 public and 33 holdout, and none was changed or removed: the
underlying error of an `invalidValue` (U3, U6, U43), three keys in the binary bytes (U31), the
infinities and NaN in the binary bytes (U18), and holdout counterparts for public probes that
had none. `tools/conform --no-write --holdout --filter Foundation/PropertyListEncoder` built
and ran all 380 on Linux on 2026-11-24 and answered `NO_GOLDEN` for exactly these 54; they
wait for the oracle. What that run recorded for them is not a source of this memo.

## After the second review

Two findings, neither marked must-fix.

- `userinfo_visible_in_super_encoder` and its holdout counterpart recorded only the string
  under the caller's key, although U41 says the count is recorded in `superEncoder()` too.
  Both now also write `userInfo.count` of the encoder `superEncoder()` returned, the public
  one with the key `context` and the holdout one with another key and text. Their sources
  changed, so their goldens are the oracle's to write again.
- The `binary_*` probes without `bytes` in the name, and every other probe whose output is
  binary, record what `PropertyListSerialization` reads from the output and writes as XML.
  That is left as it is and stays a known limit of those probes: their goldens also pin the
  reader's and the XML writer's text (the digits of a real, the wrapping of data, the words
  for the infinities), and when the reader refuses the output the probe records format
  `binary` with a null `text`, the same as it would for an output it read but could not
  turn into XML. What the encoder itself stored is pinned without the reader by the
  `binary_bytes_*` probes, which record the bytes as hexadecimal digits for each kind of
  property-list value (boolean, integer, real, string, date, data, array, dictionary). A
  failing read-back probe beside passing `binary_bytes_*` probes of the same kinds may
  have its cause in `PropertyListSerialization`.

## Observed after the reviews

The goldens of the probes the reviews added, read 2026-12-07. Each line names its golden and
says no more than that golden records (`nashi-spec-author.md` R70).

- U1: `init_default_output_format` records the case `binary` and the raw value 200.
- U3: `format_openstep_error_underlying_array` records that the underlying error of the
  `invalidValue` is a `CocoaError` with the code 3852. [OSS-E] throws the code
  `propertyListWriteInvalid` there, and `Sources/FoundationEssentials/Error/ErrorCodes.swift`
  of the same repository gives that code the raw value 3852; the pages
  https://developer.apple.com/documentation/foundation/cocoaerror/propertylistwriteinvalid and
  https://developer.apple.com/documentation/foundation/nspropertylistwriteinvaliderror-swift.var
  (fetched 2026-12-07) name the code and do not print its number. The outer description is
  the one of U6, so the two errors differ only below the context.
- U6: `top_level_error_underlying_int` records that the underlying error is itself an
  `invalidValue` with an empty path, whose description names the static type of the value
  (`Int`) and the kind of fragment it became (a number). `top_level_error_underlying_nil`
  records the same for a nil `Int?`: the type is written `Optional<Int>` and the kind is a
  string, which agrees with U8.
- U8, U9: `nil_array_optionals` records a string element with the text `$null` where the nil
  stood, so the guess of U9 at the marker was right and its two probes ask the right question.
- U18: `xml_double_infinity` records the two infinities as real elements with the texts
  `+infinity` and `-infinity`, and no error.
- U43: `error_underlying_from_value` records that the underlying error is the probe's own
  error and carries the number the probe threw (7).
- U41: `userinfo_visible_in_super_encoder` (golden rewritten by the oracle after the second
  review) records no error and an XML array whose one element is an array of the string
  `above` and the integer 1: the encoder `superEncoder()` returned holds the caller's entry
  and no other.
- U42, with U5: `configuration_instance_top_level_int` records no error and an XML document
  whose only element is the integer. The configuration overload therefore does not refuse a
  value that is no container, where `encode(_:)` does (`top_level_error_details_int`).

The texts of the descriptions are one sentence per kind of fragment (boolean, number, string,
date) and one for a value that encoded nothing, with the type's name set in; [OSS-E] has the
five. The domain of the underlying description is these five cases, and the public probes
record it whole (`nashi-probe-author.md` R68): number (`top_level_error_underlying_int`,
`_int_binary`), string (`_string`, `_nil`), date (`_date`), boolean
(`top_level_error_underlying_bool`) and encoded nothing
(`top_level_error_underlying_encodes_nothing`). The last two were added after the third review;
their goldens, read 2026-12-07, record each an underlying `invalidValue` with an empty path and no
further error: `top_level_error_underlying_bool` with a description that names the type `Bool` and a
boolean fragment, `top_level_error_underlying_encodes_nothing` with one that names the probe's type
`Nothing` and says it encoded no values. Both agree with [OSS-E].

## What Nashi declares

Nothing is declared by this unit, and no body is `nashiUnimplemented`: every one of the eight
symbols of the area is declared and implemented on the target already.

- The module `Foundation` of the target exports swift-foundation's `FoundationEssentials`
  (ADR-0041, `ThirdParty/swift-foundation/README.md`), and [OSS-E] is one of its sources. It
  declares the class, `init()`, `encode(_:)`, the two `encode(_:configuration:)` overloads,
  `outputFormat`, `userInfo` (with `@preconcurrency`) and the conformance to `Sendable`, with
  the signatures of the eight `api-docs` entries. The entries are unchanged.
- The class is `open` there and its four members other than `init()` are `open` too; [E]
  shows `class` and does not say (see "Not probed").
- [OSS-E] states the availability of the conformance to `Sendable` as iOS 16.0, and [E] lists
  the conformance without a version of its own; `api-docs` keeps the class's 8.0. No probe can
  tell the two apart on a target whose deployment version is above both.
- `PropertyListDecoder.PropertyListFormat`, the type of `outputFormat`, is on the target an
  enumeration of its own with the cases `xml` (100), `binary` (200) and `openStep` (1),
  declared in [OSS-D]; that file makes it an alias of
  `PropertyListSerialization.PropertyListFormat` only in the build of Apple's framework. It
  belongs to the area of `PropertyListDecoder` and has no `api-docs` entry yet.

## For the implementer

What [OSS-E] does, stated so that it can be held against the goldens; where a golden is named
it records the same.

- A new encoder writes the binary format (`init_default_output_format`) and has no user info.
- `encode(_:)` encodes the value into a tree first. A tree that is a boolean, a number, a
  string or a date is refused, each with its own sentence, and so is a value that encoded
  nothing; data as the whole value is not among the refused kinds in [OSS-E], and
  `top_level_data` and `top_level_data_binary` hold what the oracle does with it. Every error
  that leaves the call, the value's own included, is wrapped once: `invalidValue` with the
  value, an empty path, one fixed description and the caught error as the underlying error
  (U6, U43).
- `openStep` throws a `CocoaError` of the write-invalid code before anything is encoded, and
  it is wrapped the same way (U3).
- The overload that takes a configuration value has no check of the kind of the tree
  (`configuration_instance_top_level_int`); the overload that takes a provider type calls it
  with the provider's static configuration.
- The format is read once, when a call begins.

What the probes need of the target that this area does not hold. It was found by reading the
probe sources and [OSS-D], [OSS-S]; nothing was built.

- 259 of the 280 public probes name `PropertyListSerialization.PropertyListFormat` (the helper
  that makes an encoder takes the format under that name), and 199 of them also call
  `PropertyListSerialization.propertyList(from:options:format:)` and
  `data(fromPropertyList:format:options:)` to read binary output back (see "Probes"). The 21
  that name neither are the seven compile probes except `compile_outputFormat`, which is among
  the 259, and `configuration_instance_openstep`, the four `format_openstep_encode_*`,
  the four `top_level_error_details_*`, `init_default_user_info`,
  `init_reference_semantics_user_info`, `userinfo_assign_whole_dictionary`,
  `userinfo_int_value`, `userinfo_same_raw_value` and `userinfo_set_and_read_back`.
- `PropertyListSerialization` is the area `Foundation/PropertyList` (ADR-0055 (e)); its class,
  its two methods and the codec behind them are that area's, and this unit declares none of
  it, so that the class and its `api-docs` entries exist once. Until that class is on main for
  the target, the 259 probes do not build there and the area cannot be listed. The dependency
  goes one way: no probe of this area is needed by that one. The item that lists this area
  therefore comes after `Foundation/PropertyListListing` (which lists `Foundation/PropertyList`
  and itself follows `Foundation/PropertyListSources`); its BACKLOG line needs that `after=`,
  which the probes cannot supply. No probe is changed for it: the read-back through
  `PropertyListSerialization` is how the binary output is observed ("After the second
  review"), and dropping it would lose what those probes check.
- Answer to review: the 261 build failures ("cannot find type PropertyListSerialization") are
  this dependency and no probe error; the 21 probes that do not name it pass alone. The BACKLOG
  line of the listing item lacks the `after=Foundation/PropertyListListing` asked for above,
  which only the planner can add (probes and memo cannot). While `Foundation/PropertyList` is
  marked stuck, this area stays unlisted. No probe or golden changes: the area's probes pass
  under the official toolchain, and the encoder itself comes from swift-foundation.
- The two names of the format must be one type, in whichever direction the alias runs:
  `compile_outputFormat` binds the key path of `outputFormat` under both, and the helper hands
  a `PropertyListSerialization.PropertyListFormat` to the property. [alias] and [PF] make the
  enumeration `PropertyListSerialization`'s and the decoder's name the alias; on the target
  the enumeration is the decoder's ([OSS-D]), and [OSS-S] shows the other direction, the alias
  inside `PropertyListSerialization`. Either satisfies every probe of this area; which one
  the target takes is decided in `Foundation/PropertyList`, where a probe that prints the
  type's name would tell them apart.
- A read-back probe that fails while the `binary_bytes_*` probes of the same kinds pass has
  its cause in the reader or the XML writer of `PropertyListSerialization` ("After the second
  review"): the digits of a real, the line breaks of data, the words for the infinities and
  the order of the keys in that text are all the writer's.
- The probes also use `Data`, `Date`, `URL`, `UUID`, `Decimal` (parsed with the locale
  `en_US_POSIX`), `CocoaError` (the underlying error of U3 is found with a cast to it) and
  `String(data:encoding:)`, all of which the target exports from swift-foundation
  (`docs/known-gaps.md`, "Foundation on the target").
- [OSS-E] is Apple's code under `ThirdParty/swift-foundation/`. If a golden disagrees with it,
  the change is made there and recorded in that directory's README, as its three earlier
  changes are; nothing of the encoder is copied into `Sources/Foundation/`.
