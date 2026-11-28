// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a publisher output(in:) returned over Just for a half-open range is equal to one made with the initializer from an equal upstream and the same range.
import Combine
import ProbeKit

func probe_Combine_SequenceOperators_output_equal_from_operator(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.Output<Just<Int>> = Just(1).output(in: 1..<3)
    let two = Publishers.Output<Just<Int>>(upstream: Just(1), range: 1..<3)
    r.record("equal", one == two)
}
