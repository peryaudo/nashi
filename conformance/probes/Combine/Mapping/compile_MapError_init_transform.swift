// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MapError.init(upstream:transform:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_MapError_init_transform(_ r: Recorder) {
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
    let make: (PassthroughSubject<Int, Oops>, @escaping (Oops) -> Other) -> Publishers.MapError<PassthroughSubject<Int, Oops>, Other> = Publishers.MapError<PassthroughSubject<Int, Oops>, Other>.init(upstream:transform:)
    _ = make
    r.record("compiles", true)
}
