// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers of the type Publishers.Concatenate are equal when what they were made of is equal.
// The public set observes the same behavior with other inputs in concatenate_equal_same.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_concatenate_equal_same_other(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one = Publishers.Concatenate<Just<Int>, Just<Int>>(prefix: Just(11), suffix: Just(12))
    let two = Publishers.Concatenate<Just<Int>, Just<Int>>(prefix: Just(11), suffix: Just(12))
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
