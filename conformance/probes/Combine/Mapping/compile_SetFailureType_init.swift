// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.SetFailureType.init(upstream:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_SetFailureType_init(_ r: Recorder) {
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
    let make: (PassthroughSubject<Int, Never>) -> Publishers.SetFailureType<PassthroughSubject<Int, Never>, Oops> = Publishers.SetFailureType<PassthroughSubject<Int, Never>, Oops>.init(upstream:)
    _ = make
    r.record("compiles", true)
}
