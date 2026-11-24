// SPDX-License-Identifier: Apache-2.0
// Compile probe: update(with:), whose result may be discarded.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_update_with(_ r: Recorder) {
    let f: (inout IndexSet, IndexSet.Element) -> IndexSet.Element? = { $0.update(with: $1) }
    var s = IndexSet()
    s.update(with: 1)
    _ = f
    r.record("compiles", true)
}
