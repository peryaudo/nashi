// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.tryDrop(while:) takes an escaping closure that can throw and returns Publishers.TryDropWhile over the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_try_drop_while(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.TryDropWhile<PassthroughSubject<Int, Oops>> = upstream.tryDrop { x in x > 0 }
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ predicate: @escaping (P.Output) throws -> Bool) -> Publishers.TryDropWhile<P> { upstream.tryDrop(while: predicate) }
    r.record("compiles", true)
}
