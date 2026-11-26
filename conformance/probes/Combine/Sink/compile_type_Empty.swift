// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Empty, generic over its output and an error.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_type_Empty(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    _ = size(Empty<Int, Failed>.self) >= 0
    r.record("compiles", true)
}
