// SPDX-License-Identifier: Apache-2.0
// Compile probe: Optional.Publisher.compactMap(_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_OptionalPublisher_compact_map(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Optional<Int>.Publisher = Optional<String>.Publisher("12").compactMap { x in return Int(x) }
        _ = publisher
    }
    r.record("compiles", true)
}
