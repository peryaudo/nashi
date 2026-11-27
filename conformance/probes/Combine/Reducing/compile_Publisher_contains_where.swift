// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.contains(where:) takes an escaping closure of an element to Bool and returns Publishers.ContainsWhere over the receiver.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_Publisher_contains_where(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.ContainsWhere<PassthroughSubject<Int, Oops>> = upstream.contains(where: { $0 > 3 })
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ predicate: @escaping (P.Output) -> Bool) -> Publishers.ContainsWhere<P> { upstream.contains(where: predicate) }
    r.record("compiles", true)
}
