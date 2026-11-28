// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers of the type Publishers.Last are equal when what they were made of is equal.
// The public set observes the same behavior with other inputs in last_equal_same.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_last_equal_same_other(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one = Publishers.Last<Just<Int>>(upstream: Just(11))
    let two = Publishers.Last<Just<Int>>(upstream: Just(11))
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
