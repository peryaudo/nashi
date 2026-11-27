// SPDX-License-Identifier: Apache-2.0
// Compile probe: Result.Publisher.min() has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_ResultPublisher_min(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Result<Int, Oops>.Publisher = Result<Int, Oops>.Publisher(.success(5)).min()
        _ = publisher
    }
    r.record("compiles", true)
}
