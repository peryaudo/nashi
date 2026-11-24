// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(integersIn:) taking Range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_init_integersIn_range(_ r: Recorder) {
    let f: (Range<IndexSet.Element>) -> IndexSet = { IndexSet(integersIn: $0) }
    _ = f
    r.record("compiles", true)
}
