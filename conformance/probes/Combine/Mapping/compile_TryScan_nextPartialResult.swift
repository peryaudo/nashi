// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryScan.nextPartialResult has the documented type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_TryScan_nextPartialResult(_ r: Recorder) {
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
    let get: (Publishers.TryScan<PassthroughSubject<Int, Oops>, String>) -> (String, Int) throws -> String = { $0.nextPartialResult }
    _ = get
    r.record("compiles", true)
}
