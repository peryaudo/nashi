// SPDX-License-Identifier: Apache-2.0
// Documented: that a publisher the operator returned over Just is equal to one made with the initializer from equal parts.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_first_equal_from_operator(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.First<Just<Int>> = Just(1).first()
    let two = Publishers.First<Just<Int>>(upstream: Just(1))
    r.record("equal", one == two)
}
