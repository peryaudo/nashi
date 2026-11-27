// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.SetFailureType is a Publisher with the documented output and failure types, and Equatable when its upstream is.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_conformances_SetFailureType(_ r: Recorder) {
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
    publisher(Publishers.SetFailureType<PassthroughSubject<Int, Never>, Oops>.self)
    let output: Publishers.SetFailureType<PassthroughSubject<Int, Never>, Oops>.Output.Type = (Int).self
    _ = output
    func attach<S: Subscriber>(_ publisher: Publishers.SetFailureType<PassthroughSubject<Int, Never>, Oops>, _ subscriber: S) where S.Input == Int, S.Failure == Oops {
        publisher.receive(subscriber: subscriber)
    }
    func equatable<T: Equatable>(_: T.Type) {}
    equatable(Publishers.SetFailureType<Just<Int>, Oops>.self)
    r.record("compiles", true)
}
