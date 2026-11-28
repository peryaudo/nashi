// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers of the type Publishers.Output are equal when what they were made of is equal.
// The public set observes the same behavior with other inputs in output_equal_same.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_output_equal_same_other(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one = Publishers.Output<Just<Int>>(upstream: Just(11), range: 2..<4)
    let two = Publishers.Output<Just<Int>>(upstream: Just(11), range: 2..<4)
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
