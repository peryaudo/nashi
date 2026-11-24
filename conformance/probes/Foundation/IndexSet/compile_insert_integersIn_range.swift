// SPDX-License-Identifier: Apache-2.0
// Compile probe: insert(integersIn:) taking Range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_insert_integersIn_range(_ r: Recorder) {
    let f: (inout IndexSet, Range<IndexSet.Element>) -> Void = { $0.insert(integersIn: $1) }
    _ = f
    r.record("compiles", true)
}
