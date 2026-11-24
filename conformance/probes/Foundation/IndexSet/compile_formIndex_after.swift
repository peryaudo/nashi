// SPDX-License-Identifier: Apache-2.0
// Compile probe: formIndex(after:), which does not mutate the set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_formIndex_after(_ r: Recorder) {
    let f: (IndexSet, inout IndexSet.Index) -> Void = { $0.formIndex(after: &$1) }
    _ = f
    r.record("compiles", true)
}
