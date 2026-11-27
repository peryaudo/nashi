// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.tryAllSatisfy(_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_try_all_satisfy(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Result<Bool, any Error>.Publisher = [2, 4, 6].publisher.tryAllSatisfy { x in return x % 2 == 0 }
        _ = publisher
    }
    r.record("compiles", true)
}
