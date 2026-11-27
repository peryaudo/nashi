// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MapKeyPath3 is a Publisher with the documented output and failure types.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_conformances_MapKeyPath3(_ r: Recorder) {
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
    func publisher<P: Publisher>(_: P.Type) where P.Output == (Int, String, Bool), P.Failure == Oops {}
    publisher(Publishers.MapKeyPath3<PassthroughSubject<Roll, Oops>, Int, String, Bool>.self)
    let output: Publishers.MapKeyPath3<PassthroughSubject<Roll, Oops>, Int, String, Bool>.Output.Type = ((Int, String, Bool)).self
    _ = output
    let failure: Publishers.MapKeyPath3<PassthroughSubject<Roll, Oops>, Int, String, Bool>.Failure.Type = (Oops).self
    _ = failure
    func attach<S: Subscriber>(_ publisher: Publishers.MapKeyPath3<PassthroughSubject<Roll, Oops>, Int, String, Bool>, _ subscriber: S) where S.Input == (Int, String, Bool), S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    r.record("compiles", true)
}
