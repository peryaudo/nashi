// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.dropFirst(_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_drop_first(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Publishers.Sequence<DropFirstSequence<[Int]>, Never> = [1, 2, 3, 4].publisher.dropFirst(2)
        _ = publisher
    }
    r.record("compiles", true)
}
