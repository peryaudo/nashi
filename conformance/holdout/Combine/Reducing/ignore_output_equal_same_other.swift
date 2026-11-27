// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers made by ignoreOutput() from equal upstream publishers are equal.
// The public set observes the same behavior with other inputs in ignore_output_equal_same.
import Combine
import ProbeKit

func probe_Combine_Reducing_ignore_output_equal_same_other(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.IgnoreOutput<Just<Int>> = Just(5).ignoreOutput()
    let two: Publishers.IgnoreOutput<Just<Int>> = Just(5).ignoreOutput()
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
