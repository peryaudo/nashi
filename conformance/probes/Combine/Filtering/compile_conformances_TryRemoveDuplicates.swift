// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryRemoveDuplicates is a Publisher with the documented output and failure types.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_conformances_TryRemoveDuplicates(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == any Error {}
    publisher(Publishers.TryRemoveDuplicates<PassthroughSubject<Int, Oops>>.self)
    let output: Publishers.TryRemoveDuplicates<PassthroughSubject<Int, Oops>>.Output.Type = (Int).self
    _ = output
    let failure: Publishers.TryRemoveDuplicates<PassthroughSubject<Int, Oops>>.Failure.Type = (any Error).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.TryRemoveDuplicates<PassthroughSubject<Int, Oops>>, _ subscriber: S) where S.Input == Int, S.Failure == any Error {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
