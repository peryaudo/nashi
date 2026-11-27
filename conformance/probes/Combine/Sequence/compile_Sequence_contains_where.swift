// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.contains(where:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_contains_where(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Result<Bool, Never>.Publisher = [1, 2, 3, 4].publisher.contains { x in return x > 1 }
        _ = publisher
    }
    r.record("compiles", true)
}
