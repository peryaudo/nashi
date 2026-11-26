// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure AnyPublisher, generic over its output and a failure that is an Error.
import Combine
import ProbeKit

func probe_Combine_Subjects_compile_type_AnyPublisher(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    _ = size(AnyPublisher<Int, Failed>.self) >= 0
    _ = size(AnyPublisher<String, Never>.self) >= 0
    r.record("compiles", true)
}
