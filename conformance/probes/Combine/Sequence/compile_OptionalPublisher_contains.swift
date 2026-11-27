// SPDX-License-Identifier: Apache-2.0
// Compile probe: Optional.Publisher.contains(_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_OptionalPublisher_contains(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Optional<Bool>.Publisher = Optional<Int>.Publisher(5).contains(5)
        _ = publisher
    }
    r.record("compiles", true)
}
