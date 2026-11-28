// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.AssertNoFailure.upstream has the type Just<Int>.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_AssertNoFailure_upstream(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    let read: (Publishers.AssertNoFailure<Just<Int>>) -> Just<Int> = { $0.upstream }
    _ = read
    r.record("compiles", true)
}
