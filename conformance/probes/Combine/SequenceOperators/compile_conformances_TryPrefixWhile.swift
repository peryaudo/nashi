// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryPrefixWhile is a Publisher with the documented output and failure types.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_conformances_TryPrefixWhile(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == any Error {}
    publisher(Publishers.TryPrefixWhile<PassthroughSubject<Int, Oops>>.self)
    let output: Publishers.TryPrefixWhile<PassthroughSubject<Int, Oops>>.Output.Type = (Int).self
    _ = output
    let failure: Publishers.TryPrefixWhile<PassthroughSubject<Int, Oops>>.Failure.Type = (any Error).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.TryPrefixWhile<PassthroughSubject<Int, Oops>>, _ subscriber: S) where S.Input == Int, S.Failure == any Error {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
