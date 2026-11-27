// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.allSatisfy(_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_all_satisfy(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Result<Bool, Never>.Publisher = [2, 4, 6].publisher.allSatisfy { x in return x % 2 == 0 }
        _ = publisher
    }
    r.record("compiles", true)
}
