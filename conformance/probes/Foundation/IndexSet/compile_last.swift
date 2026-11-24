// SPDX-License-Identifier: Apache-2.0
// Compile probe: last.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_last(_ r: Recorder) {
    let f: (IndexSet) -> IndexSet.Element? = { $0.last }
    _ = f
    r.record("compiles", true)
}
