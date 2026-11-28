// SPDX-License-Identifier: Apache-2.0
// Compile probe: catch on a Just is the operator of Publisher and gives Publishers.Catch<Just<Int>, P>.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Publisher_catch_on_just(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    let caught: Publishers.Catch<Just<Int>, Just<Int>> = Just(1).catch { _ in Just(2) }
    _ = caught
    r.record("compiles", true)
}
