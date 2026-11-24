// SPDX-License-Identifier: Apache-2.0
// Compile probe: formSymmetricDifference(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_formSymmetricDifference(_ r: Recorder) {
    let f: (inout IndexSet, IndexSet) -> Void = { $0.formSymmetricDifference($1) }
    _ = f
    r.record("compiles", true)
}
