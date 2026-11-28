// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers of the type Publishers.DropUntilOutput are equal when what they were made of is equal.
// The public set observes the same behavior with other inputs in drop_until_output_equal_same.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_drop_until_output_equal_same_other(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one = Publishers.DropUntilOutput<Just<Int>, Just<String>>(upstream: Just(11), other: Just("c"))
    let two = Publishers.DropUntilOutput<Just<Int>, Just<String>>(upstream: Just(11), other: Just("c"))
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
