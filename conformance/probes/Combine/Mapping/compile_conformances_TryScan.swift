// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryScan is a Publisher with the documented output and failure types.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_conformances_TryScan(_ r: Recorder) {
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
    func publisher<P: Publisher>(_: P.Type) where P.Output == String, P.Failure == any Error {}
    publisher(Publishers.TryScan<PassthroughSubject<Int, Oops>, String>.self)
    let failure: Publishers.TryScan<PassthroughSubject<Int, Oops>, String>.Failure.Type = (any Error).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.TryScan<PassthroughSubject<Int, Oops>, String>, _ subscriber: S) where S.Input == String, S.Failure == any Error {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
