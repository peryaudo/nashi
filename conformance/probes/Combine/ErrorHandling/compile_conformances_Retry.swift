// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Retry is a Publisher whose Output and Failure are the upstream's, with receive(subscriber:).
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_conformances_Retry(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }

    typealias T = Publishers.Retry<PassthroughSubject<Int, Oops>>
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == Oops {}
    publisher(T.self)
    let output: T.Output.Type = Int.self
    let failure: T.Failure.Type = Oops.self
    _ = (output, failure)
    func attach<S: Subscriber>(_ publisher: T, _ subscriber: S) where S.Input == Int, S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }

    r.record("compiles", true)
}
