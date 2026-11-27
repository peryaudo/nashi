// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.SetFailureType.setFailureType(to:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_SetFailureType_set_failure_type(_ r: Recorder) {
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
    func use(_ publisher: Publishers.SetFailureType<PassthroughSubject<Int, Never>, Oops>) {
        let fused: Publishers.SetFailureType<PassthroughSubject<Int, Never>, Other> = publisher.setFailureType(to: Other.self)
        _ = fused
    }
    r.record("compiles", true)
}
