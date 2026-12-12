// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: integerGreaterThan family on a set built by insert(-1) then insert(integersIn: -1..<10).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_integer_greater_than_after_overlapping_insert_to_10(_ r: Recorder) {
    var set = IndexSet()
    set.insert(-1)
    set.insert(integersIn: -1..<10)
    r.record("greaterThan", [-3, -1, 0, 9, 10].map { set.integerGreaterThan($0) })
    r.record("lessThan", [-1, 0, 10, 11].map { set.integerLessThan($0) })
}
