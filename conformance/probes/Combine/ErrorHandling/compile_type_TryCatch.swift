// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.TryCatch with the generic parameters Upstream and NewPublisher, both publishers with the same output; their failures need not be related.
import Combine
import ProbeKit

func probe_Combine_ErrorHandling_compile_type_TryCatch(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case a
        case b
    }
    enum Other: Error, Equatable {
        case x
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<U: Publisher, N: Publisher>(_: U.Type, _: N.Type) -> Int where U.Output == N.Output { size(Publishers.TryCatch<U, N>.self) }
    _ = generic(PassthroughSubject<Int, Oops>.self, Fail<Int, Other>.self) >= 0
    _ = generic(Just<Int>.self, Just<Int>.self) >= 0
    r.record("compiles", true)
}
