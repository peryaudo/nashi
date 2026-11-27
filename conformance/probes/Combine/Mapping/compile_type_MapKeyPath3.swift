// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.MapKeyPath3 with its generic parameters.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_type_MapKeyPath3(_ r: Recorder) {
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
    func generic<U: Publisher, A, B, C>(_: U.Type, _: A.Type, _: B.Type, _: C.Type) -> Int { size(Publishers.MapKeyPath3<U, A, B, C>.self) }
    _ = generic(Just<Roll>.self, Int.self, String.self, Bool.self) >= 0
    r.record("compiles", true)
}
