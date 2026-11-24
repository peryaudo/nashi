// SPDX-License-Identifier: Apache-2.0
// symmetricDifference gives the same set in either order.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_symmetric_difference_commutes(_ r: Recorder) {
    let a: IndexSet = [1, 4, 5]
    let b: IndexSet = [4, 8]
    r.record("equal", a.symmetricDifference(b) == b.symmetricDifference(a))
}
