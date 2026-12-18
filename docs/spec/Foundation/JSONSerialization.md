<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/JSONSerialization

The class `JSONSerialization`: reading JSON from data or from a stream, writing JSON to data or to
a stream, the check `isValidJSONObject(_:)`, and the option sets `ReadingOptions` and
`WritingOptions`. The first two calls were recorded earlier for `Foundation/NSSet` (its probes
`z8_json_null` and `z8_json_write_null`); this memo covers the whole class.

## Sources

All fetched 2026-12-14 as the page data the documentation site renders (the 2026-12-13 fetch of
[JS] is the same page).

- [JS] <https://developer.apple.com/documentation/foundation/jsonserialization>
- [RD] <https://developer.apple.com/documentation/foundation/jsonserialization/jsonobject(with:options:)-8demi> (from `Data`)
- [RS] <https://developer.apple.com/documentation/foundation/jsonserialization/jsonobject(with:options:)-3afap> (from `InputStream`)
- [WD] <https://developer.apple.com/documentation/foundation/jsonserialization/data(withjsonobject:options:)>
- [WS] <https://developer.apple.com/documentation/foundation/jsonserialization/writejsonobject(_:to:options:error:)>
- [V] <https://developer.apple.com/documentation/foundation/jsonserialization/isvalidjsonobject(_:)>
- [RO] <https://developer.apple.com/documentation/foundation/jsonserialization/readingoptions> and its
  member pages `mutablecontainers`, `mutableleaves`, `fragmentsallowed`, `allowfragments`,
  `json5allowed` [J5], `topleveldictionaryassumed` [TL] under that path.
- [WO] <https://developer.apple.com/documentation/foundation/jsonserialization/writingoptions> and its
  member pages `prettyprinted`, `sortedkeys`, `fragmentsallowed`, `withoutescapingslashes` under
  that path.

Declarations, availability and deprecation of every member are in `api-docs/Foundation.json`,
taken from the page named by each entry's `url`.

## Recorded in api-docs

- The class, with `membersTranscribed` true: both `jsonObject(with:options:)` (data and stream),
  `data(withJSONObject:options:)`, `writeJSONObject(_:to:options:error:)`, `isValidJSONObject(_:)`.
- `ReadingOptions` (`OptionSet`, `init(rawValue:)`, `rawValue`) with the constants
  `mutableContainers`, `mutableLeaves`, `fragmentsAllowed`, `allowFragments`, `json5Allowed`
  and `topLevelDictionaryAssumed`; `membersTranscribed` true.
- `WritingOptions` (same conformance members) with `prettyPrinted`, `sortedKeys`,
  `fragmentsAllowed` and `withoutEscapingSlashes`; `membersTranscribed` true.
- Availability: everything from iOS 5 except `sortedKeys` (iOS 11), `withoutEscapingSlashes`
  (iOS 13), `json5Allowed` and `topLevelDictionaryAssumed` (iOS 15). `allowFragments` is marked
  deprecated on every platform at version 27.3, with `fragmentsAllowed` named as its
  replacement [RO].

## Documented behavior

In own words:

- D1 [JS]. The class converts JSON to Foundation objects and back. An object can be written only
  if its top level is an array or dictionary (unless the writing option `fragmentsAllowed` is
  set), every object in it is a string, number, array, dictionary or `NSNull`, every dictionary
  key is a string, and no number is NaN or infinite. The page warns that further rules may
  exist; `isValidJSONObject(_:)` or a conversion attempt is the authority.
- D2 [JS]. The class is thread safe from iOS 7.
- D3 [RD], [RS]. Input may be UTF-8, UTF-16 in either byte order or UTF-32 in either byte order,
  with or without a byte order mark; UTF-8 is the fastest. A failure is reported by a thrown
  error. [RD] also says the result is nil on error (the Objective-C form); in Swift the call
  throws instead.
- D4 [RS]. The stream must already be open and configured.
- D5 [WD]. The produced data is UTF-8. An object that cannot be written raises an exception
  (a programming error, not a thrown error), so callers should check `isValidJSONObject(_:)`
  first. Without `prettyPrinted` the output is as compact as possible; with it, white space and
  indentation are added.
- D6 [WS]. Writes to an open stream and returns the number of bytes written, 0 on error; the
  error pointer then receives an error whose code is the property-list write-invalid code.
