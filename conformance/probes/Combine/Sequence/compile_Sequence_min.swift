// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.min() has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_min(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Optional<Int>.Publisher = [3, 9, 2].publisher.min()
        _ = publisher
    }
    r.record("compiles", true)
}
