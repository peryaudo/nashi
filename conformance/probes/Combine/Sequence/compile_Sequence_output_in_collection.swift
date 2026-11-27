// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.output(in:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_output_in_collection(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let word = "hello"
        let publisher: Publishers.Sequence<[Character], Never> = word.publisher.output(in: word.index(word.startIndex, offsetBy: 1)..<word.index(word.startIndex, offsetBy: 3))
        _ = publisher
    }
    r.record("compiles", true)
}
