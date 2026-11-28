// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.retry(_:) takes an Int and returns Publishers.Retry of the receiver, keeping its output and failure.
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
        let made: Publishers.Retry<PassthroughSubject<Int, Oops>> = upstream.retry(3)
        func same<P: Publisher>(_: P) where P.Output == Int, P.Failure == Oops {}
        same(made)
    }
    let method: (PassthroughSubject<Int, Oops>) -> (Int) -> Publishers.Retry<PassthroughSubject<Int, Oops>> = { upstream in { upstream.retry($0) } }
    _ = method
    func generic<U: Publisher>(_ upstream: U) -> Publishers.Retry<U> { upstream.retry(1) }
    _ = generic(Just(1))

    r.record("compiles", true)
}
