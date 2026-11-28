// SPDX-License-Identifier: Apache-2.0
// Documented: that a publisher the operator returned over Just is equal to one made with the initializer from equal parts.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_concatenate_equal_from_operator(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.Concatenate<Just<Int>, Just<Int>> = Just(1).append(Just(2))
    let two = Publishers.Concatenate<Just<Int>, Just<Int>>(prefix: Just(1), suffix: Just(2))
    r.record("equal", one == two)
}
