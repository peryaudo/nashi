// SPDX-License-Identifier: Apache-2.0
// Compile probe: Result.Publisher.setFailureType(to:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_ResultPublisher_set_failure_type(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Result<Int, Oops>.Publisher = Result<Int, Never>.Publisher(.success(5)).setFailureType(to: Oops.self)
        _ = publisher
    }
    r.record("compiles", true)
}
