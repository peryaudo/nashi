// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MapKeyPath3.keyPath0 has the documented type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_MapKeyPath3_keyPath0(_ r: Recorder) {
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
    let get: (Publishers.MapKeyPath3<PassthroughSubject<Roll, Oops>, Int, String, Bool>) -> KeyPath<Roll, Int> = { $0.keyPath0 }
    _ = get
    r.record("compiles", true)
}
