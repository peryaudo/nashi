// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a publisher collect(_:) returns equals one made with the initializer from an equal upstream and the same number.
import Combine
import ProbeKit

func probe_Combine_Reducing_collect_by_count_equal_operator_and_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.CollectByCount<Just<Int>> = Just(1).collect(2)
    let two: Publishers.CollectByCount<Just<Int>> = Publishers.CollectByCount<Just<Int>>(upstream: Just(1), count: 2)
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
