// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.drop(while:) takes an escaping closure to Bool and returns Publishers.DropWhile over the receiver.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_Publisher_drop_while(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.DropWhile<PassthroughSubject<Int, Oops>> = upstream.drop { x in x > 0 }
        _ = publisher
    }
    func generic<P: Publisher>(_ upstream: P, _ predicate: @escaping (P.Output) -> Bool) -> Publishers.DropWhile<P> { upstream.drop(while: predicate) }
    r.record("compiles", true)
}
