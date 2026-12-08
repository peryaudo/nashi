// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: integerGreaterThan family on a set built by insert(-2) then insert(integersIn: -2..<10).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_integer_greater_than_after_overlapping_insert_two(_ r: Recorder) {
    var set = IndexSet()
    set.insert(-2)
    set.insert(integersIn: -2..<10)
    r.record("greaterThan", [-3, -2, 0, 9, 10].map { set.integerGreaterThan($0) })
    r.record("lessThan", [-2, 0, 10, 11].map { set.integerLessThan($0) })
}
