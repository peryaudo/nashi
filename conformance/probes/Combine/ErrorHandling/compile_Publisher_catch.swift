// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.catch(_:) takes an escaping closure from the receiver's failure to a publisher with the same output and returns Publishers.Catch<Self, P>.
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
        let caught: Publishers.Catch<PassthroughSubject<Int, Oops>, PassthroughSubject<Int, Oops>> = upstream.catch { (_: Oops) in PassthroughSubject<Int, Oops>() }
        _ = caught
    }
    func generic<U: Publisher, P: Publisher>(_ upstream: U, _ handler: @escaping (U.Failure) -> P) -> Publishers.Catch<U, P> where U.Output == P.Output { upstream.catch(handler) }
    _ = use
    r.record("compiles", true)
}
