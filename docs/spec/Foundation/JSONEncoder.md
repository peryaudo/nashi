<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/JSONEncoder

Spec memo for the class `JSONEncoder`, its option set `OutputFormatting`, and its four nested
strategy enumerations (PROMPT.md §7.6 step 2). Every statement is an own-words summary of the
cited page; nothing is quoted. "Unspecified" marks what the pages do not say; each such item
names the public probes that ask the oracle. Probe names are relative to
`conformance/probes/Foundation/JSONEncoder/`; holdout probes are counted but never named here
(PROMPT.md §7.4), so an item may have more probes than it lists. The pinned oracle is iOS 26.2
(`oracle/ORACLE_ENV.json`).

`Foundation/JSONEncoder` was written as a baseline area (PROMPT.md §7.6): the memo,
the `api-docs` entries, the probes and their goldens, judged against the toolchain's Foundation
with nothing under `Sources/`. The unit of 2026-12-07 brings it to the Nashi target
(`conformance/TARGET_AREAS.txt`, PROMPT.md §6.3); what the area has there and what
it lacks is "On the target", and what is declared for it is "Declarations". The pages, the
entries, the probes and the goldens of this area are unchanged by that unit, and no page was
fetched for this memo; the `CGFloat` the unit declares has its own memo, whose Sources table
lists the pages its `api-docs` entries cite (`docs/spec/Foundation/CGFloat.md`).

## Sources

Fetched 2026-11-24 from developer.apple.com, one page at a time, 1.5 seconds apart. `E/` stands
for `https://developer.apple.com/documentation/foundation/jsonencoder/`.

| Tag | Page |
|---|---|
| [E] | https://developer.apple.com/documentation/foundation/jsonencoder |
| [init] | E/init() |
| [enc] | E/encode(_:) |
| [encP] | E/encode(_:configuration:)-721tx (provider type) |
| [encV] | E/encode(_:configuration:)-8l39i (configuration value) |
| [fmtP] | E/outputformatting-swift.property |
| [fmtS] | E/outputformatting-swift.struct and below it `prettyprinted`, `sortedkeys`, `withoutescapingslashes`, `init(rawvalue:)`, `rawvalue` |
| [keyP] | E/keyencodingstrategy-swift.property |
| [keyE] | E/keyencodingstrategy-swift.enum |
| [keyDef] | E/keyencodingstrategy-swift.enum/usedefaultkeys |
| [keySnake] | E/keyencodingstrategy-swift.enum/converttosnakecase |
| [keyCus] | E/keyencodingstrategy-swift.enum/custom(_:) |
| [info] | E/userinfo |
| [dateP] | E/dateencodingstrategy-swift.property |
| [dateE] | E/dateencodingstrategy-swift.enum and below it `deferredtodate`, `iso8601`, `formatted(_:)`, `millisecondssince1970`, `secondssince1970` |
| [dateCus] | E/dateencodingstrategy-swift.enum/custom(_:) |
| [dataP] | E/dataencodingstrategy-swift.property |
| [dataE] | E/dataencodingstrategy-swift.enum and below it `base64`, `deferredtodata` |
| [dataCus] | E/dataencodingstrategy-swift.enum/custom(_:) |
| [floatP] | E/nonconformingfloatencodingstrategy-swift.property |
| [floatE] | E/nonconformingfloatencodingstrategy-swift.enum and below it `converttostring(positiveinfinity:negativeinfinity:nan:)`, `throw` |
| [EE] | https://developer.apple.com/documentation/swift/encodingerror/invalidvalue(_:_:) |
| [Enc] | https://developer.apple.com/documentation/swift/encoder |
| [EWC] | https://developer.apple.com/documentation/foundation/encodablewithconfiguration with `encode(to:configuration:)` and `encodingconfiguration` |
| [ECP] | https://developer.apple.com/documentation/foundation/encodingconfigurationproviding with `encodingconfiguration-swift.type.property` and `encodingconfiguration-swift.associatedtype` |
| [CUK] | https://developer.apple.com/documentation/swift/codinguserinfokey and `init(rawvalue:)` |
| [OS] | https://developer.apple.com/documentation/swift/optionset and https://developer.apple.com/documentation/swift/setalgebra/init() |
| [TLE] | https://developer.apple.com/documentation/combine/toplevelencoder with `encode(_:)` and `output` |
| [NE] | https://developer.apple.com/documentation/network/networkencoder |

Facts that come from the oracle and not from a page are marked "Oracle observation" where they
stand. Where a golden and a page disagree, the golden decides (PROMPT.md §3).

## Scope

- In: 47 entries of `api-docs/Foundation.json` with `"area": "Foundation/JSONEncoder"`: the
  class and its `Sendable` conformance; `init()`; `encode(_:)`; the two
  `encode(_:configuration:)` overloads; the six properties (`outputFormatting`,
  `keyEncodingStrategy`, `userInfo`, `dateEncodingStrategy`, `dataEncodingStrategy`,
  `nonConformingFloatEncodingStrategy`); the struct `OutputFormatting` with its six documented
  conformances, three options, `init(rawValue:)`, `rawValue`, and `init()`; and the four
  enumerations `KeyEncodingStrategy` (3 cases), `DateEncodingStrategy` (6),
  `DataEncodingStrategy` (3), `NonConformingFloatEncodingStrategy` (2), each with its
  `Sendable` conformance.
