// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers of the type Publishers.Output are equal when what they were made of is equal.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_output_equal_same(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one = Publishers.Output<Just<Int>>(upstream: Just(1), range: 1..<3)
    let two = Publishers.Output<Just<Int>>(upstream: Just(1), range: 1..<3)
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
