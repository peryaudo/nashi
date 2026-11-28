// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.AssertNoFailure.line is a UInt.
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

    let get: (Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>>) -> UInt = { $0.line }
    _ = get

    r.record("compiles", true)
}
