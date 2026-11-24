// SPDX-License-Identifier: Apache-2.0
// Compile probe: symmetricDifference(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_symmetricDifference(_ r: Recorder) {
    let f: (IndexSet, IndexSet) -> IndexSet = { $0.symmetricDifference($1) }
    _ = f
    r.record("compiles", true)
}
