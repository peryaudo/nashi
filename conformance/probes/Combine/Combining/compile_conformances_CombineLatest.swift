// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.CombineLatest is a Publisher with the documented output and failure types, and Equatable where its publishers are.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_conformances_CombineLatest(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == (Int, String), P.Failure == Oops {}
    publisher(Publishers.CombineLatest<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>.self)
    let output: Publishers.CombineLatest<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>.Output.Type = ((Int, String)).self
    _ = output
    let failure: Publishers.CombineLatest<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>.Failure.Type = Oops.self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.CombineLatest<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>, _ subscriber: S) where S.Input == (Int, String), S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    func equatable<T: Equatable>(_: T.Type) {}
    equatable(Publishers.CombineLatest<Just<Int>, Just<String>>.self)
    r.record("compiles", true)
}
