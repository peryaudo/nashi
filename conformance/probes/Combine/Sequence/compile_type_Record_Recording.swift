// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Record.Recording, nested in Record, with Input as another name of the output type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_type_Record_Recording(_ r: Recorder) {
    struct Failed: Error {}
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    _ = size(Record<Int, Failed>.Recording.self) >= 0
    let input: Record<Int, Failed>.Recording.Input.Type = Int.self
    _ = input
    r.record("compiles", true)
}
