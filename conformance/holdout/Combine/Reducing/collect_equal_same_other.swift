// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers made by collect() from equal upstream publishers are equal.
// The public set observes the same behavior with other inputs in collect_equal_same.
import Combine
import ProbeKit

func probe_Combine_Reducing_collect_equal_same_other(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.Collect<Just<Int>> = Just(5).collect()
    let two: Publishers.Collect<Just<Int>> = Just(5).collect()
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
