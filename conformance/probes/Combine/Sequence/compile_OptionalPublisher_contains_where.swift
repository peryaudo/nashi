// SPDX-License-Identifier: Apache-2.0
// Compile probe: Optional.Publisher.contains(where:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_OptionalPublisher_contains_where(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Optional<Bool>.Publisher = Optional<Int>.Publisher(5).contains { x in return x > 3 }
        _ = publisher
    }
    r.record("compiles", true)
}
