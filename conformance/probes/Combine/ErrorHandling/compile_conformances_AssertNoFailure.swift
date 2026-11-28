// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.AssertNoFailure is a Publisher with the documented Output and Failure, and has receive(subscriber:).
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_conformances_AssertNoFailure(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == Never {}
    publisher(Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>>.self)
    let output: Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>>.Output.Type = Int.self
    let failure: Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>>.Failure.Type = (Never).self
    _ = (output, failure)
    func attach<S: Subscriber>(_ publisher: Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>>, _ subscriber: S) where S.Input == Int, S.Failure == Never {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
