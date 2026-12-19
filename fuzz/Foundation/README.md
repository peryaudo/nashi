<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation differential fuzzer

Run `fuzz/Foundation/run --seeds <first> <last>` with both endpoints included. The shared
[format and runner](../minimize/README.md) define batching, comparison, exit statuses, and
minimization. On Linux the fuzzer stages on the Nashi target, which supports Objective-C
Foundation and KVC/KVO. The simulator builds the same interpreter source. Run the Linux
self-check with `tools/conform --fuzz Foundation --check`. The full conformance ratchet
discovers the self-check through `check.py`.

## Coverage of M4 (PROMPT.md §9.1)

| Scope area | Generated operations or reason for omission |
|---|---|
| Root class and protocols (`NSObject`, copying, equality, hashing) | The model and observers are `NSObject` subclasses. Collection copy operations exercise NSCopying, NSMutableCopying, NSObject equality and the equal-object hash invariant. |
| Strings | `stringSet`, `stringAppend`, `stringFind`, `stringUnit`, `stringRange`, `stringReplace`, `stringCompare`, `stringCase`, `stringComponents`, `stringEnumerate` cover mutable and immutable strings, UTF-16 indexing, search, ranges, replacement, comparison options, case mapping, components and composed-character enumeration. |
| Collections | The legacy mutable array and dictionary operations plus the array, dictionary, set, ordered set and index set experiments below exercise mixed graphs, range selection and mutation, enumeration, sorting where ordered output exists, copying, mutable copying, equality and equal-object hash consistency. |
| Numbers | `numberConvert`, `numberCompare`, `decimalConvert`, `decimalCompare`, `decimalArithmetic` exercise NSNumber creation, conversion, comparison, and NSDecimalNumber creation from decimal strings, conversion, comparison and arithmetic using adding, subtracting, multiplying(by:) and dividing(by:). |
| `NSCoding` and archivers | `archiveRoundTrip` encodes and decodes nested mixed arrays and dictionaries, recording the graph before and after. |
| KVC/KVO | `kvcSet`, `kvcGet`, `observe`, `unobserve` exercise string-valued properties and synchronous change delivery. `kvcPath`, `kvcOperators`, `kvcUndefined`, `kvcNilScalar`, `kvoPath`, `kvoDependent`, `kvoArrayProxy`, `kvoSetProxy` cover key paths, operators, hooks, mutable proxies and indexed/set notifications. |
| Notifications | `notificationPost` registers two observers, posts matching and nonmatching notifications synchronously, and records callback order and payload. |
| RunLoop and timers | Omitted because real run-loop scheduling and timer firing depend on timing. No virtual-time operations yet. |
| Errors | `errorInfo` constructs an NSError with a generated domain, code and user info, and reads them back. |
| `NSPredicate` and `NSSortDescriptor` | `predicateEvaluate` parses format strings with numeric substitution arguments and evaluates them on generated numbers. `descriptorSort` sorts numbers in either direction with an NSSortDescriptor. |
| Bridging | `bridgeRoundTrip` casts Foundation arrays, dictionaries, sets and strings to their Swift counterparts and back, recording the resulting contents. |
| Progress | `progressTree` attaches children with explicit pending units, advances them to half completion and finishes them in reverse order, recording the tree state at every step. |
| Serialization | `jsonRoundTrip`, `plistRoundTrip` write and read generated nested graphs, recording canonical original and decoded values. |
| Formatters | `numberFormat`, `dateFormat`, `byteCountFormat`, `durationFormat` exercise formatting and, where supported, parsing. |
| Value-type Foundation (§6.1) | `dateValue`, `dateComponents`, `calendarValue`, `urlValue`, `urlComponents`, `dataValue`, `uuidValue`, `indexPathValue`, `measurementValue` cover the M1 types `Date`, `DateComponents`, `Calendar`, `URL`, `URLComponents`, `Data`, `UUID`, `IndexPath` and `Measurement`. |

Threads and their scheduling, run loops and timer firing, the network, and the current time
are excluded from generated cases because their real execution is not deterministic. The current
fuzzer operates synchronously with fresh objects for each case. The table includes deterministic scope areas beyond the §7.7 minimum.

## Case operations

Each case starts with an empty mutable array, dictionary, and string and a fresh observable
object with optional string properties `label = "a"` and `other = "b"`. Wherever an operation
requires `key`, it is one of those two names. The interpreter records `{"op": "<name>"}`
before each operation, followed by any synchronous notification and a `{"value": …}` entry
for each operation with a result.

