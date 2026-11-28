// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers of the type Publishers.First are equal when what they were made of is equal.
// The public set observes the same behavior with other inputs in first_equal_same.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_first_equal_same_other(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one = Publishers.First<Just<Int>>(upstream: Just(11))
    let two = Publishers.First<Just<Int>>(upstream: Just(11))
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
