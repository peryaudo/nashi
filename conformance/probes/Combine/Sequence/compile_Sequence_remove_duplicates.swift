// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.removeDuplicates() has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_remove_duplicates(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Publishers.Sequence<[Int], Never> = [1, 1, 2, 1, 1, 3, 3].publisher.removeDuplicates()
        _ = publisher
    }
    r.record("compiles", true)
}