- The two `encode(_:configuration:)` overloads share a `name`; an entry is identified by `name`
  together with `declaration` and `url`.
- `OutputFormatting.init()` is listed on [fmtS] under the options' creation, but the link there
  leads to the encoder's own `init()`. It is recorded as a requirement member of `SetAlgebra`
  (`requirementOf`, [OS]) with the availability of the struct.
- Out: the conformances to `TopLevelEncoder` ([TLE], Combine) and `NetworkEncoder` ([NE],
  Network, iOS 26.0), which [E] lists. They need a module other than Foundation and belong to
  the areas of those modules. [TLE] is why `encode(_:)` returns `Data`: it is the protocol's
  one method, with `Data` as the `Output`.
- Not in `api-docs`: `Copyable`, `Escapable`, and `SendableMetatype`, which the pages list under
  "Conforms To"; the compiler derives them and there is nothing to declare.
- Out: the members `OutputFormatting` gets from default implementations of `OptionSet` and
  `SetAlgebra` (`contains`, `union`, `insert`, ...). [fmtS] lists none of them; the `options_*`
  probes use them as the interaction case.
- Out: the protocols `Encoder`, the three container protocols, `CodingKey`, `EncodingError`,
  `EncodableWithConfiguration`, and `EncodingConfigurationProviding`. The probes implement and
  call them, because what the encoder hands to a value is observable only through them; their
  entries belong to their own areas.
- Nothing in this area is deprecated.

## Documented behavior

The type [E] [init]
- A class whose instances turn values of `Encodable` types into JSON. Declared `class
  JSONEncoder`, iOS 8.0; conforms to `Sendable`.
- `init()` makes an encoder that can be used again and again, with default formatting and
  default strategies.
- The example on [E] shows a struct with three members pretty-printed as an object with the
  members in declaration order, a space on both sides of each colon, and a two-space indent.
  It is an example, not a statement of the format; see "Unspecified".

Encoding [enc] [EE]
- `encode(_:)` takes any `Encodable` value and returns the JSON as `Data`.
- It throws: whatever error the value or a nested value throws while encoding itself;
  `EncodingError.invalidValue` when the value cannot be written as a JSON array or object; and
  `EncodingError.invalidValue` when the value holds an infinite or NaN floating-point number
  under the default float strategy.
- Oracle observation (goldens of `encode_top_level_*`, iOS 26.2): a top-level number, string,
  boolean, or nil does not throw; it is written as a JSON fragment (`42`, `true`, `null`).
- `invalidValue` carries the value that was tried and a context for debugging [EE].

Encoding with a configuration [encP] [encV] [EWC] [ECP]
- Two overloads for values of `EncodableWithConfiguration` types, both iOS 17.0, both returning
  `Data` and throwing. One takes the configuration value itself; the other takes the type of an
  `EncodingConfigurationProviding` whose configuration type is the value's. Their pages have no
  description.
- An `EncodableWithConfiguration` type encodes itself through
  `encode(to:configuration:)`; a provider gives its configuration through the static property
  `encodingConfiguration`.

Output formatting [fmtP] [fmtS]
- `outputFormatting` decides how readable and how large the output is and in which order the
  elements come. Its type is the option set `OutputFormatting` over `UInt`.
- `.prettyPrinted` (iOS 8.0): generous white space and indentation.
- `.sortedKeys` (iOS 11.0): keys in lexicographic order.
- `.withoutEscapingSlashes` (iOS 13.0): a slash gets no escape character in front. By
  implication a slash is escaped without the option.
- `init(rawValue:)` makes a value from a raw value; `rawValue` is a `let` of type `UInt`.
- `OutputFormatting` conforms to `OptionSet`, `SetAlgebra`, `RawRepresentable`,
  `ExpressibleByArrayLiteral`, `Equatable`, and `Sendable`. [OS] describes the convention that
  each option is one bit of the raw value and that the set operations come for free when the
  raw value is a fixed-width integer.

Keys [keyP] [keyE] [keyDef] [keySnake] [keyCus]
- `keyEncodingStrategy` decides how a type's coding keys become JSON keys.
- `.useDefaultKeys` is the strategy when none is set. It leaves the names alone; names given by
  a nested `CodingKeys` enumeration are used as they are, not the property names.
- Strategies other than `.useDefaultKeys` may cost time, since they may look at and change every
  key.
- `.convertToSnakeCase` turns camel-case keys into snake-case keys in three steps: split the
  name into words, keeping underscores at the start and the end; put an underscore between the
  words; make the result lower case. Word boundaries are found with the character sets of
  upper-case and lower-case letters, and the lower-casing uses the system locale. The page's
  examples: `feeFiFoFum` and `fee_fi_fo_fum` both give `fee_fi_fo_fum`; `xmlContents` gives
  `xml_contents`; a struct with `goldWinner`, `silverWinner`, `bronzeWinner` gets
  `gold_winner`, `silver_winner`, `bronze_winner`.
- `.custom` takes a function from the coding path to a coding key. Its page says it runs once
  for each key of the value. Oracle observation (goldens of `key_custom_dictionary_keys`,
  `key_custom_int_dictionary_keys`, `key_custom_no_keys_no_calls`, iOS 26.2): it is not applied
  to the keys of a dictionary with `String` keys, but it is applied to those with `Int` keys. Its argument is the sequence of keys that leads to the value being encoded, the
  current key last; its result is the key to write. The page's example gives every key named
  `value` the name `a.` plus the path joined by dots, so that three nested structs get
  `a.value`, `a.b.value`, `a.b.c.value`, while the keys `b` and `c` stay.

