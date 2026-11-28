// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.AssertNoFailure is a Publisher whose Output is the upstream's and whose Failure is Never, with receive(subscriber:).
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

    typealias T = Publishers.AssertNoFailure<PassthroughSubject<Int, Oops>>
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == Never {}
    publisher(T.self)
    let output: T.Output.Type = Int.self
    let failure: T.Failure.Type = Never.self
    _ = (output, failure)
    func attach<S: Subscriber>(_ publisher: T, _ subscriber: S) where S.Input == Int, S.Failure == Never {
        publisher.receive(subscriber: subscriber)
    }

    r.record("compiles", true)
}
