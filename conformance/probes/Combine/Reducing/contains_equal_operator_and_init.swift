// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a publisher contains(_:) returns equals one made with the initializer from an equal upstream and an equal element.
import Combine
import ProbeKit

func probe_Combine_Reducing_contains_equal_operator_and_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.Contains<Just<Int>> = Just(1).contains(3)
    let two: Publishers.Contains<Just<Int>> = Publishers.Contains<Just<Int>>(upstream: Just(1), output: 3)
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
