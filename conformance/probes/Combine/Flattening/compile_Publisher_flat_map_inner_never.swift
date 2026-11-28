// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.flatMap(maxPublishers:_:) where the inner publisher never fails and the receiver can returns Publishers.FlatMap of SetFailureType over the inner publisher and the receiver (iOS 14).
import Combine
import ProbeKit

func probe_Combine_Flattening_compile_Publisher_flat_map_inner_never(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let plain: Publishers.FlatMap<Publishers.SetFailureType<Just<String>, Oops>, PassthroughSubject<Int, Oops>> = upstream.flatMap { Just(String($0)) }
        let limited: Publishers.FlatMap<Publishers.SetFailureType<Just<String>, Oops>, PassthroughSubject<Int, Oops>> = upstream.flatMap(maxPublishers: .max(1)) { Just(String($0)) }
        _ = (plain, limited)
    }
    func generic<U: Publisher, P: Publisher>(_ upstream: U, _ transform: @escaping (U.Output) -> P) -> Publishers.FlatMap<Publishers.SetFailureType<P, U.Failure>, U> where P.Failure == Never, U.Failure == Oops { upstream.flatMap(transform) }
    r.record("compiles", true)
}
