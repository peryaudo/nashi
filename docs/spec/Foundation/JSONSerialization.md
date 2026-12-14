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

## Unspecified: confirm with a probe

Each point names the inputs and the alternatives a probe must tell apart. Class questions are
answered by membership in public classes (`is NSMutableArray`, `is NSMutableString`,
`NSNumber.objCType`, identity with `NSNumber(value: true)`), never by private class names.

### Option values

- U1. The `rawValue` of each of the ten option constants, and of `allowFragments` compared with
  `ReadingOptions.fragmentsAllowed` (equal or not). Distinct powers of two or not.
- U2. Whether unknown bits in `init(rawValue:)` (for example 1 << 20) are ignored, make the call
  throw, or end the process, for reading `[1]` and for writing `[1]`.

### Reading: returned classes

- U3. With empty options, for `[]`, `{}`, `["a"]`, `{"a":1}`: whether the returned container
  `is NSMutableArray` / `is NSMutableDictionary`, and whether a nested container inside is.
- U4. With `mutableContainers`: the same questions; whether appending to the returned array
  through `NSMutableArray` works (only when the first answer is true).
- U5. With empty options and with `mutableLeaves`: whether a string value (in an array and as a
  dictionary value) `is NSMutableString`; whether dictionary keys are.
- U6. Numbers: for `1`, `-1`, `0`, `1.5`, `1e2`, `-0`, `9223372036854775807`,
  `9223372036854775808`, `18446744073709551615`, `18446744073709551616`,
  `1.7976931348623157e309`, `0.1`: the `objCType`, whether the object `is NSDecimalNumber`, its
  `doubleValue`, `int64Value`, `uint64Value` and `stringValue`. Whether an out-of-range number
  throws.
- U7. `true` and `false`: whether the result is identical to `NSNumber(value: true/false)`, its
  `objCType`, and whether `is Bool` casts succeed for `1` versus `true`.
- U8. `null`: whether it is `NSNull()` (identity with `NSNull()`).

### Reading: syntax and errors

The text of `NSDebugDescription` is one datum per kind of failure and no rule generates it: the
domain must be recorded whole, one probe per kind of malformation the reader distinguishes
(at least: empty input, end of input inside an array, a dictionary and a string, a missing
colon, a missing comma, a non-string key, an unknown literal such as `nul`/`tru`, an invalid
number such as `01` or `1.` or `-`, an invalid escape, an invalid `\u` escape, a lone surrogate,
a raw control character in a string, garbage after the value, invalid UTF-8, a top-level
scalar, a nesting too deep), recording domain, code, the full `userInfo` and the index.

- U9. Whether a trailing comma inside a dictionary (`{"a":1,}`) is accepted like the array case
  of R1; whether `[,]`, `[1,,2]` and `{,}` are.
- U10. White space: whether leading/trailing spaces, tabs, CR, LF around `[1]` are accepted;
  whether other characters (NBSP U+00A0, form feed) are.
- U11. Duplicate keys `{"a":1,"a":2}`: accepted or not; which value the result holds.
- U12. String escapes: the value read for `"\/"`, `"é"`, `"😀"`, a lone
  `"\ud800"` (accepted, replaced, or error), `"\u0000"` (kept as U+0000 or rejected), and a raw
  tab inside a string (accepted or error).
- U13. Nesting depth: the smallest depth of `[` that fails, between 1 and 10000 by bisection
  (bounded input through `harness/limited`), and its error.
- U14. Encodings (D3): `[1]` in UTF-16LE, UTF-16BE, UTF-32LE, UTF-32BE, each with and without
  BOM, and UTF-8 with BOM: read or error; invalid UTF-8 bytes inside a string: error or
  replacement.
- U15. `fragmentsAllowed` reading: for `1`, `"a"`, `null`, `true`, ` 1 ` and `1 2`: the result or
  the error; `allowFragments` behaves the same or not.
- U16. `json5Allowed`: for each feature of D9 one input (`['a']`, `{a:1}`, `[0x1F]`, `[.5]`,
  `[5.]`, `[+1]`, `[Infinity]`, `[-Infinity]`, `[NaN]`, `[1 // c\n]`, `[/* c */1]`, a string
  with an escaped line break), the value read; whether those inputs fail without the option
  (expected per D9, with which error).
- U17. `topLevelDictionaryAssumed`: `a:1` and `"a":1` with and without `json5Allowed`; `{"a":1}`;
  the unmatched forms `{"a":1` and `"a":1}` (D10 says rejected: confirm the error); an empty
  input; `[1]` (array at top level with the option).

### Reading from a stream

- U18. `InputStream(data:)` holding `[1]`, opened: the result equals the data form. Not opened:
  throws (which error), returns, or ends the process.
- U19. A stream holding `[1] [2]` or `[1]` followed by garbage: the error or the result, and how
  many bytes remain readable afterwards (`hasBytesAvailable`).
- U20. A stream holding malformed text: whether domain, code and `userInfo` match the data form.

### Writing

