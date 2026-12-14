<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/JSONSerialization

Partial record of the class `JSONSerialization`, written when `Foundation/NSSet` needed two of
its calls to compile on the target (the probes `z8_json_null` and `z8_json_write_null` of that area). The
backlog item `area Foundation/JSONSerialization` writes the full memo, the rest of the entries
and the behavior probes of this area. Until then this area is not listed in
`conformance/TARGET_AREAS.txt`.

## Sources

- [JS] <https://developer.apple.com/documentation/foundation/jsonserialization>, fetched
  2026-12-13 as the page data the documentation site renders. The declarations and
  availability of the members are those of the pages named by the entries' `url` in
  `api-docs/Foundation.json`.

## Recorded in api-docs

- The class `JSONSerialization` (moved here from `Foundation/TypeIndex`), with
  `membersTranscribed` false.
- `jsonObject(with:options:)` for `Data` and `data(withJSONObject:options:)`.
- The structures `ReadingOptions` and `WritingOptions`, each with its `OptionSet`
  conformance, `init(rawValue:)` and `rawValue`, and with `membersTranscribed` false: none of
  their option constants has an entry.

Not recorded, although [JS] lists them: `jsonObject(with:options:)` for a stream,
`writeJSONObject(_:to:options:error:)`, `isValidJSONObject(_:)` and every option constant of the
two structures.

## Documented behavior

From [JS], in own words:

- The class converts between JSON data and Foundation objects.
- To be written as JSON, a value must be an array or a dictionary at the top (unless the option
  that allows fragments is set), consist only of strings, numbers, arrays, dictionaries and
  `NSNull`, use strings as dictionary keys, and hold no number that is not a number or infinite.
  The page says other rules may apply and that `isValidJSONObject(_:)` or an attempted
  conversion decides.
- The class is safe to use from several threads on iOS 7 and later.

## Unspecified

The pages of [JS] used here give neither the error values of a rejected read nor the order of the
written keys. Each item has public probes; the simulator's answer is their golden, and until a
golden exists the item stays open.

- R1. Malformed input read with empty options: whether it is rejected, and the error's domain and
  code. Inputs: an array ending after a comma, empty data, an array followed by other text, and an
  array with a comma before its end, which may be accepted (`r1_` probes).
- R2. A top-level number, string or null read with empty options: whether it is rejected, and the
  error's domain and code (`r2_` probes).
- R3. The `userInfo` of those errors, once for malformed input and once for a scalar (`r3_`
  probes).
- W1. The text written for an empty dictionary and for a dictionary of one key, empty options
  (`w1_` probes).
- W2. The members written for several keys and the length of the text, apart from their order
  (`w2_members`).
- W3. The order of the keys of a top-level dictionary: compared with the order of insertion, the
  sorted order and `allKeys`, and between two dictionaries filled in opposite orders (`w3_`
  probes).
- W4. The order of the keys of a dictionary inside an array, compared with the same candidates
  and with the order at the top level (`w4_order_in_array`).

The dictionaries are `NSMutableDictionary` objects with `NSString` keys, not Swift dictionaries,
whose order may differ from one process to the next.

## Not probed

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
