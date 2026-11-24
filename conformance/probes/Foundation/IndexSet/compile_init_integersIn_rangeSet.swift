// SPDX-License-Identifier: Apache-2.0
// Compile probe: the failable init(integersIn:) taking RangeSet<Int>.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_init_integersIn_rangeSet(_ r: Recorder) {
    let f: (RangeSet<Int>) -> IndexSet? = { IndexSet(integersIn: $0) }
    _ = f
    r.record("compiles", true)
}
