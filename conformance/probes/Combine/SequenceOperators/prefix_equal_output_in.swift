// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the publisher prefix(_:) returns for a count of two is equal to the one output(in:) returns for the range from zero up to two.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_prefix_equal_output_in(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.Output<Just<Int>> = Just(1).prefix(2)
    let two: Publishers.Output<Just<Int>> = Just(1).output(in: 0..<2)
    r.record("equal", one == two)
}
