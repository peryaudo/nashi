// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.FirstWhere is a Publisher with the documented output and failure types.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_conformances_FirstWhere(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == Oops {}
    publisher(Publishers.FirstWhere<PassthroughSubject<Int, Oops>>.self)
    let output: Publishers.FirstWhere<PassthroughSubject<Int, Oops>>.Output.Type = (Int).self
    _ = output
    let failure: Publishers.FirstWhere<PassthroughSubject<Int, Oops>>.Failure.Type = (Oops).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.FirstWhere<PassthroughSubject<Int, Oops>>, _ subscriber: S) where S.Input == Int, S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
