// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Catch.upstream has the documented type.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Catch_upstream(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }

    let get: (Publishers.Catch<PassthroughSubject<Int, Oops>, Just<Int>>) -> PassthroughSubject<Int, Oops> = { $0.upstream }
    _ = get

    r.record("compiles", true)
}
