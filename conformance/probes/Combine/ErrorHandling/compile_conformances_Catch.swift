// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Catch is a Publisher with the documented Output and Failure, and has receive(subscriber:).
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_conformances_Catch(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == Other {}
    publisher(Publishers.Catch<PassthroughSubject<Int, Oops>, Fail<Int, Other>>.self)
    let output: Publishers.Catch<PassthroughSubject<Int, Oops>, Fail<Int, Other>>.Output.Type = Int.self
    let failure: Publishers.Catch<PassthroughSubject<Int, Oops>, Fail<Int, Other>>.Failure.Type = (Other).self
    _ = (output, failure)
    func attach<S: Subscriber>(_ publisher: Publishers.Catch<PassthroughSubject<Int, Oops>, Fail<Int, Other>>, _ subscriber: S) where S.Input == Int, S.Failure == Other {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
