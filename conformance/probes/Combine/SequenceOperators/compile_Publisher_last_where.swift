// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.last(where:) takes an escaping closure to Bool and returns Publishers.LastWhere over the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_last_where(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.LastWhere<PassthroughSubject<Int, Oops>> = upstream.last { x in x > 0 }
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ predicate: @escaping (P.Output) -> Bool) -> Publishers.LastWhere<P> { upstream.last(where: predicate) }
    r.record("compiles", true)
}
