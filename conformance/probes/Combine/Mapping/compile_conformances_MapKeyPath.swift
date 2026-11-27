// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MapKeyPath is a Publisher with the documented output and failure types.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_conformances_MapKeyPath(_ r: Recorder) {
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
    func publisher<P: Publisher>(_: P.Type) where P.Output == Int, P.Failure == Oops {}
    publisher(Publishers.MapKeyPath<PassthroughSubject<Roll, Oops>, Int>.self)
    let failure: Publishers.MapKeyPath<PassthroughSubject<Roll, Oops>, Int>.Failure.Type = (Oops).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.MapKeyPath<PassthroughSubject<Roll, Oops>, Int>, _ subscriber: S) where S.Input == Int, S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