- D7 [V]. Returns whether the object can be converted to JSON. The call takes no options.
- D8 [RO]. `mutableContainers`: arrays and dictionaries returned are mutable. `mutableLeaves`:
  leaf strings are mutable. `fragmentsAllowed` (and the deprecated `allowFragments`): a top
  level that is neither array nor dictionary is accepted.
- D9 [J5]. `json5Allowed` accepts JSON5: single- or double-quoted strings, strings spanning
  lines, `//` and `/* */` comments, hexadecimal numbers, leading or trailing decimal point,
  an explicit plus sign, and positive/negative infinity and NaN.
- D10 [TL]. `topLevelDictionaryAssumed` (an extension beyond JSON5) treats the top level as a
  dictionary even without enclosing braces; braces, when present, must match, so both the
  braced and unbraced forms are accepted but a lone opening or closing brace is not.
  `AttributedString` Markdown uses it together with `json5Allowed`.
- D11 [WO]. `prettyPrinted`: readable white space and indentation. `sortedKeys`: keys in
  lexicographic order. `fragmentsAllowed`: a top level that is neither array nor dictionary is
  written. `withoutEscapingSlashes`: `/` is not preceded by a backslash (so without it, slashes
  are escaped).

## What is observed (oracle answers)

Each item cites the public golden under `conformance/goldens/Foundation/JSONSerialization/`.

- R1. With empty options, empty data (`r1_empty_data`), `[1,` style unterminated arrays
  (`r1_unterminated_array`) and an array followed by other text (`r1_trailing_text`) throw an
  error of domain `NSCocoaErrorDomain`, code 3840. The array `[1,]` with a comma before its end
  is read without error and gives an `NSArray` (`r1_trailing_comma`).
- R2. A top-level number, string or `null` with empty options throws domain
  `NSCocoaErrorDomain`, code 3840 (`r2_scalar_number`, `r2_scalar_string`, `r2_scalar_null`).
- R3. Those errors' `userInfo` holds exactly two keys, `NSDebugDescription` and
  `NSJSONSerializationErrorIndex`. For `[null,` the description reports an unexpected end of
  file at line 1, column 5, and the index is 5 (`r3_malformed_user_info`). For a top-level
  scalar the description says the text did not start with an array or object and the fragments
  option was not set, at line 1, column 0, index 0 (`r3_scalar_user_info`). The exact strings
  are in those goldens.
- W1. Empty options write an empty `NSMutableDictionary` as `{}` (`w1_empty_dictionary`) and one
  key `a` with the number 0 as `{"a":0}` (`w1_one_key`): no white space.
- W2. Six keys with small integer values are written as `"key":value` members separated by
  commas, no white space, 62 bytes in all (`w2_members`).
- W3. The written order of an `NSMutableDictionary`'s keys is neither insertion nor sorted order
  but equals the order of its `allKeys`; two dictionaries filled in opposite orders are written
  in different orders (`w3_top_level_order`, `w3_reversed_insertion`).
- W4. A dictionary inside an array is written in the same order as at the top level, again the
  `allKeys` order (`w4_order_in_array`).
- The round trip of JSON `null` inside an array is recorded by Z8 of `Foundation/NSSet`; the
  write gives `[null]`.
- The SortDescriptor coding fixture uses the default data entry points with a nested
  dictionary and scalar members (`Foundation/SortDescriptor/decode_reject_descriptor`).
  The fixture reads those members independently of dictionary order.

## Oracle answers for U1–U32

The names below refer to public goldens in this area.

- U1–U2. The reading bits are 1, 2, 4, 4, 8, and 16 in declaration order.
  The writing bits are 1, 2, 4, and 8. Both overload families ignore unknown
  bits in the recorded cases (`option_bits_ReadingOptions`,
  `option_bits_WritingOptions`, `unknown_read_option`, `unknown_write_option`).
- U3–U5. Empty and nested containers are immutable by default and mutable
  throughout with `mutableContainers`. The returned mutable array accepts an
  append. The simulator contradicts D8 for `mutableLeaves`: the option leaves
  array strings, dictionary keys and dictionary values immutable, including
  strings in a mutable array (`immutable_nested_array`, `immutable_nested_dictionary`,
  `mutable_nested_array`, `mutable_nested_dictionary`, `mutable_array_append`,
  `mutable_leaves_array`, `mutable_leaves_dictionary`, `mutable_container_and_leaves`).