User info [info] [CUK] [Enc]
- `userInfo` is a dictionary from `CodingUserInfoKey` to any sendable value with which the
  caller hands context to the encoding. `Encoder` has a property of the same name [Enc], which
  is where a value being encoded reads it.
- A `CodingUserInfoKey` is made from a string by a failable initializer [CUK].

Dates [dateP] [dateE] [dateCus]
- `dateEncodingStrategy` defaults to `.deferredToDate`, which uses the encoding `Date` itself
  provides.
- `.secondsSince1970` and `.millisecondsSince1970` write the seconds and the milliseconds since
  midnight UTC of 1 January 1970.
- `.iso8601` (iOS 10.0) writes the date as ISO 8601 and RFC 3339 prescribe.
- `.formatted` leaves the form to the given `DateFormatter`.
- `.custom` calls the given function with the date and an encoder. An error it throws
  propagates; if it encodes nothing, the encoder writes an empty JSON object in the date's
  place.

Data [dataP] [dataE] [dataCus]
- `dataEncodingStrategy` defaults to `.base64`, which writes the bytes in Base-64.
- `.deferredToData` uses the encoding `Data` itself provides.
- `.custom` calls the given function with the data and an encoder. Its page says that when the
  function throws, the encoder uses an empty container in place of the data. Oracle observation
  (goldens of `data_custom_throws`, `data_custom_throws_in_struct`,
  `data_custom_throws_after_writing`, iOS 26.2): the function's own error propagates out of
  `encode(_:)` and there is no output, as on the date page; the golden decides (PROMPT.md §3).

Exceptional numbers [floatP] [floatE]
- `nonConformingFloatEncodingStrategy` defaults to `.throw`, which throws when it meets an
  infinity or a NaN.
- `.convertToString(positiveInfinity:negativeInfinity:nan:)` writes the given string for each
  of the three.

## Unspecified: confirm with a probe

Each item is followed by the public probes that record it.

A new encoder
- The raw value of the default `outputFormatting` and the content of the default `userInfo`:
  `init_default_output_formatting`, `init_default_user_info`.

Top-level values
- [enc] says a value that is not an array or an object throws `invalidValue`. Whether that
  still holds for a number, a string, a boolean, and nil: `encode_top_level_int`,
  `encode_top_level_string`, `encode_top_level_bool`, `encode_top_level_double`,
  `encode_top_level_nil`, and with a date, data, and the float strategies
  `date_default_top_level`, `data_base64_top_level`, `float_convert_top_level`.
- A top-level value whose `encode(to:)` asks for no container, and the same as an element:
  `encode_value_encodes_nothing`, `encode_value_encodes_nothing_in_array`.

Numbers
- How a `Double` is written: without a fraction, with one, with an exponent, negative zero:
  `encode_double_whole`, `encode_double_fraction`, `encode_double_exponent`,
  `encode_double_negative_zero`.
- Whether a `Float` gets its own shortest digits or those of the `Double` it widens to:
  `encode_float_values`.
- `Decimal`, also with more digits than a `Double` holds, and a `Decimal` that is not a number:
  `encode_decimal`, `encode_decimal_long`, `float_decimal_nan`.
- Whether the float strategy applies to `CGFloat`, and which string a negative or signaling NaN
  gets: `float_cgfloat_infinity`, `float_convert_negative_nan`.
- [floatE] says the given string is written for the number and nothing about a string that
  holds a quotation mark or a slash, which a string value would get escaped. Whether the
  strings of `.convertToString` are escaped, as elements of an array, as the value of a
  dictionary, as members of a struct, and as the top-level value:
  `float_convert_escaped_strings`, `float_convert_escaped_strings_in_dictionary`,
  `float_convert_escaped_strings_in_struct`, `float_convert_escaped_strings_top_level`.
  Oracle observation (goldens of these four, iOS 26.2): in an array of doubles the strings stand
  between quotation marks with neither the quotation marks nor the slash inside them escaped,
  so the output is not valid JSON; as a dictionary value, as a struct member, and as the
  top-level value they are escaped as a string value is (`\"`, `\/`).

Strings
- The escapes of the named control characters, of the other control characters and DEL, and the
  case of the hexadecimal digits: `encode_string_control_named`,
  `encode_string_control_numbered`.
- Whether characters outside ASCII, outside the basic plane, U+2028 and U+2029 are escaped, and
  whether a decomposed character is kept: `encode_string_non_ascii`, `encode_string_emoji`,
  `encode_string_line_separators`, `encode_string_decomposed`.

Collections and Foundation types
- Nil elements and nil dictionary values; a nil member of a synthesized conformance; an
  explicit `encode(_:forKey:)` of a nil optional: `encode_array_optionals`,
  `encode_dictionary_optional_values`, `encode_struct_optional_nil`,
  `encode_keyed_optional_encode`.
- Dictionaries whose keys are integers (and how `.sortedKeys` orders them), a string-backed
  enum, or doubles: `encode_dictionary_int_keys`, `encode_dictionary_enum_keys`,
  `encode_dictionary_double_keys`.
