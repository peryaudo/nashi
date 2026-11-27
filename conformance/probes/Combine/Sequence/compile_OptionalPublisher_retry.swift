// SPDX-License-Identifier: Apache-2.0
// Compile probe: Optional.Publisher.retry(_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_OptionalPublisher_retry(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Optional<Int>.Publisher = Optional<Int>.Publisher(5).retry(2)
        _ = publisher
    }
    r.record("compiles", true)
}
