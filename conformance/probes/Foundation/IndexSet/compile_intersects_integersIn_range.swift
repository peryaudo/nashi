// SPDX-License-Identifier: Apache-2.0
// Compile probe: intersects(integersIn:) taking Range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_intersects_integersIn_range(_ r: Recorder) {
    let f: (IndexSet, Range<IndexSet.Element>) -> Bool = { $0.intersects(integersIn: $1) }
    _ = f
    r.record("compiles", true)
}
