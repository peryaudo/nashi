// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.prepend(_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_prepend_elements(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Publishers.Sequence<[Int], Never> = [1, 2].publisher.prepend(3, 4)
        _ = publisher
    }
    r.record("compiles", true)
}
