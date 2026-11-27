// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Map.tryMap(_:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_Map_try_map(_ r: Recorder) {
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
    func use(_ publisher: Publishers.Map<PassthroughSubject<Int, Oops>, String>) {
        let fused: Publishers.TryMap<PassthroughSubject<Int, Oops>, Int> = publisher.tryMap { y in if y.isEmpty { throw Oops.boom }; return y.count }
        _ = fused
    }
    r.record("compiles", true)
}
