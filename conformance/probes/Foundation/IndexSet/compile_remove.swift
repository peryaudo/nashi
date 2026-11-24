// SPDX-License-Identifier: Apache-2.0
// Compile probe: remove(_:), whose result may be discarded.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_remove(_ r: Recorder) {
    let f: (inout IndexSet, IndexSet.Element) -> IndexSet.Element? = { $0.remove($1) }
    var s = IndexSet()
    s.remove(1)
    _ = f
    r.record("compiles", true)
}
