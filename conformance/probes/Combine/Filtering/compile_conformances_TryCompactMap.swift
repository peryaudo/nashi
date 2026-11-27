// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryCompactMap is a Publisher with the documented output and failure types.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_conformances_TryCompactMap(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == String, P.Failure == any Error {}
    publisher(Publishers.TryCompactMap<PassthroughSubject<Int, Oops>, String>.self)
    let output: Publishers.TryCompactMap<PassthroughSubject<Int, Oops>, String>.Output.Type = (String).self
    _ = output
    let failure: Publishers.TryCompactMap<PassthroughSubject<Int, Oops>, String>.Failure.Type = (any Error).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.TryCompactMap<PassthroughSubject<Int, Oops>, String>, _ subscriber: S) where S.Input == String, S.Failure == any Error {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
