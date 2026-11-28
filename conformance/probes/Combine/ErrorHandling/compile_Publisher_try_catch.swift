// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.tryCatch(_:) with a throwing closure returns Publishers.TryCatch of the receiver and the replacement, and works generically.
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
        let made: Publishers.TryCatch<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>> = upstream.tryCatch { error in
            if error == .a { throw Other.x }
            return PassthroughSubject<Int, Oops>()
        }
        _ = made
    }
    func generic<U: Publisher, P: Publisher>(_ upstream: U, _ handler: @escaping (U.Failure) throws -> P) -> Publishers.TryCatch<U, P> where U.Output == P.Output { upstream.tryCatch(handler) }
    _ = generic(Just(1), { _ in Just(2) })

    r.record("compiles", true)
}
