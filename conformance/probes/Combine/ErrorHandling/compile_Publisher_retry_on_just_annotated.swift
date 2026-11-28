// SPDX-License-Identifier: Apache-2.0
// Compile probe: with the result annotated as Publishers.Retry<Just<Int>>, Just(1).retry(1) is the operator of Publisher; the initializer also builds one.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Publisher_retry_on_just_annotated(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    let annotated: Publishers.Retry<Just<Int>> = Just(1).retry(1)
    let made = Publishers.Retry(upstream: Just(1), retries: 1)
    let same: Publishers.Retry<Just<Int>> = made
    _ = (annotated, same)
    r.record("compiles", true)
}
