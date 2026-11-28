// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.FlatMap is a Publisher whose Output is the inner publisher's and whose Failure is the upstream's, with receive(subscriber:).
import Combine
import ProbeKit

func probe_Combine_Flattening_compile_conformances_FlatMap(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == String, P.Failure == Oops {}
    publisher(Publishers.FlatMap<PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>>.self)
    let output: Publishers.FlatMap<PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>>.Output.Type = String.self
    _ = output
    let failure: Publishers.FlatMap<PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>>.Failure.Type = Oops.self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.FlatMap<PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>>, _ subscriber: S) where S.Input == String, S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
