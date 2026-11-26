// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Just, generic over its output.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_type_Just(_ r: Recorder) {
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    _ = size(Just<Int>.self) >= 0
    r.record("compiles", true)
}
