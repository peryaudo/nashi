// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.TryCompactMap with its generic parameters.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_type_TryCompactMap(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<U: Publisher, O>(_: U.Type, _: O.Type) -> Int { size(Publishers.TryCompactMap<U, O>.self) }
    _ = generic(Just<Int>.self, String.self) >= 0
    r.record("compiles", true)
}
