// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MapError is a Publisher with the documented output and failure types.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_conformances_MapError(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    enum Other: Error, Equatable {
        case fromBoom
        case fromBang
    }
    struct Roll {
        let die: Int
        let name: String
        let up: Bool
    }
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == Other {}
    publisher(Publishers.MapError<PassthroughSubject<Int, Oops>, Other>.self)
    let output: Publishers.MapError<PassthroughSubject<Int, Oops>, Other>.Output.Type = (Int).self
    _ = output
    func attach<S: Subscriber>(_ publisher: Publishers.MapError<PassthroughSubject<Int, Oops>, Other>, _ subscriber: S) where S.Input == Int, S.Failure == Other {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
