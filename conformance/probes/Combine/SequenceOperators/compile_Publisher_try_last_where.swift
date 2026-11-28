// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.tryLast(where:) takes an escaping closure that can throw and returns Publishers.TryLastWhere over the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_try_last_where(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.TryLastWhere<PassthroughSubject<Int, Oops>> = upstream.tryLast { x in x > 0 }
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ predicate: @escaping (P.Output) throws -> Bool) -> Publishers.TryLastWhere<P> { upstream.tryLast(where: predicate) }
    r.record("compiles", true)
}
