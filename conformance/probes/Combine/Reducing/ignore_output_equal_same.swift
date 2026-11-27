// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers made by ignoreOutput() from equal upstream publishers are equal.
import Combine
import ProbeKit

func probe_Combine_Reducing_ignore_output_equal_same(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.IgnoreOutput<Just<Int>> = Just(1).ignoreOutput()
    let two: Publishers.IgnoreOutput<Just<Int>> = Just(1).ignoreOutput()
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
