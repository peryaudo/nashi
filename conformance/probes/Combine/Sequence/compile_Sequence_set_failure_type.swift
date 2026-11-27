// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.setFailureType(to:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_set_failure_type(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Publishers.Sequence<[Int], Oops> = [1, 2].publisher.setFailureType(to: Oops.self)
        _ = publisher
    }
    r.record("compiles", true)
}
