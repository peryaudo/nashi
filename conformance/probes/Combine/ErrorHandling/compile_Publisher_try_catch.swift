// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.tryCatch(_:) takes an escaping throwing closure and returns Publishers.TryCatch<Self, P>, whose failure is any Error even when both failures are Never.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Publisher_try_catch(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let caught: Publishers.TryCatch<PassthroughSubject<Int, Oops>, Just<Int>> = upstream.tryCatch { (_: Oops) throws in Just(0) }
        _ = caught
    }
    func generic<U: Publisher, P: Publisher>(_ upstream: U, _ handler: @escaping (U.Failure) throws -> P) -> Publishers.TryCatch<U, P> where U.Output == P.Output { upstream.tryCatch(handler) }
    let both: Publishers.TryCatch<Just<Int>, Just<Int>> = Just(1).tryCatch { _ in Just(2) }
    let failure: Publishers.TryCatch<Just<Int>, Just<Int>>.Failure.Type = (any Error).self
    _ = (use, both, failure)
    r.record("compiles", true)
}
