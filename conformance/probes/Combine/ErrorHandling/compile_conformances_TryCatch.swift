// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryCatch is a Publisher with the documented Output and Failure, and has receive(subscriber:).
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
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == any Error {}
    publisher(Publishers.TryCatch<PassthroughSubject<Int, Oops>, Fail<Int, Other>>.self)
    let output: Publishers.TryCatch<PassthroughSubject<Int, Oops>, Fail<Int, Other>>.Output.Type = Int.self
    let failure: Publishers.TryCatch<PassthroughSubject<Int, Oops>, Fail<Int, Other>>.Failure.Type = (any Error).self
    _ = (output, failure)
    func attach<S: Subscriber>(_ publisher: Publishers.TryCatch<PassthroughSubject<Int, Oops>, Fail<Int, Other>>, _ subscriber: S) where S.Input == Int, S.Failure == any Error {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