| Operation | Inputs besides `op` | Result |
|---|---|---|
| `arrayAdd`, `arrayRemove` | `text` string | Count after mutation |
| `arrayFind` | `text` string | First matching index or null |
| `arrayGet` | `index` | Element or null if outside the array |
| `dictSet` | `key`, `text` string | Count after assignment |
| `dictRemove` | `key` | Count after removal |
| `dictGet` | `key` | Value or null |
| `stringSet`, `stringAppend` | `text` string | UTF-16 length after mutation |
| `stringFind` | `text` string | UTF-16 `[location, length]` or null |
| `stringUnit` | `index` | UTF-16 code unit or null if outside the string |
| `kvcSet` | `key`, `text` string or null | — |
| `kvcGet` | `key` | String or null |
| `observe` | `key`, observer `id` (0 or 1), booleans `initial` and `prior` | — |
| `unobserve` | `key`, observer `id` (0 or 1) | — |

The extended operations create fresh immutable objects from their input fields and use
mutable copies for mutations. They do not depend on earlier steps and can be minimized
independently. `items` is a list of 2–16 JSON values, including strings, integers,
finite floating-point numbers, null, nested arrays and string-keyed dictionaries. Numeric payload values must lie within ±1,000,000.
Booleans are excluded from this payload (the observation flags remain booleans).
The generator supplies every mixed value kind on each collection experiment and
varies the order and duplicate members. Dictionary keys are derived from the item
positions as `k0`, `k1`, and so on.

| Operation | Inputs besides `op` | Result |
|---|---|---|
| `arrayRange` | `items`, `offset`, `length` | Selected elements |
| `arrayReplace` | same | Array after replacing the range with the last input item |
| `arrayEnumerate` | `items` | Reverse enumeration, including indices |
| `arraySort` | `items` | Immutable sorted result and mutable sorted contents |
| `arrayCopy` | `items` | Equality/hash checks and copy counts after mutation |
| `dictionaryReplace` | `items` | Dictionary after setting k0 to the last item and removing k1 |
| `dictionaryEnumerate` | `items` | Key/value pairs in canonical order |
| `dictionarySort` | `items` | Values in the order of keys sorted by value |
| `dictionaryCopy` | `items` | Equality/hash checks and copy counts after clearing mutable copy |
| `setReplace` | `items` | Members after removing first and adding second item |
| `setEnumerate` | `items` | Enumerated members in canonical order |
| `setCopy` | `items` | Equality/hash checks and copy counts after clearing mutable copy |
| `orderedRange` | `items`, `offset`, `length` | Selected ordered members |
| `orderedReplace` | same plus `operand` string | Members after replacing range with operand, subject to uniqueness |
| `orderedEnumerate` | `items` | Reverse enumeration with indices |
| `orderedSort` | `items` | Immutable sorted result and mutable sorted contents |
| `orderedCopy` | `items` | Equality/hash checks and copy counts after clearing mutable copy |
| `indexRange` | `offset`, `length` | Range containment (0 or 1) and index count in range |
| `indexReplace` | same | Indices after removing the first index and adding two after the range |
| `indexEnumerate` | same | Enumerated ranges after adding a disjoint index |
| `indexCopy` | same | Equality/hash checks and copy counts after clearing mutable copy |
| `stringRange` | `text`, `offset`, `length` | Substring |
| `stringReplace` | same plus `operand` string | Immutable and mutable replacement results |
| `stringCompare` | `text`, `operand`, `option` (0 plain, 1 case-insensitive, 2 numeric) | Comparison result |
| `stringCase` | `text` | Lowercase, uppercase, capitalized strings |
| `stringComponents` | `text`, `operand` separator | Components |
| `stringEnumerate` | `text` | Composed character substrings |
| `numberConvert` | numeric `items` | First item's signed integer string, double, signed and unsigned 8-bit integers, bool and stringValue |
| `numberCompare` | numeric `items` | Comparison, equality and equal-object hash invariant for first two numbers |
| `decimalConvert` | `text` decimal literal | Signed integer string, double and stringValue |
| `decimalCompare` | `text`, `operand` decimal literals | Comparison result |
| `decimalArithmetic` | same | Sum, difference, product and quotient as stringValue and decimalValue descriptions, plus operand representations before and after |

Each key-value experiment starts with its own root and leaf. The leaf starts with
name `a`, array `[a,b]` and set `{a,b}`. The nil-scalar experiment initializes
its number from the input. The root has a computed `combined` property depending
on its dynamic `first` and `last` properties, initially `a` and `b`. These experiments
are appended after the existing operations and can be removed independently.

