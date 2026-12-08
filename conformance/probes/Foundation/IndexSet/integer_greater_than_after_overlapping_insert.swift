// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: integerGreaterThan(0) and related searches on a set built by insert(-1) then insert(integersIn: -1..<65).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_integer_greater_than_after_overlapping_insert(_ r: Recorder) {
    var set = IndexSet()
    set.insert(-1)
    set.insert(integersIn: -1..<65)
    r.record("greaterThan", [-2, -1, 0, 63, 64, 65].map { set.integerGreaterThan($0) })
    r.record("greaterThanOrEqualTo", [-2, -1, 0, 64, 65].map { set.integerGreaterThanOrEqualTo($0) })
    r.record("lessThan", [-1, 0, 1, 65].map { set.integerLessThan($0) })
    r.record("lessThanOrEqualTo", [-2, -1, 0, 64, 65].map { set.integerLessThanOrEqualTo($0) })
}
