// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.TryReduce with its generic parameters.
import Combine
import ProbeKit

func probe_Combine_Reducing_compile_type_TryReduce(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<U: Publisher, T>(_: U.Type, _: T.Type) -> Int { size(Publishers.TryReduce<U, T>.self) }
    _ = generic(Just<Int>.self, String.self) >= 0
    r.record("compiles", true)
}
