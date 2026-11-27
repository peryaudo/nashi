// SPDX-License-Identifier: Apache-2.0
// Compile probe: the structure Result.Publisher, nested in Result.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_type_ResultPublisher(_ r: Recorder) {
    struct Failed: Error {}
    func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
    func generic<Success, Failure: Error>(_: Success.Type, _: Failure.Type) -> Int { size(Result<Success, Failure>.Publisher.self) }
    _ = generic(Int.self, Failed.self) >= 0
    r.record("compiles", true)
}
