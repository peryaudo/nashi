// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers made by contains(_:) are not equal when their upstream publishers differ.
import Combine
import ProbeKit

func probe_Combine_Reducing_contains_equal_different_upstream(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.Contains<Just<Int>> = Just(1).contains(3)
    let two: Publishers.Contains<Just<Int>> = Just(3).contains(3)
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
