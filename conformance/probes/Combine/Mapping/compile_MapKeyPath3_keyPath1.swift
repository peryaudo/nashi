// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MapKeyPath3.keyPath1 has the documented type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_MapKeyPath3_keyPath1(_ r: Recorder) {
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
    let get: (Publishers.MapKeyPath3<PassthroughSubject<Roll, Oops>, Int, String, Bool>) -> KeyPath<Roll, String> = { $0.keyPath1 }
    _ = get
    r.record("compiles", true)
}
