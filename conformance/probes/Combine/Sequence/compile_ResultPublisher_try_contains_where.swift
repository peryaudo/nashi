// SPDX-License-Identifier: Apache-2.0
// Compile probe: Result.Publisher.tryContains(where:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_ResultPublisher_try_contains_where(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Result<Bool, any Error>.Publisher = Result<Int, Oops>.Publisher(.success(5)).tryContains { x in return x > 3 }
        _ = publisher
    }
    r.record("compiles", true)
}
