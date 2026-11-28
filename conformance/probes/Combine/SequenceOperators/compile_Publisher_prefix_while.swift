// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.prefix(while:) takes an escaping closure to Bool and returns Publishers.PrefixWhile over the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_prefix_while(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.PrefixWhile<PassthroughSubject<Int, Oops>> = upstream.prefix { x in x > 0 }
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ predicate: @escaping (P.Output) -> Bool) -> Publishers.PrefixWhile<P> { upstream.prefix(while: predicate) }
    r.record("compiles", true)
}
