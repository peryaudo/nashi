// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.last() has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_last(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Optional<Int>.Publisher = [7, 8, 9].publisher.last()
        _ = publisher
    }
    r.record("compiles", true)
}
