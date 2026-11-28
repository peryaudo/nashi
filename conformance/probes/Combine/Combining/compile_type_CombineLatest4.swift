// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.CombineLatest4 with its generic parameters and their constraints.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_type_CombineLatest4(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<A: Publisher, B: Publisher, C: Publisher, D: Publisher>(_: A.Type, _: B.Type, _: C.Type, _: D.Type) -> Int where A.Failure == B.Failure, B.Failure == C.Failure, C.Failure == D.Failure { size(Publishers.CombineLatest4<A, B, C, D>.self) }
    _ = generic(Just<Int>.self, Just<String>.self, Just<Int>.self, Just<String>.self) >= 0
    r.record("compiles", true)
}