- U6–U8. Signed integers, including negative zero, have type `q`.
  Integers above the signed limit through the unsigned limit have type `Q`.
  The next integer is an NSDecimalNumber. Fractions and exponent notation
  produce doubles, and a finite token that overflows binary64 gives the
  indexed “Number wound up as NaN” error. Booleans share NSNumber's Boolean
  instances and have type `c`. Both true and the number one cast to Bool.
  Null shares NSNull's instance (`number_negative_zero`, `number_int64_max`,
  `number_above_int64`, `number_uint64_max`, `number_above_uint64`,
  `number_decimal`, `number_exponent`, `number_double_overflow`,
  `boolean_classes`, `null_identity`).
- U9–U13. An object also accepts a trailing comma. A leading comma or a
  doubled array comma gives an indexed error. Strict whitespace is space,
  tab, CR and LF. Duplicate names preserve the first value. Strings decode
  escaped slash, Unicode and escaped NUL, and reject a lone high surrogate
  or raw tab. The first depth rejected is 513
  (`object_trailing_comma`, `object_leading_comma`, `array_leading_comma`,
  `array_double_comma`, `nbsp`, `form_feed`, `duplicate_key`,
  `syntax_lone_surrogate`, `syntax_raw_tab`, `nesting_limit`).
  The `syntax_*` goldens record the distinct diagnostic strings and index
  positions. Empty data has no index.
- U14. All recorded UTF encodings read successfully except UTF-32LE with
  a BOM, which contradicts D3 and gives the top-level error at index zero.
  Invalid UTF-8 inside a string gives a conversion error at the opening
  quote (`encoding_utf_32_le_bom`, the other `encoding_*` goldens,
  `invalid_utf8`).
- U15–U17. Fragments accept strings, numbers, booleans and null, and a
  second value is still garbage. The legacy option accepts the same string.
  The `json5_*_enabled` goldens record single-quoted strings, unquoted keys,
  hex, decimal variants, signed numbers, nonfinite numbers, comments,
  and escaped line continuation. The latter retains the newline. The
  `json5_trailing_point_enabled` records an integer value for a whole number
  followed by a decimal point. The corresponding `json5_*_strict` goldens report errors. The `assumed_*`
  goldens record matching braces or no braces, an empty object from empty
  input, errors for unmatched braces or an array, and unquoted names only
  when JSON5 is enabled.
- U18–U20. Reading an open stream gives the same value or indexed parse
  error as data. Extra values or garbage are consumed and reported as
  trailing garbage (`read_stream_open`, `read_stream_malformed`,
  `read_stream_second_value`, `read_stream_garbage`). See the process exit below.
- U21–U22. The writer uses short escapes when available and lowercase
  hexadecimal for the remaining C0 controls. It writes DEL, a line
  separator, an accent and an emoji verbatim. Booleans emit literals.
  Integers emit exact decimal digits, while binary floats use 17 significant
  digits, including the sign of negative zero. Decimal numbers use decimal
  digits (`write_controls`, `write_string_escapes`, `write_bool_vs_one`,
  `write_uint64_limit`, `write_floating_precision`, `write_floating_integer`,
  `write_floating_exponents`, `write_floating_limits`, `write_decimal`).
- U23–U27. Pretty output indents two spaces, separates keys and values with
  spaces around the colon, includes a blank line inside empty containers,
  and has no trailing newline. The sorted key observations distinguish
  numeric collation and lowercase-before-uppercase ordering. Fragments
  emit a single token. Slash escaping is enabled by default. Swift arrays
  and string-key dictionaries write, and optional nil in an array emits
  null (`pretty_empty_array`, `pretty_empty_dictionary`, `pretty_nested`,
  `sorted_top`, `sorted_nested`, `sorted_pretty`, `write_fragment_string`,
  `write_fragment_number`, `write_fragment_true`, `write_fragment_null`,
  `write_slash_default`, `write_slash_unescaped`, `write_swift_array`,
  `write_swift_dictionary`, `write_optional_nil`).
- U28–U29. See the process exits below. The `validity_*` goldens accept
  empty and nested containers and reject scalar roots, non-string keys,
  nonfinite numbers, dates, data and arbitrary objects.
- U30–U32. Open memory stream output matches data bytes for compact,
  pretty, and fragment forms, and reports the byte count
  (`write_stream_open`, `write_stream_pretty`, `write_stream_fragment`).
  See the process exits below for unopened streams and invalid objects.

## Additional oracle observations

- `diagnostic_after_crlf` reports line 2, column 1, byte index 6.
  `diagnostic_after_multibyte` reports line 1, column 6, byte index 6.
