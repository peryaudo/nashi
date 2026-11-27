// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Publishers.Sequence, generic over a sequence and a failure type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_type_Sequence(_ r: Recorder) {
    struct Failed: Error {}
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<Elements: Sequence, Failure: Error>(_: Elements.Type, _: Failure.Type) -> Int { size(Publishers.Sequence<Elements, Failure>.self) }
    _ = generic([Int].self, Failed.self) >= 0
    r.record("compiles", true)
}