| Operation | Inputs besides `op` | Result |
|---|---|---|
| `kvcPath` | `text` | Leaf name before and after a key-path assignment |
| `kvcOperators` | numeric `items`, `text` | Count, sum, average, minimum, maximum and projected object/array/set unions, including distinct unions |
| `kvcUndefined` | `text` | Undefined-key read and ordered setter/getter hook calls |
| `kvcNilScalar` | `number` (integer within ±1,000,000) | Scalar before and after nil assignment and nil-hook calls |
| `kvoPath` | `edits`, `initial`, `prior` | Leaf and intermediate changes, then final name |
| `kvoDependent` | same | Dependent key changes and final computed value |
| `kvoArrayProxy` | same | Array proxy edits and final array |
| `kvoSetProxy` | same | Set proxy edits and final set |

An `edits` array contains 1–8 objects (generated cases use 2–8) executed in
order. Each object has a `kind` and the fields in this table. An experiment may
repeat any valid edit and the generator varies both the count and order.

| Operation | Edit kinds | Additional fields |
|---|---|---|
| `kvoPath` | `setPath`, `setLeaf`, `replaceLeaf`, `detached` | `text` string; `setPath` uses KVC, `setLeaf` assigns directly, `replaceLeaf` assigns a fresh leaf initialized to `text`, `detached` changes the most recently replaced leaf |
| `kvoDependent` | `first`, `last` | `text` string assigned to the named dependency |
| `kvoArrayProxy` | `add` | `text` string appended |
| `kvoArrayProxy` | `insert`, `replace` | `index` and `text` string |
| `kvoArrayProxy` | `remove` | `index` |
| `kvoSetProxy` | `add`, `remove` | `text` string member, possibly already present or absent |

Indexes are signed integers. Insertion accepts 0 through the current array
count inclusive. Removal and replacement require 0 through count minus one.
The decoder validates the full sequence against the initial count and each
preceding edit. `detached` requires a preceding `replaceLeaf`.

Each observing experiment registers one observer with old and new options and
removes it before the fixture is released. Notifications appear in callback order
before the final value. Ordered collection changes record the affected `indexes`
and old/new slices when present. Unordered set values use sorted type-tagged
member tokens. The observer preserves missing fields separately from explicit nulls.
The union experiments preserve ordinary array order and canonicalize distinct and
set-derived unions, whose ordering is unspecified. See the KVC memo O10–O16 and
KVO memo U12–U15 for the oracle observations supporting these experiments.

Key-value generation excludes the process-ending cases in the KVC and KVO memos.
Only known, nonempty path segments are used, and the missing-key and nil-scalar
operations use explicit overrides. Operators are dispatched only on the supported
collection shapes, with nonnil string projections and bounded finite numeric
operands (two small even integers in generated cases). No unsupported operator,
missing right path, extreme decimal operand or nil relationship is generated.
Proxy mutations use a readable nonnil relationship, valid indexes, and nonempty
arrays for removal. Every observer implements the callback and is removed exactly
once. Set edits use a bounded pool of strings, including existing and absent
members, so both effective and no-op mutations occur. The array count can reach
zero, at which point only insertion or append is generated. These constraints
hold even when a minimizer removes entire experiments.

The following standalone experiments extend the sequence after the key-value
operations. They use new fixtures for each invocation.

| Operation | Inputs besides `op` | Result |
|---|---|---|
| `predicateEvaluate` | numeric `items`, signed `number` within ±1,000,000, `option` (0 equal, 1 less than, 2 greater than or equal) | Boolean evaluation for each item, in input order |
| `descriptorSort` | numeric `items`, `option` (0 ascending, 1 descending) | Sorted number tokens |
| `archiveRoundTrip` | mixed `items` | Original and decoded graph tokens, or error domain token and code |
| `notificationPost` | mixed `items` | Ordered before/post callback/after records, including observer ID, name and payload token for matching posts |
| `errorInfo` | mixed `items`, `text`, signed `number` within ±1,000,000 | Domain (prefix `fuzz.`), code, localized description and user-info item tokens |
| `bridgeRoundTrip` | mixed `items`, `text` | Round-trip tokens for array, position-keyed dictionary, string and set of the string items |
| `progressTree` | 2–16 integer `items`, each 2, 4, 8 or 16 | Parent completed count, fraction and finished flag, and each child count, at attachment, every half-completion, and every reverse-order finish |

