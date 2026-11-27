// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Record, generic over its output and its failure type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_type_Record(_ r: Recorder) {
    struct Failed: Error {}
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<Output, Failure: Error>(_: Output.Type, _: Failure.Type) -> Int { size(Record<Output, Failure>.self) }
    _ = generic(Int.self, Failed.self) >= 0
    r.record("compiles", true)
}
