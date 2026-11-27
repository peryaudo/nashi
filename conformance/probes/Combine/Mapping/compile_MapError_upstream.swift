// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MapError.upstream has the documented type.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_MapError_upstream(_ r: Recorder) {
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
    let get: (Publishers.MapError<PassthroughSubject<Int, Oops>, Other>) -> PassthroughSubject<Int, Oops> = { $0.upstream }
    _ = get
    r.record("compiles", true)
}
