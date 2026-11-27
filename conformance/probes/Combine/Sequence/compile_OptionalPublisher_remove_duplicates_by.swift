// SPDX-License-Identifier: Apache-2.0
// Compile probe: Optional.Publisher.removeDuplicates(by:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_OptionalPublisher_remove_duplicates_by(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Optional<Int>.Publisher = Optional<Int>.Publisher(5).removeDuplicates { a, x in return a == x }
        _ = publisher
    }
    r.record("compiles", true)
}
