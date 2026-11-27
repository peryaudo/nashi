// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryMap.map(_:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_TryMap_map(_ r: Recorder) {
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
    func use(_ publisher: Publishers.TryMap<PassthroughSubject<Int, Oops>, String>) {
        let fused: Publishers.TryMap<PassthroughSubject<Int, Oops>, Int> = publisher.map { y in y.count }
        _ = fused
    }
    r.record("compiles", true)
}
