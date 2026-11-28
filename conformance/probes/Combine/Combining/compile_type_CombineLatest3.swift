// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.CombineLatest3 with its generic parameters and their constraints.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_type_CombineLatest3(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<A: Publisher, B: Publisher, C: Publisher>(_: A.Type, _: B.Type, _: C.Type) -> Int where A.Failure == B.Failure, B.Failure == C.Failure { size(Publishers.CombineLatest3<A, B, C>.self) }
    _ = generic(Just<Int>.self, Just<String>.self, Just<Int>.self) >= 0
    r.record("compiles", true)
}
