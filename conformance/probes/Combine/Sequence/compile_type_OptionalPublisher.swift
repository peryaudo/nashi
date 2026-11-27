// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Optional.Publisher, nested in Optional.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_type_OptionalPublisher(_ r: Recorder) {
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<Wrapped>(_: Wrapped.Type) -> Int { size(Optional<Wrapped>.Publisher.self) }
    _ = generic(Int.self) >= 0
    r.record("compiles", true)
}
