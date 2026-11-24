// SPDX-License-Identifier: Apache-2.0
// A copy is independent of the set it was copied from.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_value_semantics_copy(_ r: Recorder) {
    let a: IndexSet = [1, 2, 3]
    var b = a
    b.insert(10)
    b.remove(1)
    r.record("original", Array(a))
    r.record("copy", Array(b))
}
