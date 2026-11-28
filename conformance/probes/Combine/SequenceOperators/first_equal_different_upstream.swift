// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers of the type Publishers.First are not equal when their upstream publishers differ.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_first_equal_different_upstream(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one = Publishers.First<Just<Int>>(upstream: Just(1))
    let two = Publishers.First<Just<Int>>(upstream: Just(2))
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
