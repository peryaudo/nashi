// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryScan.init(upstream:initialResult:nextPartialResult:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_TryScan_init(_ r: Recorder) {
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
    let make: (PassthroughSubject<Int, Oops>, String, @escaping (String, Int) throws -> String) -> Publishers.TryScan<PassthroughSubject<Int, Oops>, String> = Publishers.TryScan<PassthroughSubject<Int, Oops>, String>.init(upstream:initialResult:nextPartialResult:)
    _ = make
    r.record("compiles", true)
}
