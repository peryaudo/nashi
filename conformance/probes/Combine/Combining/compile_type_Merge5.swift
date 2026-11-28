// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.Merge5 with its generic parameters and their constraints.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_type_Merge5(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<A: Publisher, B: Publisher, C: Publisher, D: Publisher, E: Publisher>(_: A.Type, _: B.Type, _: C.Type, _: D.Type, _: E.Type) -> Int where A.Failure == B.Failure, A.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == D.Failure, C.Output == D.Output, D.Failure == E.Failure, D.Output == E.Output { size(Publishers.Merge5<A, B, C, D, E>.self) }
    _ = generic(Just<Int>.self, Just<Int>.self, Just<Int>.self, Just<Int>.self, Just<Int>.self) >= 0
    r.record("compiles", true)
}
