// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.prefix(_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_prefix(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Publishers.Sequence<PrefixSequence<[Int]>, Never> = [1, 2, 3, 4].publisher.prefix(2)
        _ = publisher
    }
    r.record("compiles", true)
}
