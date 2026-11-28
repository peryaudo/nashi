// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryComparison is a Publisher with the documented output and failure types.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_conformances_TryComparison(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == any Error {}
    publisher(Publishers.TryComparison<PassthroughSubject<Int, Oops>>.self)
    let output: Publishers.TryComparison<PassthroughSubject<Int, Oops>>.Output.Type = (Int).self
    _ = output
    let failure: Publishers.TryComparison<PassthroughSubject<Int, Oops>>.Failure.Type = (any Error).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.TryComparison<PassthroughSubject<Int, Oops>>, _ subscriber: S) where S.Input == Int, S.Failure == any Error {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
