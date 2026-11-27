// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.IgnoreOutput is a Publisher with the documented output and failure types, and Equatable where its upstream is.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_conformances_IgnoreOutput(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Never, P.Failure == Oops {}
    publisher(Publishers.IgnoreOutput<PassthroughSubject<Int, Oops>>.self)
    let output: Publishers.IgnoreOutput<PassthroughSubject<Int, Oops>>.Output.Type = (Never).self
    _ = output
    let failure: Publishers.IgnoreOutput<PassthroughSubject<Int, Oops>>.Failure.Type = (Oops).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.IgnoreOutput<PassthroughSubject<Int, Oops>>, _ subscriber: S) where S.Input == Never, S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    func equatable<T: Equatable>(_: T.Type) {}
    equatable(Publishers.IgnoreOutput<Just<Int>>.self)
    r.record("compiles", true)
}
