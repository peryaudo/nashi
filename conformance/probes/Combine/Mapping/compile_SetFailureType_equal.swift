// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.SetFailureType.==(_:_:) compares two publishers whose upstream is Equatable.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_SetFailureType_equal(_ r: Recorder) {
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
    let equal: (Publishers.SetFailureType<Just<Int>, Oops>, Publishers.SetFailureType<Just<Int>, Oops>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
