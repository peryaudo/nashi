// SPDX-License-Identifier: Apache-2.0
// Compile probe: formUnion(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_formUnion(_ r: Recorder) {
    let f: (inout IndexSet, IndexSet) -> Void = { $0.formUnion($1) }
    _ = f
    r.record("compiles", true)
}
