// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.output(in:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_output_in_random_access(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Publishers.Sequence<[Int], Never> = [10, 20, 30, 40].publisher.output(in: 1..<3)
        _ = publisher
    }
    r.record("compiles", true)
}
