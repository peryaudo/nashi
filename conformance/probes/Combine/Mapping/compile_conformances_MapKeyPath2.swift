// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MapKeyPath2 is a Publisher with the documented output and failure types.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_conformances_MapKeyPath2(_ r: Recorder) {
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
    func publisher<P: Publisher>(_: P.Type) where P.Output == (Int, String), P.Failure == Oops {}
    publisher(Publishers.MapKeyPath2<PassthroughSubject<Roll, Oops>, Int, String>.self)
    let output: Publishers.MapKeyPath2<PassthroughSubject<Roll, Oops>, Int, String>.Output.Type = ((Int, String)).self
    _ = output
    let failure: Publishers.MapKeyPath2<PassthroughSubject<Roll, Oops>, Int, String>.Failure.Type = (Oops).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.MapKeyPath2<PassthroughSubject<Roll, Oops>, Int, String>, _ subscriber: S) where S.Input == (Int, String), S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
