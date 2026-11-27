// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.collect() has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_collect(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Result<[Int], Never>.Publisher = [1, 2, 3].publisher.collect()
        _ = publisher
    }
    r.record("compiles", true)
}
