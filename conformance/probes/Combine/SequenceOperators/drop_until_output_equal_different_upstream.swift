// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers of the type Publishers.DropUntilOutput are not equal when their upstream publishers differ.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_drop_until_output_equal_different_upstream(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one = Publishers.DropUntilOutput<Just<Int>, Just<String>>(upstream: Just(1), other: Just("a"))
    let two = Publishers.DropUntilOutput<Just<Int>, Just<String>>(upstream: Just(2), other: Just("a"))
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
