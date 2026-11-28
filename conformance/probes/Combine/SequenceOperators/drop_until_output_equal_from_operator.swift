// SPDX-License-Identifier: Apache-2.0
// Documented: that a publisher the operator returned over Just is equal to one made with the initializer from equal parts.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_drop_until_output_equal_from_operator(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.DropUntilOutput<Just<Int>, Just<String>> = Just(1).drop(untilOutputFrom: Just("a"))
    let two = Publishers.DropUntilOutput<Just<Int>, Just<String>>(upstream: Just(1), other: Just("a"))
    r.record("equal", one == two)
}
