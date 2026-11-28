// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.FlatMap with its generic parameters and their constraints.
import Combine
import ProbeKit

func probe_Combine_Flattening_compile_type_FlatMap(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<N: Publisher, U: Publisher>(_: N.Type, _: U.Type) -> Int where N.Failure == U.Failure { size(Publishers.FlatMap<N, U>.self) }
    _ = generic(Just<Int>.self, Just<String>.self) >= 0
    r.record("compiles", true)
}
