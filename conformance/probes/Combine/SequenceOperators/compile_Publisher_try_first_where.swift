// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.tryFirst(where:) takes an escaping closure that can throw and returns Publishers.TryFirstWhere over the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_try_first_where(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.TryFirstWhere<PassthroughSubject<Int, Oops>> = upstream.tryFirst { x in x > 0 }
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ predicate: @escaping (P.Output) throws -> Bool) -> Publishers.TryFirstWhere<P> { upstream.tryFirst(where: predicate) }
    r.record("compiles", true)
}
