// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.contains(_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_contains(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Result<Bool, Never>.Publisher = [1, 2, 3].publisher.contains(2)
        _ = publisher
    }
    r.record("compiles", true)
}
