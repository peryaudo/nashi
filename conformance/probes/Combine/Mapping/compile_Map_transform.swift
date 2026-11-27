// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Map.transform has the documented type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_Map_transform(_ r: Recorder) {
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
    let get: (Publishers.Map<PassthroughSubject<Int, Oops>, String>) -> (Int) -> String = { $0.transform }
    _ = get
    r.record("compiles", true)
}