- U21. Strings: the bytes written inside `[...]` for `/`, `"`, `\`, U+0000…U+001F (each, the
  domain is small and must be recorded whole: `\n`, `\t`, `\b`, `\f`, `\r` short forms or
  `\u00XX`, and the case of the hex digits), U+007F, U+2028, `é`, an emoji (raw UTF-8 or `\u`
  escape), and an unpaired surrogate in an `NSString`.
- U22. Numbers: the text of `NSNumber(value: true)`, `false`, `Int8/16/32/64` min and max,
  `UInt64.max`, `Double(0.1)`, `Float(0.1)`, `Double(1.0)`, `-0.0`, `1e20`, `1e21`, `1e-7`,
  `Double.greatestFiniteMagnitude`, `Double.leastNonzeroMagnitude`, `NSDecimalNumber(string:
  "12.340")`, and `NSNumber(value: 1)` versus `true` (written `1` or `true`).
- U23. `prettyPrinted`: the full text for `[]`, `{}`, `[1,2]`, `{"a":1}`, `{"a":[1,{"b":2}]}`:
  indent unit (two spaces, four, tab), the separator (`": "`, `" : "`), whether empty
  containers stay on one line, whether the output ends with a newline.
- U24. `sortedKeys`: the order for keys `b`, `a`, `B`, `10`, `9`, `é`, `e`, `ä`, `_`, `aa`, `a b`
  (code point order, UTF-16 order, case-insensitive, numeric, or locale order), at the top level
  and nested; combined with `prettyPrinted`.
- U25. `fragmentsAllowed` writing: the text for top-level `"a"`, `1`, `true`, `NSNull()`;
  without the option, whether these throw an error (which) or end the process (D5).
- U26. `withoutEscapingSlashes`: `["a/b"]` with and without the option.
- U27. Swift values: whether `[String: Any]`, `[Any]`, `String`, `Int`, `Double`, `Bool`, an
  `Optional` holding nil inside `[Any?]`, and `[Int: Any]` (non-string keys) are written or
  rejected; the text for those written.

### Invalid objects

- U28. For each invalid case — top-level scalar without the option, `Double.nan`,
  `Double.infinity` inside an array, an `NSNumber` key, an `NSDate`, an `NSData`, a custom
  `NSObject` — whether
  `data(withJSONObject:)` throws a Swift error (domain, code, `userInfo`) or the process ends
  (D5 says an exception). Where the process ends, record only that it ended, its precondition,
  and the neighbouring valid inputs that bound it.
- U29. `isValidJSONObject(_:)` for: `NSArray()`, `NSDictionary()`, `"a"`, `1`, `NSNull()`,
  `[Double.nan]`, `[Double.infinity]`, `[1: 1] as NSDictionary`, `[NSDate()]`, `[NSData()]`,
  `[NSObject()]`, Swift `[String: Any]` with valid values, and `[[1]]` nested.

### Writing to a stream

- U30. `writeJSONObject` to an opened `OutputStream(toMemory:)`: the return value equals the byte
  count and the bytes (read through `property(forKey: .dataWrittenToMemoryStreamKey)`) equal
  those of `data(withJSONObject:)` for the same object and options, for empty options and for
  `prettyPrinted`.
- U31. To a stream that was never opened: return value (0 or other), the error pointer's domain
  and code (D6 names the property-list write-invalid code), or the process ends.
- U32. An invalid object (as in U28): return 0 with an error, or the process ends.

## Prior coverage

The NSSet Z8 write probe records `[null]` with empty options. To settle scalar
formatting in arrays, record the UTF-8 output for strings containing a slash,
quotes, backslashes and control characters, both booleans, signed and unsigned
integer bounds, and numbers boxed from `Float(0.1)`, `Double(0.1)` and
`Double(1.0)`. The dictionary member probes record some small integer spellings
in dictionaries.

## What is observed

The compile goldens show that the recorded declarations build against the simulator's
SDK. The public `r` and `w` goldens record the read errors and dictionary writes
described above. The round trip of JSON null is recorded by Z8 of `Foundation/NSSet`.
Every behavior a holdout probe of this area observes also has a public probe.

## Implementation coverage

The SortDescriptor coding fixture uses the default-options data entry points to
read and write a dictionary with a nested dictionary and scalar values
(`Foundation/SortDescriptor/decode_reject_descriptor`). The same collection
conversion supports arrays and Foundation nulls, as needed by NSSet Z8.
The implementation delegates parsing and scalar encoding to the Codable JSON
machinery. It emits dictionary entries in Foundation enumeration order.
`w3_top_level_order` records that the output matches `allKeys` in its example,
`w3_reversed_insertion` records a change of output order with reversed insertion,
and `w4_order_in_array` records that the nested example matches both `allKeys`
and the top-level order. The target passes `w2_members`, which compares members
and output length independently of order. The target fails the exact key order
and the comparison against `allKeys` in `w3_top_level_order` and
`w4_order_in_array`. This partial coverage supports the SortDescriptor fixture,
which reads the dictionary members without relying on their order. Read
diagnostics and invalid-object writes remain unimplemented. To settle invalid-write diagnostics,
try a non-string dictionary key, a nonfinite number, a scalar root with empty
options, and nested arrays on either side of the supported depth limit.

## Not probed

The U21 write case for an unpaired surrogate in an `NSString` has no stable recording.
The iOS oracle result `001797237557518-f200aba7` reported disagreement across three runs.
D2 (thread safety) has no probe because a single deterministic record cannot decide a race.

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
of the double to retain overflow and signed-zero distinctions. The stream probes use fixed
in-memory bytes. They compare both reading overloads and compare stream output with data output.

The holdout set repeats public behaviors with different inputs. For reading it covers malformed
syntax, whitespace, trailing commas, duplicate keys, selected encodings, fragments, JSON5,
assumed dictionaries, container classes, number representations, null identity, and stream
reading. For writing it covers escaping, number formatting, pretty printing, sorted keys,
fragments, unknown flags, Swift values, validity checks, and memory stream output. The probe
sources are under conformance/holdout/.
