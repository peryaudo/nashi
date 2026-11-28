// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.DropWhile is a Publisher with the documented output and failure types.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_conformances_DropWhile(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == Oops {}
    publisher(Publishers.DropWhile<PassthroughSubject<Int, Oops>>.self)
    let output: Publishers.DropWhile<PassthroughSubject<Int, Oops>>.Output.Type = (Int).self
    _ = output
    let failure: Publishers.DropWhile<PassthroughSubject<Int, Oops>>.Failure.Type = (Oops).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.DropWhile<PassthroughSubject<Int, Oops>>, _ subscriber: S) where S.Input == Int, S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
