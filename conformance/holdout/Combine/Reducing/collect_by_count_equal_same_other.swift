// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers made by collect(_:) from equal upstream publishers and the same number are equal.
// The public set observes the same behavior with other inputs in collect_by_count_equal_same.
import Combine
import ProbeKit

func probe_Combine_Reducing_collect_by_count_equal_same_other(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.CollectByCount<Just<Int>> = Just(5).collect(2)
    let two: Publishers.CollectByCount<Just<Int>> = Just(5).collect(2)
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
