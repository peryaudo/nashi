// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.ContainsWhere is a Publisher with the documented output and failure types.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_conformances_ContainsWhere(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Bool, P.Failure == Oops {}
    publisher(Publishers.ContainsWhere<PassthroughSubject<Int, Oops>>.self)
    let output: Publishers.ContainsWhere<PassthroughSubject<Int, Oops>>.Output.Type = (Bool).self
    _ = output
    let failure: Publishers.ContainsWhere<PassthroughSubject<Int, Oops>>.Failure.Type = (Oops).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.ContainsWhere<PassthroughSubject<Int, Oops>>, _ subscriber: S) where S.Input == Bool, S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
