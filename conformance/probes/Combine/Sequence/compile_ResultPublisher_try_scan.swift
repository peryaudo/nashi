// SPDX-License-Identifier: Apache-2.0
// Compile probe: Result.Publisher.tryScan(_:_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_ResultPublisher_try_scan(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Result<String, any Error>.Publisher = Result<Int, Oops>.Publisher(.success(5)).tryScan("r") { a, x in return a + "\(x)" }
        _ = publisher
    }
    r.record("compiles", true)
}
