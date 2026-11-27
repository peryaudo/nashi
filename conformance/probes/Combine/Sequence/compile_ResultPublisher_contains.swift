// SPDX-License-Identifier: Apache-2.0
// Compile probe: Result.Publisher.contains(_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_ResultPublisher_contains(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Result<Bool, Oops>.Publisher = Result<Int, Oops>.Publisher(.success(5)).contains(5)
        _ = publisher
    }
    r.record("compiles", true)
}
