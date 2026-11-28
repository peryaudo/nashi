// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.SwitchToLatest is a Publisher whose Output and Failure are the inner publisher's, with receive(subscriber:).
import Combine
import ProbeKit

func probe_Combine_Flattening_compile_conformances_SwitchToLatest(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == String, P.Failure == Oops {}
    publisher(Publishers.SwitchToLatest<PassthroughSubject<String, Oops>, PassthroughSubject<PassthroughSubject<String, Oops>, Oops>>.self)
    let output: Publishers.SwitchToLatest<PassthroughSubject<String, Oops>, PassthroughSubject<PassthroughSubject<String, Oops>, Oops>>.Output.Type = String.self
    _ = output
    let failure: Publishers.SwitchToLatest<PassthroughSubject<String, Oops>, PassthroughSubject<PassthroughSubject<String, Oops>, Oops>>.Failure.Type = Oops.self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.SwitchToLatest<PassthroughSubject<String, Oops>, PassthroughSubject<PassthroughSubject<String, Oops>, Oops>>, _ subscriber: S) where S.Input == String, S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
