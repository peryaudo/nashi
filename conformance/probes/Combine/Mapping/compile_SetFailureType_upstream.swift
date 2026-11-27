// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.SetFailureType.upstream has the documented type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_SetFailureType_upstream(_ r: Recorder) {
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
    let get: (Publishers.SetFailureType<PassthroughSubject<Int, Never>, Oops>) -> PassthroughSubject<Int, Never> = { $0.upstream }
    _ = get
    r.record("compiles", true)
}
