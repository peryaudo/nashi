// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.MergeMany with its generic parameter and its constraint.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_type_MergeMany(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<A: Publisher>(_: A.Type) -> Int { size(Publishers.MergeMany<A>.self) }
    _ = generic(Just<Int>.self) >= 0
    r.record("compiles", true)
}
