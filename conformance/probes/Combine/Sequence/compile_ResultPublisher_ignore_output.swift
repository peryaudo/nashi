// SPDX-License-Identifier: Apache-2.0
// Compile probe: Result.Publisher.ignoreOutput() has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_ResultPublisher_ignore_output(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Empty<Int, Oops> = Result<Int, Oops>.Publisher(.success(5)).ignoreOutput()
        _ = publisher
    }
    r.record("compiles", true)
}
