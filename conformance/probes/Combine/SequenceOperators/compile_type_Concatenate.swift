// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.Concatenate with its generic parameters and their constraints.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_compile_type_Concatenate(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<A: Publisher, B: Publisher>(_: A.Type, _: B.Type) -> Int where A.Failure == B.Failure, A.Output == B.Output { size(Publishers.Concatenate<A, B>.self) }
    _ = generic(Just<Int>.self, Just<Int>.self) >= 0
    r.record("compiles", true)
}
