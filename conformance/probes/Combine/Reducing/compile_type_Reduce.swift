// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.Reduce with its generic parameters.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_type_Reduce(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<U: Publisher>(_: U.Type) -> Int { size(Publishers.Reduce<U, String>.self) }
    _ = generic(Just<Int>.self) >= 0
    r.record("compiles", true)
}
