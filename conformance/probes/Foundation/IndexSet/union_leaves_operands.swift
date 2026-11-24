// SPDX-License-Identifier: Apache-2.0
// union changes neither operand.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_union_leaves_operands(_ r: Recorder) {
    let a: IndexSet = [1, 2]
    let b: IndexSet = [5]
    _ = a.union(b)
    r.record("a", Array(a))
    r.record("b", Array(b))
}
