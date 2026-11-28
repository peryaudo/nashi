// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.AssertNoFailure.line has the type UInt.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_AssertNoFailure_line(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    let read: (Publishers.AssertNoFailure<Just<Int>>) -> UInt = { $0.line }
    _ = read
    r.record("compiles", true)
}
