// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Map.init(upstream:transform:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_Map_init(_ r: Recorder) {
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
    let make: (PassthroughSubject<Int, Oops>, @escaping (Int) -> String) -> Publishers.Map<PassthroughSubject<Int, Oops>, String> = Publishers.Map<PassthroughSubject<Int, Oops>, String>.init(upstream:transform:)
    _ = make
    r.record("compiles", true)
}
