// SPDX-License-Identifier: Apache-2.0
// Compile probe: subscript(_:) by IndexSet.Index.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_subscript(_ r: Recorder) {
    let f: (IndexSet, IndexSet.Index) -> IndexSet.Element = { $0[$1] }
    _ = f
    r.record("compiles", true)
}
