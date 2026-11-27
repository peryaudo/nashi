// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.filter(_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_filter(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Publishers.Sequence<[Int], Never> = [1, 2, 3, 4, 5].publisher.filter { x in return x % 2 == 1 }
        _ = publisher
    }
    r.record("compiles", true)
}
