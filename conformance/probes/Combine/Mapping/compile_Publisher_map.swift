// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.map(_:) takes an escaping closure and returns Publishers.Map over the receiver.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_Publisher_map(_ r: Recorder) {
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
        let publisher: Publishers.Map<PassthroughSubject<Int, Oops>, String> = upstream.map { x in "n\(x)" }
        _ = publisher
    }
    r.record("compiles", true)
}
