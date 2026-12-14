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

## What is observed

The goldens of this area are those of compile probes only: they show that the recorded
declarations build against the simulator's SDK. No probe of this area observes behavior. The one
behavior observed so far, the round trip of JSON null, is recorded by Z8 of
`Foundation/NSSet`. Every behavior a holdout probe of this area observes also has a public probe.
