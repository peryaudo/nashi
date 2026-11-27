// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MapKeyPath.keyPath has the documented type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_MapKeyPath_keyPath(_ r: Recorder) {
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
    let get: (Publishers.MapKeyPath<PassthroughSubject<Roll, Oops>, Int>) -> KeyPath<Roll, Int> = { $0.keyPath }
    _ = get
    r.record("compiles", true)
}
