// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryCatch is a Publisher whose Output is the upstream's and whose Failure is any Error, with receive(subscriber:).
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_conformances_TryCatch(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }

    typealias T = Publishers.TryCatch<PassthroughSubject<Int, Oops>, Fail<Int, Other>>
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == any Error {}
    publisher(T.self)
    let output: T.Output.Type = Int.self
    let failure: T.Failure.Type = (any Error).self
    _ = (output, failure)
    func attach<S: Subscriber>(_ publisher: T, _ subscriber: S) where S.Input == Int, S.Failure == any Error {
        publisher.receive(subscriber: subscriber)
    }

    r.record("compiles", true)
}