- `diagnostic_eof_after_comma_space` and `diagnostic_eof_after_value` report
  unexpected EOF at the position after the input, at byte indices 4 and 2.
  R3 records a different message and the comma's index when the input ends
  immediately after a comma.
- `diagnostic_incomplete_exponent` reports a sign without additional digits.
  `diagnostic_low_surrogate` reports a hex escape with no high character.
  `diagnostic_high_surrogate_non_low_escape` reports an invalid surrogate pair.
  The goldens give the exact descriptions and positions.
- `write_stream_short_buffer` preserves the JSON prefix that fits. It returns
  −1 with Cocoa error 512, and the stream reports POSIX error 12. This
  contradicts D6 for buffer exhaustion.
- `writer_depth_boundary` records false for validity at both 512 and 513
  nested arrays around a number. The probe therefore attempts neither write.
- `write_repaired_utf16` records the replacement character as its three
  UTF-8 bytes in the JSON string.

- `writer_depth_empty_leaf` records true for 511 and 512 nested arrays
  with an empty innermost array and false for 513. `writer_depth_scalar_leaf`
  records true for a number inside 511 arrays. Together with
  `writer_depth_boundary`, these place the validity limit at 512 levels
  including the leaf.
- `write_stream_negative_with_error` and `write_stream_negative_without_error`
  each record one write attempt, a return of −1, and Cocoa error 512.
  `write_stream_zero_with_error` and `write_stream_zero_without_error`
  each record two write attempts when the stream returns zero then −1,
  with the same final return and error. These failures contradict D6.
- U21. `write_embedded_unpaired_utf16` records the original code units
  `[0x0061, 0xD800, 0x0062]` in the NSString and Cocoa error 3852 when
  writing it as an array element. Oracle result `001797237557518-f200aba7`
  reported disagreement across three runs for the discarded lone-surrogate
  probe.

- An open input stream whose first read returns −1 and whose `streamError`
  reports an error causes the parser to throw Cocoa error 3840 with the
  stream error attached as its underlying error. The oracle golden for
  `read_stream_negative_with_error` also records one read attempt and no
  debug description.

- `read_stream_error_after_value` records that a failed read after the bytes
  of a complete array still throws Cocoa error 3840. The underlying error is
  the one supplied by the stream.
- `write_stream_two_zero_writes` records five write calls when the first two
  return zero. Writing `[1]` succeeds with all three bytes, a return of 3,
  and no error.
- `write_key_with_unpaired_utf16` records the original code units
  `[0x0061, 0xD800, 0x0062]` in the stored dictionary key and Cocoa error
  3852 when writing the dictionary.
- `validity_with_unpaired_utf16` records false for an array containing an
  NSString that retains those same code units.

- `write_stream_compact_chunks` records separate writes for the brackets,
  number, comma, and quoted string in the array, totaling 11 bytes.
  `write_stream_pretty_chunks` records additional writes for each line
  break and each two-space indent, totaling 18 bytes. Both succeed without
  an error.
- `write_stream_pretty_deep_chunks` records each indent as one write, with
  two, four, or six spaces at depths one through three. Line breaks are
  separate writes. The call returns 31 bytes and reports no error.
- `write_stream_repeated_zero_writes` records 11 zero-byte writes while
  the stream reports space. The writer accepts no bytes, returns −1, and
  reports Cocoa error 640.
- `write_stream_zero_without_space` records four write calls and a
  successful three-byte result for `[1]` when the first write returns zero
  and the stream stops reporting space. The next call retries that write.
- `validity_key_with_unpaired_utf16` records true for a dictionary whose
  stored key retains `[0x0061, 0xD800, 0x0062]` and whose value is a valid
  JSON number. The writer still throws error 3852 for such a key, as
  recorded in `write_key_with_unpaired_utf16`.

- `write_stream_zero_after_partial_write` records Cocoa error 640 and a
  return of −1 on the eleventh zero-byte write in a single chunk, even
  when the stream accepts one byte between the tenth and eleventh zeros.
  `write_stream_zero_across_chunks` records a successful five-byte write
  with ten zero-byte writes before each of two complete chunks. The
  retry count starts over for each chunk.
- `diagnostic_eof_after_open_bracket_space` records Cocoa error 3840 and
  “Unexpected end of file” at line 1, column 2, byte index 2 for `[ `.
  `diagnostic_eof_after_exponent_marker` records Cocoa error 3840 and
  “Number with exponent followed by EoF” at line 1, column 1, byte
  index 1 for `1e` with fragments allowed.

