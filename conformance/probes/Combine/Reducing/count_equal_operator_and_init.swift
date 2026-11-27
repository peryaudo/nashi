// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a publisher count() returns equals one made with the initializer from an equal upstream.
import Combine
import ProbeKit

func probe_Combine_Reducing_count_equal_operator_and_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.Count<Just<Int>> = Just(1).count()
    let two: Publishers.Count<Just<Int>> = Publishers.Count<Just<Int>>(upstream: Just(1))
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
