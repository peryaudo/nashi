// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MapKeyPath2.keyPath1 has the documented type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_MapKeyPath2_keyPath1(_ r: Recorder) {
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
    let get: (Publishers.MapKeyPath2<PassthroughSubject<Roll, Oops>, Int, String>) -> KeyPath<Roll, String> = { $0.keyPath1 }
    _ = get
    r.record("compiles", true)
}
