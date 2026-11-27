// SPDX-License-Identifier: Apache-2.0
// Compile probe: Result.Publisher.replaceError(with:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_ResultPublisher_replace_error(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Result<Int, Never>.Publisher = Result<Int, Oops>.Publisher(.failure(.boom)).replaceError(with: 9)
        _ = publisher
    }
    r.record("compiles", true)
}
