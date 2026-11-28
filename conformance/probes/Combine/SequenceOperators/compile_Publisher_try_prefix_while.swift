// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.tryPrefix(while:) takes an escaping closure that can throw and returns Publishers.TryPrefixWhile over the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_try_prefix_while(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.TryPrefixWhile<PassthroughSubject<Int, Oops>> = upstream.tryPrefix { x in x > 0 }
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ predicate: @escaping (P.Output) throws -> Bool) -> Publishers.TryPrefixWhile<P> { upstream.tryPrefix(while: predicate) }
    r.record("compiles", true)
}
