// SPDX-License-Identifier: Apache-2.0
// Compile probe: remove(integersIn:) taking Range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_remove_integersIn_range(_ r: Recorder) {
    let f: (inout IndexSet, Range<IndexSet.Element>) -> Void = { $0.remove(integersIn: $1) }
    _ = f
    r.record("compiles", true)
}
