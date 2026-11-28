// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the publisher output(at:) returns for the index two is equal to the one output(in:) returns for the range of that one index.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_output_at_equal_output_in(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.Output<Just<Int>> = Just(1).output(at: 2)
    let two: Publishers.Output<Just<Int>> = Just(1).output(in: 2..<3)
    r.record("equal", one == two)
}
