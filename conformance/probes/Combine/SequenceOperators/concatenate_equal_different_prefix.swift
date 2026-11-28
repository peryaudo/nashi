// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers of the type Publishers.Concatenate are not equal when their prefix publishers differ.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_concatenate_equal_different_prefix(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one = Publishers.Concatenate<Just<Int>, Just<Int>>(prefix: Just(1), suffix: Just(2))
    let two = Publishers.Concatenate<Just<Int>, Just<Int>>(prefix: Just(3), suffix: Just(2))
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
