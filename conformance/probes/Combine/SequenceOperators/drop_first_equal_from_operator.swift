// SPDX-License-Identifier: Apache-2.0
// Documented: that a publisher the operator returned over Just is equal to one made with the initializer from equal parts.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_drop_first_equal_from_operator(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.Drop<Just<Int>> = Just(1).dropFirst(2)
    let two = Publishers.Drop<Just<Int>>(upstream: Just(1), count: 2)
    r.record("equal", one == two)
}
