// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure CombineIdentifier.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_type_CombineIdentifier(_ r: Recorder) {
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    _ = size(CombineIdentifier.self) >= 0
    r.record("compiles", true)
}
