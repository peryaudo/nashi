// SPDX-License-Identifier: Apache-2.0
// Compile probe: Result.Publisher.min(by:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_ResultPublisher_min_by(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Result<Int, Oops>.Publisher = Result<Int, Oops>.Publisher(.success(5)).min { a, x in return a < x }
        _ = publisher
    }
    r.record("compiles", true)
}
