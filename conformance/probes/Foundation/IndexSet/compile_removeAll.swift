// SPDX-License-Identifier: Apache-2.0
// Compile probe: removeAll().
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_removeAll(_ r: Recorder) {
    let f: (inout IndexSet) -> Void = { $0.removeAll() }
    _ = f
    r.record("compiles", true)
}
