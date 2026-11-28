// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.retry(_:) takes an Int and returns Publishers.Retry<Self>, which keeps the output and failure of the receiver.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Publisher_retry(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let retried: Publishers.Retry<PassthroughSubject<Int, Oops>> = upstream.retry(2)
        let output: Publishers.Retry<PassthroughSubject<Int, Oops>>.Output.Type = Int.self
        let failure: Publishers.Retry<PassthroughSubject<Int, Oops>>.Failure.Type = Oops.self
        _ = (retried, output, failure)
    }
    func generic<U: Publisher>(_ upstream: U, _ count: Int) -> Publishers.Retry<U> { upstream.retry(count) }
    let sequence: Publishers.Retry<Publishers.Sequence<[Int], Never>> = [1, 2].publisher.retry(1)
    _ = (use, sequence)
    r.record("compiles", true)
}
