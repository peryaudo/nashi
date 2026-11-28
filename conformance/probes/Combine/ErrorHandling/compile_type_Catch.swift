// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.Catch with its generic parameters and their constraints.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_type_Catch(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }

    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<U: Publisher, N: Publisher>(_: U.Type, _: N.Type) -> Int where U.Output == N.Output { size(Publishers.Catch<U, N>.self) }
    _ = generic(Fail<Int, Oops>.self, Just<Int>.self) >= 0

    r.record("compiles", true)
}
