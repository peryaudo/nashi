// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.flatMap(maxPublishers:_:) where the receiver never fails and the inner publisher can returns Publishers.FlatMap of the inner publisher and SetFailureType over the receiver (iOS 14).
import Combine
import ProbeKit

func probe_Combine_Flattening_compile_Publisher_flat_map_upstream_never(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Never>) {
        let plain: Publishers.FlatMap<PassthroughSubject<String, Oops>, Publishers.SetFailureType<PassthroughSubject<Int, Never>, Oops>> = upstream.flatMap { _ in PassthroughSubject<String, Oops>() }
        let limited: Publishers.FlatMap<PassthroughSubject<String, Oops>, Publishers.SetFailureType<PassthroughSubject<Int, Never>, Oops>> = upstream.flatMap(maxPublishers: .max(1)) { _ in PassthroughSubject<String, Oops>() }
        _ = (plain, limited)
    }
    func generic<U: Publisher, P: Publisher>(_ upstream: U, _ transform: @escaping (U.Output) -> P) -> Publishers.FlatMap<P, Publishers.SetFailureType<U, P.Failure>> where U.Failure == Never, P.Failure == Oops { upstream.flatMap(transform) }
    r.record("compiles", true)
}
