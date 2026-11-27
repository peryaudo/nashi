// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.map(_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_map(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Publishers.Sequence<[String], Never> = [1, 2, 3].publisher.map { x in return "n\(x)" }
        _ = publisher
    }
    r.record("compiles", true)
}
