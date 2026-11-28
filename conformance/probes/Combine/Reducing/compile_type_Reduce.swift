// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.Reduce with its two generic parameters.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_type_Reduce(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<U: Publisher, V>(_: U.Type, _: V.Type) -> Int { size(Publishers.Reduce<U, V>.self) }
    _ = generic(Just<Int>.self, String.self) >= 0
    r.record("compiles", true)
}
