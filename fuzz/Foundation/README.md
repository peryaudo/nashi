<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation differential fuzzer

Run `fuzz/Foundation/run --seeds <first> <last>` with both endpoints included. The shared
[format and runner](../minimize/README.md) define batching, comparison, exit statuses, and
minimization. On Linux the fuzzer stages on the Nashi target, which supports Objective-C
Foundation and KVC/KVO. The simulator builds the same interpreter source. Run the Linux
self-check with `tools/conform --fuzz Foundation --check`. The full conformance ratchet
discovers the self-check through `check.py`.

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
