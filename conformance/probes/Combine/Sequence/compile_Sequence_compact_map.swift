// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.compactMap(_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_compact_map(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Publishers.Sequence<[Int], Never> = ["1", "x", "3"].publisher.compactMap { x in return Int(x) }
        _ = publisher
    }
    r.record("compiles", true)
}
