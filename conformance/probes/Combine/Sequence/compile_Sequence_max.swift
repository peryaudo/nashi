// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.max() has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_max(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Optional<Int>.Publisher = [3, 9, 2].publisher.max()
        _ = publisher
    }
    r.record("compiles", true)
}
