// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.AssertNoFailure with the generic parameter Upstream, a publisher.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_type_AssertNoFailure(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<U: Publisher>(_: U.Type) -> Int { size(Publishers.AssertNoFailure<U>.self) }
    _ = generic(PassthroughSubject<Int, Oops>.self) >= 0
    r.record("compiles", true)
}
