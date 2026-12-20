<!-- SPDX-License-Identifier: Apache-2.0 -->
# Outstanding probe placement: Foundation/FirstAppInventory

`compile_ownership_type_ObservableObject` has an oracle golden recording
`compiles = true`, but the Linux filtered judge reports a host build error.
`Foundation/FirstAppInventory` is not listed in `TARGET_AREAS.txt`.

The target declares `Foundation.ObservableObject` as an alias of Combine's protocol
in `Sources/Foundation/CombineAliases/CombineAliases.swift`; the public target probe
`Foundation/CombineAliases/compile_typealias_ObservableObject` is listed in
`PASSING.txt`. The follow-up qualified probe
`Foundation/CombineAliases/compile_ownership_type_ObservableObject` has a successful
oracle golden and the filtered target judge reported `1/1 PASS`. The original
host probe was retained and still waits for a routing decision. This is a probe
routing finding, not a missing target declaration.
