// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.Merge3 with its generic parameters and their constraints.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_type_Merge3(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<A: Publisher, B: Publisher, C: Publisher>(_: A.Type, _: B.Type, _: C.Type) -> Int where A.Failure == B.Failure, A.Output == B.Output, B.Failure == C.Failure, B.Output == C.Output { size(Publishers.Merge3<A, B, C>.self) }
    _ = generic(Just<Int>.self, Just<Int>.self, Just<Int>.self) >= 0
    r.record("compiles", true)
}