Predicate formats are fixed valid comparisons of SELF with a substituted
NSNumber. The numeric subject restriction avoids invoking unsupported
comparison selectors on mixed collection values. Descriptor sorting uses a
nil key (direct comparison) and only mutually comparable finite numbers.
See [NSPredicate](../../docs/spec/Foundation/NSPredicate.md) S2–S4 and
[NSSortDescriptor](../../docs/spec/Foundation/NSSortDescriptor.md) U3–U4 and
the process-ending comparisons P2 and following. Archives use only the
generated finite acyclic graphs of Foundation arrays, dictionaries, strings,
numbers and NSNull, with nonsecure encoding and matching top-level decoding.
No malformed archives, custom classes or missing allowed classes are
generated (see [NSCoding](../../docs/spec/Foundation/NSCoding.md)).
Notification callbacks use a fresh center, nil queue and nil sender filter,
and are removed once, after all posts. Even item positions post the observed
name; odd positions post the unobserved name. This records synchronous
delivery and registration order as in
[NotificationCenter](../../docs/spec/Foundation/NotificationCenter.md) A-O1.
Error domains use a custom prefix, and the localized description is always
a string, avoiding the invalid user-info value types in
[NSError](../../docs/spec/Foundation/NSError.md). Bridging uses only
string keys and a homogeneous string set, and returns canonical tokens for
unordered values. Progress children are fresh, discrete, have positive
bounded totals, and are attached once to a separate parent. The parent total
is the number of children, each with pending count one. Generated trees have
2, 4 or 8 children, with power-of-two totals so half and full progress
avoid precision overflow. This excludes duplicate parentage and current
progress stack misuse described in [Progress](../../docs/spec/Foundation/Progress.md)
under "Ended the process".

Mixed collection result values use type-tagged tokens with recursive arrays and
sorted dictionary entries. Comparator sorting uses the UTF-8 bytes of these
tokens, so different types have a total ordering without sending a numeric
comparison selector to a string or collection object. Unordered results are
canonicalized after enumeration. Copy checks record equality of the original,
copy and mutable copy pairwise, and whether both copies have the original's
hash. The result also includes the original, copy and mutated counts and whether the copy equals the mutated object. Numeric hash values themselves need not be stable between executions.

