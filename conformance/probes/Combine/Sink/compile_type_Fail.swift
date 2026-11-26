// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Fail, generic over its output and an error.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_type_Fail(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    _ = size(Fail<Int, Failed>.self) >= 0
    r.record("compiles", true)
}
