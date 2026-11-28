// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Retry.retries is an optional Int.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Retry_retries(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }

    let get: (Publishers.Retry<PassthroughSubject<Int, Oops>>) -> Int? = { $0.retries }
    _ = get

    r.record("compiles", true)
}
