// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers made by collect(_:) from equal upstream publishers are not equal when the numbers differ.
import Combine
import ProbeKit

func probe_Combine_Reducing_collect_by_count_equal_different_count(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.CollectByCount<Just<Int>> = Just(1).collect(2)
    let two: Publishers.CollectByCount<Just<Int>> = Just(1).collect(3)
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
