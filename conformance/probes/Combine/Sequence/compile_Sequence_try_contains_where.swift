// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.tryContains(where:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_try_contains_where(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Result<Bool, any Error>.Publisher = [1, 2, 3, 4].publisher.tryContains { x in return x > 1 }
        _ = publisher
    }
    r.record("compiles", true)
}
