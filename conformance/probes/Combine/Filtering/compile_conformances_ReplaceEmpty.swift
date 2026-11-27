// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.ReplaceEmpty is a Publisher with the documented output and failure types, and Equatable where its upstream and the output are.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_conformances_ReplaceEmpty(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == Oops {}
    publisher(Publishers.ReplaceEmpty<PassthroughSubject<Int, Oops>>.self)
    let output: Publishers.ReplaceEmpty<PassthroughSubject<Int, Oops>>.Output.Type = (Int).self
    _ = output
    let failure: Publishers.ReplaceEmpty<PassthroughSubject<Int, Oops>>.Failure.Type = (Oops).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.ReplaceEmpty<PassthroughSubject<Int, Oops>>, _ subscriber: S) where S.Input == Int, S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    func equatable<T: Equatable>(_: T.Type) {}
    equatable(Publishers.ReplaceEmpty<Just<Int>>.self)
    r.record("compiles", true)
}
