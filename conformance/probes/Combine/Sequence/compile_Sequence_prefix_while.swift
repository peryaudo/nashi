// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.prefix(while:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_prefix_while(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Publishers.Sequence<[Int], Never> = [1, 2, 5, 1].publisher.prefix(while: { x in return x < 3 })
        _ = publisher
    }
    r.record("compiles", true)
}
