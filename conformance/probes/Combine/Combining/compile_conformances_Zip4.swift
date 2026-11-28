// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Zip4 is a Publisher with the documented output and failure types, and Equatable where its publishers are.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_conformances_Zip4(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == (Int, String, Int, String), P.Failure == Oops {}
    publisher(Publishers.Zip4<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>.self)
    let output: Publishers.Zip4<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>.Output.Type = ((Int, String, Int, String)).self
    _ = output
    let failure: Publishers.Zip4<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>.Failure.Type = Oops.self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.Zip4<PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>, PassthroughSubject<String, Oops>>, _ subscriber: S) where S.Input == (Int, String, Int, String), S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    func equatable<T: Equatable>(_: T.Type) {}
    equatable(Publishers.Zip4<Just<Int>, Just<String>, Just<Int>, Just<String>>.self)
    r.record("compiles", true)
}
