// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.scan(_:_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_scan(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Publishers.Sequence<[String], Never> = ["a", "b", "c"].publisher.scan("") { a, x in return a + x }
        _ = publisher
    }
    r.record("compiles", true)
}
