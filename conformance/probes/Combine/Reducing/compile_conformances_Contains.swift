// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Contains is a Publisher with the documented output and failure types, and Equatable where its upstream is.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_conformances_Contains(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Bool, P.Failure == Oops {}
    publisher(Publishers.Contains<PassthroughSubject<Int, Oops>>.self)
    let output: Publishers.Contains<PassthroughSubject<Int, Oops>>.Output.Type = (Bool).self
    _ = output
    let failure: Publishers.Contains<PassthroughSubject<Int, Oops>>.Failure.Type = (Oops).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.Contains<PassthroughSubject<Int, Oops>>, _ subscriber: S) where S.Input == Bool, S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    func equatable<T: Equatable>(_: T.Type) {}
    equatable(Publishers.Contains<Just<Int>>.self)
    r.record("compiles", true)
}
