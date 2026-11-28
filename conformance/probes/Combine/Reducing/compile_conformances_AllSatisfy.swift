// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.AllSatisfy is a Publisher with the documented output and failure types.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_conformances_AllSatisfy(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Bool, P.Failure == Oops {}
    publisher(Publishers.AllSatisfy<PassthroughSubject<Int, Oops>>.self)
    let output: Publishers.AllSatisfy<PassthroughSubject<Int, Oops>>.Output.Type = (Bool).self
    _ = output
    let failure: Publishers.AllSatisfy<PassthroughSubject<Int, Oops>>.Failure.Type = (Oops).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.AllSatisfy<PassthroughSubject<Int, Oops>>, _ subscriber: S) where S.Input == Bool, S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
