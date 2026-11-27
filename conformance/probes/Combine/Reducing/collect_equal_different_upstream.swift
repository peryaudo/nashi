// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers made by collect() are not equal when their upstream publishers differ.
import Combine
import ProbeKit

func probe_Combine_Reducing_collect_equal_different_upstream(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.Collect<Just<Int>> = Just(1).collect()
    let two: Publishers.Collect<Just<Int>> = Just(3).collect()
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
