// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.count() has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_count_random_access_never(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Just<Int> = [1, 2, 3].publisher.count()
        _ = publisher
    }
    r.record("compiles", true)
}
