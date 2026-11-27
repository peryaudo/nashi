// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.max(by:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_max_by(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Optional<String>.Publisher = ["bb", "a", "cc", "d"].publisher.max { a, x in return a.count < x.count }
        _ = publisher
    }
    r.record("compiles", true)
}
