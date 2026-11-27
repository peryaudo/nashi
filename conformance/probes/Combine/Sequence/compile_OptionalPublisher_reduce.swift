// SPDX-License-Identifier: Apache-2.0
// Compile probe: Optional.Publisher.reduce(_:_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_OptionalPublisher_reduce(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Optional<String>.Publisher = Optional<Int>.Publisher(5).reduce("r") { a, x in return a + "\(x)" }
        _ = publisher
    }
    r.record("compiles", true)
}