- The forms of `URL` (also relative to a base), `UUID`, a closed range, and an enum with
  associated values: `encode_url`, `encode_url_relative`, `encode_uuid`, `encode_range`,
  `encode_enum_with_payload`.

The encoder a value is handed
- The coding path below a key and an array index, with the string and integer of the index
  element: `encode_coding_path_nested`.
- A single-value container that is never written: `encode_container_unused_single`.
- The same key encoded twice: `encode_keyed_duplicate_key`.
- Which part of a coding key with an integer value becomes the JSON key:
  `encode_int_coding_key`.
- `superEncoder()`: the key it writes under in a keyed container, its place in an unkeyed one,
  and what is left when it is never written to: `encode_super_encoder_keyed`,
  `encode_super_encoder_unkeyed`, `encode_super_encoder_unused`.

Errors
- The coding path, the debug description, and the attached value of `invalidValue` for an
  exceptional number: `encode_error_path_nested`, `encode_error_debug_description`,
  `encode_error_value_payload`.

Output formatting
- The exact white space of `.prettyPrinted` for objects, arrays, and empty containers:
  `formatting_pretty_object`, `formatting_pretty_array`, `formatting_pretty_empty_array`,
  `formatting_pretty_empty_object`, `formatting_pretty_empty_nested`.
- What "lexicographic" means for `.sortedKeys`: upper against lower case, digits as numbers or
  as characters, letters outside ASCII, punctuation: `formatting_sorted_keys_case`,
  `formatting_sorted_keys_digits`, `formatting_sorted_keys_non_ascii`,
  `formatting_sorted_keys_punctuation`.
- Whether the keys are sorted as written or as they were before the key strategy:
  `formatting_sorted_keys_after_key_strategy`.
- The raw values of the three options; whether `init(rawValue:)` keeps bits no option has; what
  the encoder does with such bits: `options_raw_values`, `options_init_raw_value_unknown_bits`,
  `formatting_unknown_bits`.

`.convertToSnakeCase`
- Runs of capitals, inside a name and at its end: `key_snake_upper_runs`,
  `key_snake_upper_run_at_end`. A name that starts with a capital: `key_snake_capitalized`.
- Digits next to capitals: `key_snake_digits`.
- A name of underscores only, underscores inside a camel-case name, upper-case words joined by
  underscores, the empty key: `key_snake_only_underscores`, `key_snake_inner_underscores`,
  `key_snake_all_uppercase_words`, `key_snake_empty_key`.
- Capitals outside ASCII; spaces, hyphens, and dots between words: `key_snake_non_ascii`,
  `key_snake_non_letters`.
- Whether names given by a `CodingKeys` enumeration are converted, and whether the keys of a
  dictionary are: `key_snake_coding_keys_values`, `key_snake_dictionary_keys`.
- Two keys that convert to one name: `key_snake_collision`.
- Whether the coding path a nested value sees, and the coding path of an error, hold the
  original or the converted key: `key_snake_coding_path`, `key_snake_error_path`.

`.custom` for keys
- The path element for an array index: `key_custom_path_through_array`.
- Whether the path the function gets holds the parents' original or converted keys:
  `key_custom_path_after_renamed_parent`. The parent is a key of a keyed container, which the
  function does change, and the function joins the path as it gets it and puts a mark only on
  the key it returns, so a converted parent shows as a second mark.
- Whether the function is applied to dictionary keys, and what it gets for an integer key:
  `key_custom_dictionary_keys`, `key_custom_int_dictionary_keys`.
- Two keys mapped to one name; a returned key with an integer value: `key_custom_collision`,
  `key_custom_returns_int_key`.
- Whether the function is asked about the key of `superEncoder()`: `key_custom_super_key`.
- Whether the coding path a nested value sees below a changed key holds the original or the
  changed key: `key_custom_coding_path`, with a member of a struct as the key. Oracle
  observation (golden of `key_custom_dictionary_keys`, iOS 26.2): the function is not applied
  to the keys of a dictionary with string keys, so such a key cannot serve as the changed
  parent in either of these two probes.
- [keyCus] says the function runs once per key; `key_custom_call_count` counts the calls.

Dates
- The form `.deferredToDate` gives: `date_default_reference_zero` (with `date_default_fraction`,
  `date_default_negative`, `date_default_epoch`).
- Whether `.millisecondsSince1970` keeps fractions of a millisecond, and its digits for a
  present-day date: `date_milliseconds_fraction`, `date_milliseconds_precision`.
- What `.iso8601` does with fractions of a second, on both sides of 1970, and with years of
  five digits and before year 1: `date_iso8601_fraction`, `date_iso8601_fraction_negative`,
  `date_iso8601_year_ten_thousand`, `date_iso8601_before_common_era`.
- A date at infinity under `.secondsSince1970`, with either float strategy:
  `date_seconds_infinite`, `date_seconds_infinite_converted`.
- `.formatted`: a formatter with an empty pattern, and a formatter changed after the
  assignment: `date_formatted_empty_pattern`, `date_formatted_formatter_changed_later`.
- `.custom`: the coding path of the encoder the function gets, whether the key strategy applies
  to keys the function writes, and whether the date strategy applies again to a date the
  function encodes through the encoder it was given: `date_custom_coding_path`,
  `date_custom_key_strategy_inside`, `date_custom_nested_date`. The last one encodes the date
  again in the first call only and counts the calls, as `data_custom_nested_data` does and for
  the same reason (see "Data").

