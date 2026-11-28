// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers of the type Publishers.Drop are not equal when their count differs.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_drop_first_equal_different_count(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one = Publishers.Drop<Just<Int>>(upstream: Just(1), count: 2)
    let two = Publishers.Drop<Just<Int>>(upstream: Just(1), count: 3)
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
