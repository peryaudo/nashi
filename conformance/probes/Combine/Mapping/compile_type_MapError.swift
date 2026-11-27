// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.MapError with its generic parameters.
import Combine
import ProbeKit

func probe_Combine_Mapping_compile_type_MapError(_ r: Recorder) {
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
    func generic<U: Publisher, F: Error>(_: U.Type, _: F.Type) -> Int { size(Publishers.MapError<U, F>.self) }
    _ = generic(Just<Int>.self, Oops.self) >= 0
    r.record("compiles", true)
}
