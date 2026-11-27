// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Sequence.output(at:) has the documented signature and result type.
import Combine
import ProbeKit

func probe_Combine_Sequence_compile_Sequence_output_at_collection(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use() {
        let word = "hello"
        let publisher: Optional<Character>.Publisher = word.publisher.output(at: word.index(word.startIndex, offsetBy: 1))
        _ = publisher
    }
    r.record("compiles", true)
}
