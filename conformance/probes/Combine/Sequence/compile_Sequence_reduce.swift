// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.reduce(_:_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_reduce(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Result<String, Never>.Publisher = ["a", "b", "c"].publisher.reduce("") { a, x in return a + x }
        _ = publisher
    }
    r.record("compiles", true)
}
