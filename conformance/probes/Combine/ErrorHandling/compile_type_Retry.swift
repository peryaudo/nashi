// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.Retry with its generic parameter.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_type_Retry(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }

    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<U: Publisher>(_: U.Type) -> Int { size(Publishers.Retry<U>.self) }
    _ = generic(Fail<Int, Oops>.self) >= 0

    r.record("compiles", true)
}
