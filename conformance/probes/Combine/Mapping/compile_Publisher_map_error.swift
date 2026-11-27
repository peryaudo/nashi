// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.mapError(_:) takes an escaping closure from the failure to another error and returns Publishers.MapError over the receiver.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_Publisher_map_error(_ r: Recorder) {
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
    func use(_ upstream: PassthroughSubject<Int, Oops>) {
        let publisher: Publishers.MapError<PassthroughSubject<Int, Oops>, Other> = upstream.mapError { e in e == .boom ? Other.fromBoom : Other.fromBang }
        _ = publisher
    }
    r.record("compiles", true)
}
