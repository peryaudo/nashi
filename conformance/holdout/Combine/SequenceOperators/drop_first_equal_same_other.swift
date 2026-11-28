// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers of the type Publishers.Drop are equal when what they were made of is equal.
// The public set observes the same behavior with other inputs in drop_first_equal_same.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_drop_first_equal_same_other(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one = Publishers.Drop<Just<Int>>(upstream: Just(11), count: 3)
    let two = Publishers.Drop<Just<Int>>(upstream: Just(11), count: 3)
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
