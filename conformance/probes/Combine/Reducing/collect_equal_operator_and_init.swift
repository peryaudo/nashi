// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a publisher collect() returns equals one made with the initializer from an equal upstream.
import Combine
import ProbeKit

func probe_Combine_Reducing_collect_equal_operator_and_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.Collect<Just<Int>> = Just(1).collect()
    let two: Publishers.Collect<Just<Int>> = Publishers.Collect<Just<Int>>(upstream: Just(1))
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
