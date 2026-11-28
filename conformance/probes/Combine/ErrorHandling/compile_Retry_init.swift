// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Retry.init(upstream:retries:) takes an optional Int.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Retry_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }

    let make: (PassthroughSubject<Int, Oops>, Int?) -> Publishers.Retry<PassthroughSubject<Int, Oops>> = Publishers.Retry<PassthroughSubject<Int, Oops>>.init(upstream:retries:)
    _ = make
    _ = Publishers.Retry(upstream: Just(1), retries: nil)

    r.record("compiles", true)
}
