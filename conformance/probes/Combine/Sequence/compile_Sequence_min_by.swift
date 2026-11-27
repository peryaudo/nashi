// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.min(by:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_min_by(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Optional<String>.Publisher = ["bb", "a", "cc", "d"].publisher.min { a, x in return a.count < x.count }
        _ = publisher
    }
    r.record("compiles", true)
}
