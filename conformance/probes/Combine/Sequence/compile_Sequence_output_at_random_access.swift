// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.output(at:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_output_at_random_access(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Optional<Int>.Publisher = [10, 20, 30].publisher.output(at: 1)
        _ = publisher
    }
    r.record("compiles", true)
}
