// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.first(where:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_first_where(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Optional<Int>.Publisher = [1, 4, 6].publisher.first(where: { x in return x % 2 == 0 })
        _ = publisher
    }
    r.record("compiles", true)
}
