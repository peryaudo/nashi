// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Retry.init(upstream:retries:) takes the upstream and an Int?, so nil is accepted.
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
    let make: (Just<Int>, Int?) -> Publishers.Retry<Just<Int>> = Publishers.Retry.init(upstream:retries:)
    let none = Publishers.Retry(upstream: Just(1), retries: nil)
    _ = (make, none)
    r.record("compiles", true)
}
