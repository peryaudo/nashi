// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Retry.upstream has the documented type.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Retry_upstream(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }

    let get: (Publishers.Retry<PassthroughSubject<Int, Oops>>) -> PassthroughSubject<Int, Oops> = { $0.upstream }
    _ = get

    r.record("compiles", true)
}
