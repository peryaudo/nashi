// SPDX-License-Identifier: Apache-2.0
// A set made from a RangeSet holds the integers of its ranges.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_rangeset_basic(_ r: Recorder) {
    let ranges = RangeSet([1..<4, 7..<9])
    let s = IndexSet(integersIn: ranges)
    r.record("isNil", s == nil)
    r.record("members", s.map { Array($0) })
}
