// SPDX-License-Identifier: Apache-2.0
// Compile probe: Optional.Publisher.replaceEmpty(with:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_OptionalPublisher_replace_empty(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Just<Int> = Optional<Int>.Publisher(5).replaceEmpty(with: 9)
        _ = publisher
    }
    r.record("compiles", true)
}
