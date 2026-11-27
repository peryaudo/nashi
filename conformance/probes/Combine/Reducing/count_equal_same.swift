// SPDX-License-Identifier: Apache-2.0
// Documented: that two publishers made by count() from equal upstream publishers are equal.
import Combine
import ProbeKit

func probe_Combine_Reducing_count_equal_same(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let one: Publishers.Count<Just<Int>> = Just(1).count()
    let two: Publishers.Count<Just<Int>> = Just(1).count()
    r.record("equal", one == two)
    r.record("unequal", one != two)
}
