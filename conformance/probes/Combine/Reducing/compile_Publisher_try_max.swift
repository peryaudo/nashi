// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.tryMax(by:) takes an escaping closure of two elements to Bool that can throw and returns Publishers.TryComparison over the receiver.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_try_max(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.TryComparison<PassthroughSubject<Int, Oops>> = upstream.tryMax(by: { a, b in if a < 0 { throw Oops.boom }; return a < b })
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ order: @escaping (P.Output, P.Output) throws -> Bool) -> Publishers.TryComparison<P> { upstream.tryMax(by: order) }
    r.record("compiles", true)
}