## Not probed

- D2 thread safety has no probe because a single deterministic record
  cannot decide a race.

## Oracle timeouts

Oracle result `001797619361709-2fca04bb` reports a timeout beyond ten seconds
for both calls to `JSONSerialization.jsonObject(with:options:)` with empty
options and an open custom input stream. Its first positive-length read was
configured to fill the requested buffer with `[1]` followed by spaces and
return the requested length plus one. Subsequent reads were configured to
return zero. One stream
provided `NSError(domain: "ProbeInputStream", code: 42)` as its
`streamError` and the other provided nil. Neither call yielded a value or a
thrown error. A stream used by the parser should report no more bytes than
its requested length. The two timed-out probes were discarded. The existing
`read_stream_open` and `read_stream_negative_with_error` probes observe an
ordinary successful read and a failed read with an underlying error.
For an over-reported read, Nashi throws `NSCocoaErrorDomain` error 3840
before consuming the reported bytes. Its user info contains
`NSUnderlyingErrorKey` when the stream supplies an error and is empty
otherwise. This is the stream-read failure fallback for the item, since
the simulator has not provided a result for the invalid count.

## Ended the process

The iOS oracle result `001797237557518-f200aba7` reports uncaught
`NSInvalidArgumentException` for the following class calls on `JSONSerialization`.
All these calls used empty options.

- `data(withJSONObject:options:)` received top-level `"a"`, `1`, `true`, or
  `NSNull()`. With empty options the top level must be an array or dictionary.
  The probes check validity and write the same scalar with `fragmentsAllowed`.
- `data(withJSONObject:options:)` received an array containing a NaN, positive
  infinity, a reference-date `NSDate`, empty `NSData`, or a custom `NSObject`.
  It also received `[1: 1] as NSDictionary` and `[1: true] as [Int: Any]`.
  Container members must be JSON values, numbers must be finite, and object
  keys must be strings. The probes check validity and replace the invalid member
  or key before writing.
- `jsonObject(with:options:)` received an unopened memory input stream containing
  the UTF-8 bytes of `[1]`. The input stream must already be open. The probe
  records its initial status and reads from the same stream after opening it.
- Oracle result `001797241225161-19d4279b` reports an uncaught
  `NSInvalidArgumentException` when `JSONSerialization.jsonObject(with:options:)`
  used empty options and an open custom `InputStream` whose first read
  returned −1 and whose `streamError` was nil. A stream supplied to this
  parser must provide a non-nil `streamError` when a read fails. The
  `read_stream_negative_without_error` golden records an open stream with
  bytes available, a read result of −1, and no stream error. This control
  reads the stream directly.
  The adjacent public probe passes the same read result with a non-nil
  stream error to the parser.
- `writeJSONObject(_:to:options:error:)` received `[1]` and an unopened memory
  output stream. The output stream must already be open. The probe records its
  initial status and writes to it after opening it.
- `writeJSONObject(_:to:options:error:)` received an open memory stream and
  top-level `"a"`, `[1: 1] as NSDictionary`, or an array containing a NaN,
  positive infinity, a reference-date `NSDate`, empty `NSData`, or `NSObject()`.
  With empty options the top level must be an array or dictionary, container
  members must be JSON values, numbers must be finite, and object keys must be
  strings. The probes check validity and write the wrapped scalar or replace the
  invalid member or key.

## Probe coverage

The public set includes declaration checks and experiments for U1–U32. The preflight and
nearby valid calls above bracket the process exits documented by the initial oracle run.
The depth search caps each input at 10,000 levels, and the string escaping probe covers all 32 C0
control scalars. The number probes preserve integer values and record a string representation
of the double to retain overflow and signed-zero distinctions. The JSON value recorders
use the parsed number encodings observed in U6–U8 to distinguish Boolean literals
from integer values. The stream probes use fixed
in-memory bytes. They compare both reading overloads and compare stream output with data output.

The holdout set repeats public behaviors with different inputs. For reading it covers malformed
syntax, whitespace, trailing commas, duplicate keys, selected encodings, fragments, JSON5,
assumed dictionaries, container classes, number representations, null identity, and stream
reading. For writing it covers escaping, number formatting, pretty printing, sorted keys,
fragments, unknown flags, Swift values, validity checks, and memory stream output. The probe
sources are under conformance/holdout/.
