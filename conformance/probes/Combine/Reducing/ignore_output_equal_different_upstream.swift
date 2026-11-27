// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers made by ignoreOutput() are not equal when their upstream publishers differ.
import Combine
import ProbeKit

func probe_Combine_Reducing_ignore_output_equal_different_upstream(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.IgnoreOutput<Just<Int>> = Just(1).ignoreOutput()
    let two: Publishers.IgnoreOutput<Just<Int>> = Just(3).ignoreOutput()
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
