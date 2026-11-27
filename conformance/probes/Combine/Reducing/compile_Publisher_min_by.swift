// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.min(by:) takes an escaping closure of two elements to Bool and returns Publishers.Comparison over the receiver.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_min_by(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.Comparison<PassthroughSubject<Int, Oops>> = upstream.min(by: { a, b in a < b })
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ order: @escaping (P.Output, P.Output) -> Bool) -> Publishers.Comparison<P> { upstream.min(by: order) }
    r.record("compiles", true)
}
