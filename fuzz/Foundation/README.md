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
| Root class and protocols (`NSObject`, copying, equality, hashing) | The model and observers are `NSObject` subclasses. KVC/KVO dispatch exercises the root class indirectly. There are no direct root-class or protocol operations. |
| Strings | `stringSet`, `stringAppend`, `stringFind`, `stringUnit` exercise mutable strings, UTF-16 indexing and search. |
| Collections | `arrayAdd`, `arrayRemove`, `arrayFind`, `arrayGet`, `dictSet`, `dictRemove`, `dictGet` exercise mutable arrays and dictionaries. Other collection types are outside the current operation set. |
| Numbers | No direct number creation, conversion or arithmetic operations. Counts, indices and observation flags are recorded as numbers. |
| `NSCoding` and archivers | No encoding, decoding or archive round-trip operations yet. |
| KVC/KVO | `kvcSet`, `kvcGet`, `observe`, `unobserve` exercise string-valued properties and synchronous change delivery, including observer order. |
| Notifications | KVO change delivery is covered by `observe`, `kvcSet`, `unobserve`. There are no `NotificationCenter` registration or posting operations yet. |
| RunLoop and timers | Omitted because real run-loop scheduling and timer firing depend on timing. No virtual-time operations yet. |
| Errors | No `NSError` construction, propagation or user-info operations yet. |
| `NSPredicate` and `NSSortDescriptor` | No predicate evaluation or descriptor-based sorting operations yet. |
| Bridging | The collection operations bridge Swift strings to `NSString`, and collection and KVC lookups bridge results back. Other bridging types have no dedicated operations. |
| Value-type Foundation (§6.1) | The existing M1 conformance probes cover types such as `Date`, `URL` and `Data`. There are no dedicated value-type operations in this ObjC-layer fuzzer. |

Threads and their scheduling, run loops and timer firing, the network, and the current time
are excluded from generated cases because their real execution is not deterministic. The current
fuzzer operates synchronously with fresh objects for each case. Deterministic scope areas without
operations in the table are coverage gaps for future extensions.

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
the callback order delivered by Foundation, including when two observers watch the same key.
The first differential run will measure which generated interactions match the simulator.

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
case format retain their existing expected logs. The existing `make check` fuzzer discovery runs
this self-check for changes under `fuzz/` and in full checks.
