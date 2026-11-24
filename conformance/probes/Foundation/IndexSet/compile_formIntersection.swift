// SPDX-License-Identifier: Apache-2.0
// Compile probe: formIntersection(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_formIntersection(_ r: Recorder) {
    let f: (inout IndexSet, IndexSet) -> Void = { $0.formIntersection($1) }
    _ = f
    r.record("compiles", true)
}
