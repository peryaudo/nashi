// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.AssertNoFailure.upstream has the documented type.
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

    let get: (Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.upstream }
    _ = get

    r.record("compiles", true)
}
