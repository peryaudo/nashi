// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.First is a Publisher with the documented output and failure types, and Equatable where its upstream is.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_conformances_First(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == Oops {}
    publisher(Publishers.First<PassthroughSubject<Int, Oops>>.self)
    let output: Publishers.First<PassthroughSubject<Int, Oops>>.Output.Type = (Int).self
    _ = output
    let failure: Publishers.First<PassthroughSubject<Int, Oops>>.Failure.Type = (Oops).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.First<PassthroughSubject<Int, Oops>>, _ subscriber: S) where S.Input == Int, S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    func equatable<T: Equatable>(_: T.Type) {}
    equatable(Publishers.First<Just<Int>>.self)
    r.record("compiles", true)
}
