// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.drop(while:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_drop_while(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let publisher: Publishers.Sequence<DropWhileSequence<[Int]>, Never> = [1, 2, 5, 1].publisher.drop(while: { x in return x < 3 })
        _ = publisher
    }
    r.record("compiles", true)
}