The extended generator excludes out-of-bounds collection ranges by clamping
offset and length to the constructed collection count. String ranges use
composed-character positions converted to UTF-16 offsets, so neither endpoint
splits a surrogate or composed sequence. Ordered set range replacement avoids
replacing with another existing member. No collection is mutated while being
enumerated. Sorting uses a comparator valid for every generated value, including
nested collections and null. Index ranges are bounded to small nonnegative
integers. Decimal arithmetic takes bounded base-10 literals with at most 14
characters excluding the sign and a nonzero divisor. Generated operands are
small finite values, with divisors 0.5, 2, -4 or 8. Exponents, nonfinite values
and large decimal magnitudes are excluded. The arithmetic calls use
NSDecimalNumber's own methods. The oracle observations in
[NumberFormatter](../../docs/spec/Foundation/NumberFormatter.md#decimal-number-arithmetic-extension)
establish the exclusions for NaN, zero divisors, extreme exponent overflow
and division underflow.
The fixed self-check also exercises division with precision loss. The simulator
trial checks the generated input domain in the oracle.

The corresponding API descriptions are in
[NSSet](../../docs/spec/Foundation/NSSet.md),
[NSOrderedSet](../../docs/spec/Foundation/NSOrderedSet.md),
[NSIndexSet](../../docs/spec/Foundation/NSIndexSet.md),
[NSNumber](../../docs/spec/Foundation/NSNumber.md), and
[Decimal](../../docs/spec/Foundation/Decimal.md), in addition to the original
collection and string memos linked below.

An observer subscribes with `.old` and `.new` and the requested `.initial` and `.prior`
options. The log includes the observer ID, key path, change kind, prior flag when present,
and old and new fields when present. A null field records an Objective-C null value.
An already registered pair keeps its existing registration. Removing an absent pair has no
effect. This keeps operation removal during minimization safe. Every remaining pair is
unregistered at the end of the case.

Each seed independently drives SplitMix64. Every fifth seed (remainder 4 modulo 5) adds one
boundary operation at a generated position. These operations search for empty text, set an
optional property to nil, or query a negative or extremely large index. The input format treats
out-of-bounds indices as missing results without issuing an out-of-bounds Apple API call,
so a subsequence can also be replayed when deleting a mutation empties a collection or string.
The API preconditions come from
[NSArray](../../docs/spec/Foundation/NSArray.md) and
[NSString](../../docs/spec/Foundation/NSString.md). Counts in generated cases are bounded by
the operation count, even when an index is large.

Indices and IDs must decode as signed integers. Fractional values, values outside the integer
domain, booleans in numeric fields, and non-finite numbers are invalid. The shared runner
validates batch structure and case IDs. The interpreter also checks the batch header and case
IDs and refuses unknown operations, keys, missing required fields, and invalid field types
before running cases. The host hands both probes the path to the batch or request in
`NASHI_PROBE_INPUT`. The probes require a readable regular file at that exact path.

Foundation API behavior used by the fixed self-check is documented in
[NSArray](../../docs/spec/Foundation/NSArray.md),
[NSDictionary](../../docs/spec/Foundation/NSDictionary.md),
[NSString](../../docs/spec/Foundation/NSString.md),
[KVC](../../docs/spec/Foundation/KVC.md), and [KVO](../../docs/spec/Foundation/KVO.md).
The KVO expectations use the public goldens named in `check.py`. Generated cases preserve
the callback order delivered by Foundation, including when two observers watch the same key. The differential trial measures which generated interactions match the simulator.

## Coverage self-check

`check.py` checks seeds 0 through 199 inclusive, including an overlapping seed range to
check reproducibility. It compares the actual generated operation names with the interpreter's
compiled operation enum and requires every name to occur. The interpreter accepts an optional
case field `"operationInventory": true` in format 1 for this self-check. Such a case must
have empty `ops` and records the sorted list of operation names as its value. Ordinary cases
omit the field and retain their usual log, including the empty sequence's empty log.

Each of the seven boundary kinds must occur in the fixed seed range: empty `arrayFind` text,
empty `stringFind` text, nil `kvcSet` text, and each of index -1 and signed 64-bit maximum
for both `arrayGet` and `stringUnit`. The share is measured by cases containing a boundary or
invalid input, with exactly one such operation in every fifth case and none in the others.
The check requires exactly 20 percent of cases, as specified by §7.7. Indices outside the
interpreter's valid lookup range are safe invalid inputs under the case format above. Malformed
requests are separately checked for explicit refusal. The fixed interpreter checks and regression
case format retain their existing expected logs. The self-check additionally requires a fixed expected result for every inventory operation, all comparison options and every mixed-collection operation to receive a full mixed graph in the seed range. The existing `make check` fuzzer discovery runs
this self-check for changes under `fuzz/` and in full checks. The key-value experiments
have fixed expected operation results and callback sequences, and the generator
check requires all four initial/prior option combinations for each observing
experiment, all edit kinds, varied edit sequence shapes and array indexes,
both present and absent set members for each kind of edit, scalar boundary
and zero inputs, and bounded numeric operator inputs.

The additional experiments have fixed expected values for every operation, both
descriptor directions, all predicate comparisons, notification delivery order,
and every progress transition in a two-child tree. Generation checks require
mixed graphs, all comparison options, varied positive child totals and tree
sizes, and error-code boundaries. The oracle trial checks these domains.

## Serialization, formatters and value types

These independent experiments are appended after all earlier operations and random draws.
For serialization, `items` is the same bounded mixed graph described above. The property
list generator constructs a separate graph with no nulls, including nested arrays and
string-keyed dictionaries. Both operations check validity before writing; results record
canonical graph tokens, rather than depending on incidental dictionary ordering or binary
layout. A thrown error records its domain and code; an invalid graph records `valid: false`.
The constraints follow the [JSONSerialization](../../docs/spec/Foundation/JSONSerialization.md)
and [PropertyList](../../docs/spec/Foundation/PropertyList.md) memos, including their
process-ending cases. No streams, malformed encoded bytes, invalid top-level fragments,
non-string keys, nonfinite numbers or unsupported objects are generated.

Each value experiment draws its own operation-specific fields. Signed amounts span
−1,000,000 through 1,000,000, and reference-date offsets span −315,360,000 through
315,360,000 seconds. Date generation mixes draws over that full interval with independently
sampled times on leap days and adjacent year boundaries. Calendar
operations use Gregorian, UTC, `en_US_POSIX`, first weekday 1 and minimum days in the
first week 1. Formatters with locale settings use `en_US_POSIX`; the duration formatter
uses that calendar and explicit reference date. Date formatting uses fixed formats,
UTC, a fixed default date and two-digit start date. ByteCountFormatter exposes no
locale setter ([memo](../../docs/spec/Foundation/ByteCountFormatter.md#not-probed)); its
English output uses the runner environment, and generated counts are bounded to
one million bytes in magnitude. No current date, current calendar, system-generated UUID, local file paths or network calls
are used.

| Operation | Inputs besides `op` | Result |
|---|---|---|
| `jsonRoundTrip` | `items`, `option` (compact or sorted pretty printed) | Original and decoded graph tokens |
| `plistRoundTrip` | nonnull `items`, `option` (XML or binary) | Original and decoded graph tokens |
| `numberFormat` | signed `number` (thousandths), `digits` (0–3 maximum fraction digits), `option` (decimal or percent) | Formatted number and parsed numeric value, including rounding |
| `dateFormat` | reference-date second offset `number`, `option` (space or T separator) | Formatted date and parsed reference-date seconds |
| `byteCountFormat` | signed `number`, `option` (decimal or binary) | Formatted byte count with automatic unit selection |
| `durationFormat` | signed `number` in seconds, `option` (positional or abbreviated) | Duration in contiguous hours, minutes and seconds |
| `dateValue` | reference-date second offset `number`, signed `amount` in seconds | Original reference-date seconds, difference, shifted Unix seconds |
| `dateComponents` | `fields` array (year, month, day, hour, minute) | Date validity and reference-date seconds for the supplied civil fields |
| `calendarValue` | reference-date second offset `number`, signed `amount` in −48...48, `option` (0 hours, 1 days, 2 months, 3 years) | Year, month, day, hour, minute and second of shifted date |
| `urlValue` | relative `text` path with nonempty unreserved ASCII segments, `option` (relative child or parent path) | Absolute URL, last path component, absolute URL with extension |
| `urlComponents` | `text` absolute path, `operand` query value, `option` (HTTPS or HTTP) | URL with escaped path/query and recovered path |
| `dataValue` | `fields` array of 0–32 bytes, `number` byte to append (each 0–255) | Base64, decoded bytes, mutated bytes |
| `uuidValue` | `text` UUID with independently generated hex digits and either case | Canonical UUID string and equality after parsing it again |
| `indexPathValue` | `fields` array of 0–8 indexes, `number` index to append (each 0–1,000,000) | Original, appended and shortened index arrays |
| `measurementValue` | signed `number` (thousandths), `option` source unit and `unit` destination unit (0 meters, 1 centimeters, 2 kilometers) | Converted value, unit symbol and value converted back to meters |

The duration generator excludes nonfinite intervals, unsupported style and unit masks,
positional masks with gaps, and oversized or opposing date components, as documented under
"Ended the process" in [DateComponentsFormatter](../../docs/spec/Foundation/DateComponentsFormatter.md).
Byte counts use named count styles and automatic unit selection, and avoid coders and measurement units
outside information storage. Date components use years 1990–2010, months 1–12, days
1–28 with additional valid leap days and year-end dates, hours 0–23 and minutes 0–59.
Relative URLs use 1–3 independently generated segments of 1–12 unreserved characters;
URLComponents uses bounded Unicode and punctuation in paths and query values, passed
through its escaping setters. UUIDs consist of 32 independently generated hex digits
with fixed separators. Data buffers contain at most 33 bytes after append; index paths
have at most nine nonnegative indexes. Measurements use compatible length units and
finite values. The self-check requires broad signed numeric variation, independently
varying fields, leap-day and year-boundary samples, rounding inputs, multiple URL paths
and queries, empty and maximum-size data and index lists, and every source/destination
measurement unit combination. Every generated serialization, formatter and value-type
operation must produce exactly one nonnull result. Fixed cases check nested property-list
contents and both options of each formatter. See the memos for
[NumberFormatter](../../docs/spec/Foundation/NumberFormatter.md),
[DateFormatter](../../docs/spec/Foundation/DateFormatter.md),
[Date](../../docs/spec/Foundation/Date.md), [DateComponents](../../docs/spec/Foundation/DateComponents.md),
[Calendar](../../docs/spec/Foundation/Calendar.md), [URL](../../docs/spec/Foundation/URL.md),
[URLComponents](../../docs/spec/Foundation/URLComponents.md), [Data](../../docs/spec/Foundation/Data.md),
[UUID](../../docs/spec/Foundation/UUID.md), [IndexPath](../../docs/spec/Foundation/IndexPath.md),
and [Measurement](../../docs/spec/Foundation/Measurement.md). The simulator trial checks
these restrictions against the oracle.
