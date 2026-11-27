// SPDX-License-Identifier: Apache-2.0
// Compile probe: Optional.Publisher.ignoreOutput() has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_OptionalPublisher_ignore_output(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Empty<Int, Never> = Optional<Int>.Publisher(5).ignoreOutput()
        _ = publisher
    }
    r.record("compiles", true)
}
