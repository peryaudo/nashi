// SPDX-License-Identifier: Apache-2.0
// Compile probe: contains(integersIn:) taking Range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_contains_integersIn_range(_ r: Recorder) {
    let f: (IndexSet, Range<IndexSet.Element>) -> Bool = { $0.contains(integersIn: $1) }
    _ = f
    r.record("compiles", true)
}
