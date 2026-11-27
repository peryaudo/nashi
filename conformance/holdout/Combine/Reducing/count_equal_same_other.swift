// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers made by count() from equal upstream publishers are equal.
// The public set observes the same behavior with other inputs in count_equal_same.
import Combine
import ProbeKit

func probe_Combine_Reducing_count_equal_same_other(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.Count<Just<Int>> = Just(5).count()
    let two: Publishers.Count<Just<Int>> = Just(5).count()
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
