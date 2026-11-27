// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.TryScan with its generic parameters.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_type_TryScan(_ r: Recorder) {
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
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<U: Publisher, O>(_: U.Type, _: O.Type) -> Int { size(Publishers.TryScan<U, O>.self) }
    _ = generic(Just<Int>.self, String.self) >= 0
    r.record("compiles", true)
}
