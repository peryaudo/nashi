// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.flatMap(maxPublishers:_:) where the inner publisher has the failure of the receiver returns Publishers.FlatMap of the inner publisher and the receiver; maxPublishers has a default.
import Combine
import ProbeKit

func probe_Combine_Flattening_compile_Publisher_flat_map(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let plain: Publishers.FlatMap<PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>> = upstream.flatMap { _ in PassthroughSubject<String, Oops>() }
        let limited: Publishers.FlatMap<PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>> = upstream.flatMap(maxPublishers: .max(2)) { _ in PassthroughSubject<String, Oops>() }
        _ = (plain, limited)
    }
    func generic<U: Publisher, P: Publisher>(_ upstream: U, _ transform: @escaping (U.Output) -> P) -> Publishers.FlatMap<P, U> where U.Failure == P.Failure { upstream.flatMap(maxPublishers: .unlimited, transform) }
    r.record("compiles", true)
}
