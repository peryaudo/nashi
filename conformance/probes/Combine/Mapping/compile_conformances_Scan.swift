// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Scan is a Publisher with the documented output and failure types.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_conformances_Scan(_ r: Recorder) {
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
    func publisher<P: Publisher>(_: P.Type) where P.Output == String, P.Failure == Oops {}
    publisher(Publishers.Scan<PassthroughSubject<Int, Oops>, String>.self)
    let failure: Publishers.Scan<PassthroughSubject<Int, Oops>, String>.Failure.Type = (Oops).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.Scan<PassthroughSubject<Int, Oops>, String>, _ subscriber: S) where S.Input == String, S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