Data
- The form `.deferredToData` gives: `data_deferred_basic`.
- Whether a long Base-64 string gets line breaks: `data_base64_long`.
- `.custom`: a function that encodes nothing (the page speaks only of throwing), one that
  throws after it wrote, the coding path of its encoder, and a function that encodes the data
  it was given through the encoder it was given: `data_custom_does_nothing`,
  `data_custom_throws_after_writing`, `data_custom_coding_path`, `data_custom_nested_data`.
  The last one encodes the data again in the first call only and counts the calls: a function
  that did so in every call ended the process in the simulator (oracle run of 2026-11-24), as
  a strategy that also applies to data the function encodes would make it.

## Not probed

A probe that ends the process gets no golden (PROMPT.md §7.2), and a probe must give the same
values on every run (PROMPT.md §7.1), so these stay open; an implementation may do whatever
the documentation permits (PROMPT.md §3):

- Misuse of the encoder a value is handed: a second value written into a single-value
  container, or a container of another kind asked for after one was written to. The pages of
  this area name no outcome, and no oracle run has shown one; it stays open until a probe asks.
- `.formatted` with a formatter whose calendar is a case of `Calendar.Identifier` that neither
  the Gregorian probes nor `date_formatted_calendar_*` name (among them `islamic`,
  `islamicTabular`, `islamicUmmAlQura`, `indian`, `ethiopicAmeteMihret`,
  `ethiopicAmeteAlem`). Nashi hands the identifier to ICU as for the probed ones and traps when
  ICU's date format opens another calendar type ("Implementation on the target"). A probe of
  the shape of `date_formatted_calendar_hebrew` per identifier would settle the text.
- The order of keys without `.sortedKeys`, of a struct or of a dictionary with several keys.
  Oracle observation: the three oracle runs of `encode_struct_key_order_unsorted` did not agree
  and it is quarantined (`conformance/quarantine.txt`), so the order varies per run. Every other
  probe with more than one key sets `.sortedKeys`.
- `.convertToSnakeCase` under another locale: [keySnake] says the system locale is used, which a
  probe cannot change.
- `.formatted` with a formatter that has no explicit locale, calendar, and time zone: the
  result would depend on defaults (PROMPT.md §7.1). Every such probe sets `en_US_POSIX`, the
  Gregorian calendar, and a fixed offset from GMT.
- One encoder used from several threads at once, which `Sendable` permits.
- Whether `JSONEncoder` can be subclassed: [E] shows `class` and says nothing about `open`.
- `CGFloat` beyond encoding an infinite value: its decoding, `description`, mirror, hash, type
  names and arithmetic are the area `Foundation/CGFloat` (`docs/spec/Foundation/CGFloat.md`),
  whose public probes ask the oracle about each, among them `decode_fraction` (`[1.5]` into
  `[CGFloat]`), `description_one`, `description_tenth`, `mirror_subject_type`,
  `hash_equal_to_double`, `type_aliases`, and `type_reflecting_name`.
- The conformances to `TopLevelEncoder` and `NetworkEncoder` (see "Scope").

## Probes

416 probes: 333 public and 83 holdout (20.0%).

| Group | Public | Holdout | What |
|---|---|---|---|
| `compile_*` | 36 | 0 | one per `api-docs` entry or shared, see below |
| `init_*` | 5 | 1 | defaults, reference semantics |
| `encode_*` | 80 | 27 | shapes, numbers, strings, errors, the encoder a value is handed, reuse |
| `configuration_*` | 10 | 3 | both `encode(_:configuration:)` overloads |
| `formatting_*` | 28 | 11 | the three options on the output, the property |
| `options_*` | 14 | 4 | `OutputFormatting` as an option set |
| `key_*` | 46 | 9 | the three key strategies, the property |
| `userinfo_*` | 12 | 3 | `userInfo` |
| `date_*` | 48 | 12 | the six date strategies, the property |
| `data_*` | 27 | 8 | the three data strategies, the property |
| `float_*` | 27 | 5 | the two float strategies, the property |

- Every `api-docs` entry has a compile probe (PROMPT.md §7.5 item 2), named under
  `compileProbe`; all 36 are public since `api-docs` names them. A compile probe binds the
  member to a function type, a key path, or a local generic function of the documented type and
  records one value, because a probe that records nothing stops the run. The class and its
  `Sendable` conformance share `compile_type_JSONEncoder`; `OutputFormatting` and its six
  conformances share `compile_type_OutputFormatting`; each enumeration and its `Sendable`
  conformance share `compile_type_<Enum>`. `compile_OutputFormatting_rawValue` records that
  the key path to `rawValue` is not writable, which is how a probe tells `let` from `var`.
- What the compile probes cannot show: `@preconcurrency` on `userInfo` and on the three
  `custom` cases, and that `init()` of `OutputFormatting` is the requirement of `SetAlgebra`
  and not a declaration of the struct's own. Those rest on the cited pages alone.
- Every member with behavior has at least three behavior probes: a normal case, a boundary
  (an empty container, an empty string or key, a top-level value, a limit of the number type,
  an exceptional number), and an interaction with another member (a strategy together with an
  output option, a key strategy inside a custom date closure, the user info inside a closure,
  a float strategy under `encode(_:configuration:)`). The cases without a payload are covered
  through the property that takes them.
