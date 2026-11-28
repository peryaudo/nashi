// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryContainsWhere is a Publisher with the documented output and failure types.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_conformances_TryContainsWhere(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Bool, P.Failure == any Error {}
    publisher(Publishers.TryContainsWhere<PassthroughSubject<Int, Oops>>.self)
    let output: Publishers.TryContainsWhere<PassthroughSubject<Int, Oops>>.Output.Type = (Bool).self
    _ = output
    let failure: Publishers.TryContainsWhere<PassthroughSubject<Int, Oops>>.Failure.Type = (any Error).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.TryContainsWhere<PassthroughSubject<Int, Oops>>, _ subscriber: S) where S.Input == Bool, S.Failure == any Error {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
