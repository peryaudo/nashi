// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.tryReduce(_:_:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_try_reduce(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Result<Int, any Error>.Publisher = [1, 2, 3].publisher.tryReduce(100) { a, x in return a - x }
        _ = publisher
    }
    r.record("compiles", true)
}