- Most probes record three values through one helper: `json`, the output as text or null;
  `error`, one of `none`, `invalidValue`, `own` (the error the probe's own type or closure
  threw), `other`; and `path`, the string values of the coding path of an `invalidValue`.
- Strategies are read back by matching the case in a `switch`, since the enumerations are not
  `Equatable`.
- Key names that a struct could not have (empty, with spaces, with underscores at the end) are
  encoded by a type that writes the given names through a keyed container with the index of
  each name as its value, so that the value tells which name became which key under
  `.sortedKeys`.
- Closures of the `custom` cases are `@Sendable`; a probe that counts their calls uses a class
  with a lock.
- The holdout holds about every fifth behavior probe of each group. Each holdout probe repeats
  a behavior that a public probe of the same group records, with other inputs
  (`nashi-probe-author.md` R60).
- No probe depends on the clock, the default locale, the default time zone, the network, or
  the file system. Dates are built from fixed intervals.

## Linux, before the oracle

`tools/conform --no-write --holdout --filter Foundation/JSONEncoder` built and ran the probes on
Linux against the toolchain's Foundation on 2026-11-24, to see that the sources compile and
end. That run was no judgment (it came before the goldens). What does not build or end on Linux
is left as it is for the oracle to settle (PROMPT.md §7.6), with the exception noted
below, and is listed here:

- First run, all 413 probes: 407 built and ran to their end, five did not build, one ended the
  process.
- Two probes do not build on Linux because the toolchain's Foundation has no enumeration case
  `formatted` to match in a pattern: `date_set_and_read_back` and `date_read_back_formatter`.
  They are left as they are.
- `data_custom_nested_data` ended the process on Linux (signal 11) while the closure encoded
  the data it was given through the encoder it was given. It ended the process in the
  simulator too, which §7.2 counts as an error of the probe. The probe was corrected, not
  discarded: its closure now encodes the data again in its first call only, so the calls end
  and the golden still settles the item.
- Three build errors were mistakes of the probes themselves and were corrected: a holdout
  probe of pretty-printed nested arrays had an array literal of mixed depth, and
  `init_default_strategies` and `init_independent_instances` used the helper that matches all
  six date cases, although they only ask whether the strategy is `.deferredToDate`; they now
  match that one case. The Linux build error is what showed this, so these two probes were
  changed after a Linux build; what they observe on iOS is unchanged, and their goldens come
  from the oracle run of the changed sources.
- After the review, four probes were corrected (`key_custom_coding_path`,
  `key_custom_path_after_renamed_parent`, `date_custom_nested_date`, and the header of
  `float_convert_escaped_strings`) and three `float_convert_escaped_strings_*` probes were
  added. A run of the area on Linux was started for them and stopped at its time limit of 25
  minutes while it still shared the build daemon with the runs of other areas, so no Linux
  result of the seven exists. The builds it did make reported no error in the four corrected
  sources; the three new ones were not yet among the sources those builds compiled.
- `encode_struct_key_order_unsorted` gave the members in neither declaration nor alphabetical
  order on Linux; on the oracle it was not stable either (see "Not probed").

## On the target

For the implementer of the unit that lists the area. Nothing here is an observation of the
oracle; the oracle's answers are the goldens the sections above cite.

- The class, the option set and the four enumerations are on the target already: Nashi's
  `Foundation` exports the modules of swift-foundation (ADR-0041, `docs/known-gaps.md`,
  "Foundation on the target"), and `JSONEncoder` is declared in
  `ThirdParty/swift-foundation/Sources/FoundationEssentials/JSON/JSONEncoder.swift`, Apple's
  official OSS at the release `ThirdParty/swift-foundation/VERSION` names. No declaration of
  the 47 entries is written a second time under `Sources/Foundation/`.
- T1. What that source lacks is the case `formatted(_:)` of `DateEncodingStrategy` [dateE]. The
  source declares the case, and the branch that writes the result of the formatter's
  `string(from:)` as a JSON string, only under a build condition that holds for Apple's
  framework build and not for the target's, because the payload type `DateFormatter` is not
  part of swift-foundation. A case can be declared only inside its enumeration, so it cannot be
  added from `Sources/Foundation/`; this unit writes no declaration of it. The implementer
  chooses how the enumeration comes to name the class (R62, an ADR if `ThirdParty/` changes,
  with the change recorded in `ThirdParty/swift-foundation/README.md`). What the choice must
  give, each point held by a public probe:
  - `formatted` is a case with one payload of the type `DateFormatter`, not a static function
    that returns another case: `date_set_and_read_back` and `date_read_back_formatter` match it
    in a pattern, and those two are the probes of the area that do not build against the
    toolchain's Foundation (`docs/known-gaps.md`, 2026-11-25, "JSONEncoder 2");
  - the payload read back is the object that was assigned (`date_read_back_formatter` compares
    with `===`), so the strategy holds the formatter and no copy of its settings; the golden of
    `date_formatted_formatter_changed_later` decides whether a change made to the formatter
    after the assignment shows in the output;
  - the function type of the case is `(DateFormatter) -> JSONEncoder.DateEncodingStrategy`
    (`compile_DateEncodingStrategy_formatted`), and the enumeration stays `Sendable` with the
    class as a payload (`compile_type_DateEncodingStrategy`).
