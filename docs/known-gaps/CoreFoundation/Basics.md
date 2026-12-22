<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreFoundation/Basics

Two public probes fail. Both need `CFData` to be a reference to the `NSMutableData` it was made from, and
it is the value type `Data` (ADR-0266, ADR-0282). They wait for `CoreFoundation/TypesTrial`, which decides
the types.

| Probe | What differs |
|---|---|
| `byte_pointer_of_empty` | `mutable_nil`: an empty `NSMutableData` becomes an empty `Data`, whose pointer is nil. |
| `mutable_data_held_then_appended` | `after_length`, `after_bytes`: the value does not see a later append. |

A `CFData` passed to `CFGetTypeID` without `as CFTypeRef` compiles with Apple's SDK but not on the target,
for the same reason.
