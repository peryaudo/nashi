// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.ReplaceError is a Publisher with the documented output and failure types, and Equatable where its upstream and the output are.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_conformances_ReplaceError(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == Never {}
    publisher(Publishers.ReplaceError<PassthroughSubject<Int, Oops>>.self)
    let output: Publishers.ReplaceError<PassthroughSubject<Int, Oops>>.Output.Type = (Int).self
    _ = output
    let failure: Publishers.ReplaceError<PassthroughSubject<Int, Oops>>.Failure.Type = (Never).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.ReplaceError<PassthroughSubject<Int, Oops>>, _ subscriber: S) where S.Input == Int, S.Failure == Never {
        publisher.receive(subscriber: subscriber)
    }
    func equatable<T: Equatable>(_: T.Type) {}
    equatable(Publishers.ReplaceError<Just<Int>>.self)
    r.record("compiles", true)
}
