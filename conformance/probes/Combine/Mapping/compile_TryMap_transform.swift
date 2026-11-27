// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryMap.transform has the documented type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_TryMap_transform(_ r: Recorder) {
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
    let get: (Publishers.TryMap<PassthroughSubject<Int, Oops>, String>) -> (Int) throws -> String = { $0.transform }
    _ = get
    r.record("compiles", true)
}
