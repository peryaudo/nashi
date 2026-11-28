// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.Merge7 with its generic parameters and their constraints.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_type_Merge7(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<A: Publisher, B: Publisher, C: Publisher, D: Publisher, E: Publisher, F: Publisher, G: Publisher>(_: A.Type, _: B.Type, _: C.Type, _: D.Type, _: E.Type, _: F.Type, _: G.Type) -> Int where A.Failure == B.Failure, A.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output, C.Failure == D.Failure, C.Output == D.Output, D.Failure == E.Failure, D.Output == E.Output, E.Failure == F.Failure, E.Output == F.Output, F.Failure == G.Failure, F.Output == G.Output { size(Publishers.Merge7<A, B, C, D, E, F, G>.self) }
    _ = generic(Just<Int>.self, Just<Int>.self, Just<Int>.self, Just<Int>.self, Just<Int>.self, Just<Int>.self, Just<Int>.self) >= 0
    r.record("compiles", true)
}
