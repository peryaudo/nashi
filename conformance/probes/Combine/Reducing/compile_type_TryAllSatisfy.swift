// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.TryAllSatisfy with its generic parameter.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_type_TryAllSatisfy(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<U: Publisher>(_: U.Type) -> Int { size(Publishers.TryAllSatisfy<U>.self) }
    _ = generic(Just<Int>.self) >= 0
    r.record("compiles", true)
}
