// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.RemoveDuplicates is a Publisher with the documented output and failure types.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_conformances_RemoveDuplicates(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == Oops {}
    publisher(Publishers.RemoveDuplicates<PassthroughSubject<Int, Oops>>.self)
    let output: Publishers.RemoveDuplicates<PassthroughSubject<Int, Oops>>.Output.Type = (Int).self
    _ = output
    let failure: Publishers.RemoveDuplicates<PassthroughSubject<Int, Oops>>.Failure.Type = (Oops).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.RemoveDuplicates<PassthroughSubject<Int, Oops>>, _ subscriber: S) where S.Input == Int, S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
