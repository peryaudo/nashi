// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.catch(_:) with a replacement of the receiver's failure returns Publishers.Catch of the receiver and the replacement, and works generically.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_Publisher_catch(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }

    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let made: Publishers.Catch<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>> = upstream.catch { _ in PassthroughSubject<Int, Oops>() }
        _ = made
    }
    func generic<U: Publisher, P: Publisher>(_ upstream: U, _ handler: @escaping (U.Failure) -> P) -> Publishers.Catch<U, P> where U.Output == P.Output { upstream.catch(handler) }
    _ = generic(Just(1), { _ in Just(2) })

    r.record("compiles", true)
}
