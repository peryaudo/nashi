// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.AssertNoFailure.file has the type StaticString.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_AssertNoFailure_file(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    let read: (Publishers.AssertNoFailure<Just<Int>>) -> StaticString = { $0.file }
    _ = read
    r.record("compiles", true)
}
