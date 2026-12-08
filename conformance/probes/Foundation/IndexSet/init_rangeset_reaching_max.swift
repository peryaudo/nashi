// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: init?(integersIn:) of a RangeSet whose upper bound is Int.max.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_rangeset_reaching_max(_ r: Recorder) {
    let s = IndexSet(integersIn: RangeSet([(Int.max - 3)..<Int.max]))
    r.record("isNil", s == nil)
    r.record("count", s?.count)
    r.record("lastIsMaxMinusOne", s?.last == Int.max - 1)
}
