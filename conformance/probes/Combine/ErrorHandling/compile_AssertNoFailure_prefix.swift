// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.AssertNoFailure.prefix is a String.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_AssertNoFailure_prefix(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }

    let get: (Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>>) -> String = { $0.prefix }
    _ = get

    r.record("compiles", true)
}