- T2. `DateFormatter` is not on the target (`docs/known-gaps.md`, "Foundation on the target":
  the `Formatter` classes are not in swift-foundation). Twenty-two public probes of this area
  name it: `compile_DateEncodingStrategy_formatted`, `date_set_and_read_back`,
  `date_read_back_formatter`, `date_formatted_basic`, `date_formatted_milliseconds`, `date_formatted_fraction_rounds` (whether a fraction beyond the pattern's digits is rounded or cut),
  `date_formatted_slashes`, `date_formatted_time_zone`, `date_formatted_empty_pattern`,
  `date_formatted_formatter_changed_later`, the three of the fraction ties
  (`date_formatted_fraction_tie_after_1970`, `date_formatted_fraction_tie_before_1970`,
  `date_formatted_fraction_negative_rounds`) and the nine `date_formatted_calendar_*`. They use
  `DateFormatter()`, the setters of `locale` (always `en_US_POSIX`), `calendar` (Gregorian, or
  in `date_formatted_calendar_*` the identifier the name gives), `timeZone` (a fixed offset
  from GMT) and `dateFormat`, and through the strategy `string(from:)`. The class and those
  members are declared by this unit ("Declarations"); what each does is specified in
  `docs/spec/Foundation/DateFormatter.md` and judged in full by the area
  `Foundation/DateFormatter`, which is not listed for the target. For this area the members
  need to answer only for the patterns, offsets, calendars and dates these probes and the holdout
  probes of the same group give, and whatever they are not made to answer stays a trap of
  `nashiUnimplemented`, never a made-up string (PROMPT.md §2.3 item 2).
- T3. The other 322 public probes, all but the twenty-two of T2 and the one of T5, name only types
  swift-foundation holds (`Data`, `Date`, `Decimal`, `URL`, `UUID`, `Locale`, `Calendar`,
  `TimeZone`) and the standard library. Whether
  each passes on the target is what the area's gate prints; this memo predicts none of it. The
  differences of the target's build from the toolchain's that could reach this area are those
  `docs/known-gaps.md` lists under "Foundation on the target" (the branches the sources take
  where they ask for iOS; a type of swift-foundation described with its module's name).
- T5. `float_cgfloat_infinity` names `CGFloat` (`[CGFloat.infinity]` encoded under
  `convertToString`), the public probe that settles the "Unspecified" item on `CGFloat`
  (R59). swift-foundation does not declare `CGFloat`; Nashi's `Foundation` does since this
  unit ("Implementation on the target"). Its golden records `["+inf"]` with no error: the
  strategy is applied to an infinite `CGFloat` as to a `Double`.
- T4. The order of unsorted keys stays undecided (see "Not probed"; `docs/known-gaps.md`,
  2026-11-24): no probe observes it and the target may give any order.

## Declarations

`Sources/Foundation/ValueTypes/Essentials/DateFormatter.swift`, written 2026-12-07 with every
body `nashiUnimplemented("<Type.member>")`; implemented since ("Implementation on the target"). Each public name has its entry in
`api-docs/Foundation.json` under the area `Foundation/DateFormatter`, from the pages
`docs/spec/Foundation/DateFormatter.md` cites
(https://developer.apple.com/documentation/foundation/formatter,
https://developer.apple.com/documentation/foundation/dateformatter and below it `dateformat`,
`locale`, `calendar`, `timezone`, `string(from:)`).

- `Formatter`: since 2026-12-08 the one class of `Foundation/ISO8601DateFormatter` (a subclass
  of `NSObject` with the Objective-C name `NSFormatter`, `init()`, `init?(coder:)`,
  `encode(with:)`, `copy(with:)`), moved to
  `Sources/Foundation/ValueTypes/Essentials/Formatter.swift` beneath `DateFormatter`; Foundation
  states its conformance to `NSCopying` (`Sources/Foundation/Formatter/Formatter.swift`), and
  `NSCoding`, `NSSecureCoding` and `NSCoder` moved with it
  (`Sources/Foundation/ValueTypes/Essentials/NSCoding.swift`).
- `DateFormatter`: a subclass of `Formatter` with the Objective-C name `NSDateFormatter`;
  `init()`, the initializer it inherits from the root class and the only way the probes make
  one; the properties `dateFormat`, `locale`, `calendar` and `timeZone`, each an implicitly
  unwrapped optional that can be read and set, as their entries declare them; and
  `string(from:)`.
- Not declared: every other member of the two classes, and the case `formatted(_:)` (T1).

## Implementation on the target (2026-12-08)

- T1 is settled by compiling Nashi's `Formatter` and `DateFormatter`
  (`Sources/Foundation/ValueTypes/Essentials/`) into FoundationEssentials,
  where the enumeration is declared, and by enabling the upstream case and its branch under the
  build flag `NASHI_DATE_FORMATTER` (`ThirdParty/swift-foundation/README.md`, `json-date-formatter`;
  ADR-0091, ADR-0092).
  FoundationEssentials is now built after the module ObjectiveC, which it imports for `NSObject`.
  The case of `JSONDecoder.DateDecodingStrategy` is compiled under the same flag.
- `string(from:)` hands the pattern, the locale with the calendar's identifier as ICU's keyword
  `calendar`, the time zone's identifier, and the calendar's first weekday and minimum days in
  the first week to ICU's date format (UTS #35 [DFG]); a change made to the formatter after the
  assignment shows in the output, as `date_formatted_formatter_changed_later` records ("01").
  When ICU refuses the settings the call is a trap, and so is a calendar whose identifier ICU's
  date format does not hold: ICU then opens its default calendar without an error, so
  `string(from:)` compares the opened calendar's type (`ucal_getType`) with the identifier asked
  for and traps when they differ.
- Calendars other than Gregorian: the goldens (iOS simulator) of `date_formatted_calendar_*`,
  1_000_000_000 s since 1970 under `G y-MM-dd`, `en_US_POSIX`, GMT, record `BE 2544-09-09`
  (buddhist), `Heisei 13-09-09` (japanese), `Minguo 90-09-09` (republicOfChina),
  `AD 2001-09-09` (iso8601), `AH 1422-06-20` (islamicCivil), `AM 5761-12-21` (hebrew),
  `78 18-07-22` (chinese), `AP 1380-06-18` (persian) and `ERA1 1717-13-04` (coptic). The
  target's ICU opens each of the nine calendars and writes the same text, so none of them traps
  there (`make conform FILTER=Foundation/JSONEncoder` printed 345/345 PASS on 2026-12-08).
- A fraction of a second beyond what the pattern shows is rounded, not cut: the golden of
  `date_formatted_fraction_rounds` (iOS simulator) records `["02.000"]` for 1.9996 s and
  `["02.568"]` for 2.5678 s under `ss.SSS`, and `["03.12"]` for 3.1234 s under `ss.SS`. ICU
  floors the instant to the millisecond, so `string(from:)` adds half a millisecond before ICU
  formats it: the instant goes to the nearest millisecond, a tie toward +infinity (not away from
  zero), as the source and the golden named below for -1.0625 s decide. A pattern of fewer than three `S` rounds to its own
  digits: the public golden of Foundation/DateFormatter/string_from_fraction_rounding_per_width
  records `05.5|05.56|05.568`. The ties and the dates before 1970 are probed in
  `date_formatted_fraction_tie_after_1970` (1.0625 s, 1.9995 s), `date_formatted_fraction_tie_before_1970`
  (-1.0625 s, -1.9995 s) and `date_formatted_fraction_negative_rounds` (-1.9996 s, -1.2344 s), all under
  `yyyy-MM-dd HH:mm:ss.SSS`. Their goldens (iOS simulator) record `00:00:01.063` and
  `00:00:02.000` after 1970, `23:59:58.938` for -1.0625 s and `23:59:58.000` for -1.9995 s
  before it, and `23:59:58.000` and `23:59:58.766` for -1.9996 s and -1.2344 s. These match the
  arithmetic of `CFDateFormatterCreateStringWithAbsoluteTime` in Apple's official OSS
  (swift-corelibs-foundation, `CFDateFormatter.c`): the 1970 offset is added to the interval
  since the reference date in seconds, the sum is scaled to milliseconds, half a millisecond is
  added, and ICU floors the result. Nashi's `string(from:)` does the same. A tie therefore goes
  up at 1.0625 s and -1.0625 s, whose doubles are exact. At -1.9995 s the rounding of the double
  in seconds puts the instant just below the tie, so it becomes -2.000 s. Adding the offset in
  milliseconds instead gives 58.001 there, which the golden contradicts.
- `DateFormatter` declares no initializer of its own; it inherits `init()` and the required
  `init(coder:)` from `Formatter`.
- The classes carry Apple's Objective-C names, `NSFormatter` and `NSDateFormatter`: the compiler
  takes an explicit `@objc` in a module that does not import Foundation under the frontend option
  `-disable-objc-attr-requires-foundation-module`, which build-frameworks gives FoundationEssentials.
- Not probed in this area: the getters before an assignment and after assigning `nil`. They give
  the documented defaults (the user's locale, the system's time zone [loc], [tz]) and the
  locale's calendar; `Foundation/DateFormatter` holds the probes that settle them.
- T5 is settled by `ThirdParty/swift-corelibs-foundation/Sources/CoreGraphics/CGFloat.swift`: a structure over its native
  `Double` (the native type of 64-bit architectures, the page's `NativeType`,
  https://developer.apple.com/documentation/corefoundation/cgfloat-swift.struct), with the page's
  `native`, `NativeType`, `init()`, `init(_:)` from a `CGFloat`, `init(bitPattern:)`,
  `bitPattern`, and the conformances the page lists that belong to the standard library, every
  requirement answered by the native value. It encodes and decodes its native value through a
  single-value container, as swift-corelibs-foundation's `Sources/Foundation/CGFloat.swift`
  (Apple's official OSS) does; that this reaches the float strategy is what the golden of
  `float_cgfloat_infinity` shows (`["+inf"]`, error `none`). Its entries are in
  `api-docs/CoreGraphics.json` under the area `CoreGraphics/CGFloat`, whose memo
  (`docs/spec/Foundation/CGFloat.md`) and probes cover the rest of the type.
- Not declared: the initializers from `NSNumber` and the conformances of other
  frameworks the page lists (`Animatable`, `VectorArithmetic`, `CVAttachmentValueRepresentable`).
- FoundationInternationalization is compiled with the frameworks' `include` and `lib`
  directories too, since the module FoundationEssentials it imports now imports ObjectiveC.
- The area is listed in `conformance/TARGET_AREAS.txt`. `tools/conform --no-write --filter
  Foundation/JSONEncoder` against the target build of this tree printed `public 332/332 PASS`.
