// SPDX-License-Identifier: Apache-2.0
// Compile probe: Just.retry(_:) takes an Int and returns Just<Output>, for any output type.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Just_retry(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    let retried: Just<Int> = Just(1).retry(1)
    let method: (Int) -> Just<Int> = Just(1).retry
    let text: Just<String> = Just("a").retry(0)
    func generic<T>(_ just: Just<T>) -> Just<T> { just.retry(3) }
    _ = (retried, method, text)
    r.record("compiles", true)
}
