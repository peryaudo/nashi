// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.DropUntilOutput is a Publisher with the documented output and failure types, and Equatable where its two publishers are.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_conformances_DropUntilOutput(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == Oops {}
    publisher(Publishers.DropUntilOutput<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>.self)
    let output: Publishers.DropUntilOutput<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>.Output.Type = (Int).self
    _ = output
    let failure: Publishers.DropUntilOutput<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>.Failure.Type = (Oops).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.DropUntilOutput<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>, _ subscriber: S) where S.Input == Int, S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    func equatable<T: Equatable>(_: T.Type) {}
    equatable(Publishers.DropUntilOutput<Just<Int>, Just<String>>.self)
    r.record("compiles", true)
}
