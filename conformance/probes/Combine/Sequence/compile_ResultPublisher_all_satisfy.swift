// SPDX-License-Identifier: Apache-2.0
// Compile probe: Result.Publisher.allSatisfy(_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_ResultPublisher_all_satisfy(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Result<Bool, Oops>.Publisher = Result<Int, Oops>.Publisher(.success(5)).allSatisfy { x in return x > 3 }
        _ = publisher
    }
    r.record("compiles", true)
}
