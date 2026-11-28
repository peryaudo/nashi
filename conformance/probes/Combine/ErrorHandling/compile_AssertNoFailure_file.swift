// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.AssertNoFailure.file is a StaticString.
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

    let get: (Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>>) -> StaticString = { $0.file }
    _ = get

    r.record("compiles", true)
}
