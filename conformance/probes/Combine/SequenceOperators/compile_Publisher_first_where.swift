// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.first(where:) takes an escaping closure to Bool and returns Publishers.FirstWhere over the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_first_where(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.FirstWhere<PassthroughSubject<Int, Oops>> = upstream.first { x in x > 0 }
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ predicate: @escaping (P.Output) -> Bool) -> Publishers.FirstWhere<P> { upstream.first(where: predicate) }
    r.record("compiles", true)
}
