// SPDX-License-Identifier: Apache-2.0
// Equal sets hash alike and collapse in a Set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_hashable_equal_sets(_ r: Recorder) {
    let a = IndexSet(integersIn: 2..<5)
    let b: IndexSet = [4, 3, 2]
    let c: IndexSet = [2, 3]
    r.record("hashesEqual", a.hashValue == b.hashValue)
    r.record("distinct", Set([a, b, c]).count)
}
