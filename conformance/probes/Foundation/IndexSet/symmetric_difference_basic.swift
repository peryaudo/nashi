// SPDX-License-Identifier: Apache-2.0
// symmetricDifference holds the members found in exactly one of the sets.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_symmetric_difference_basic(_ r: Recorder) {
    let a: IndexSet = [1, 2, 3, 7]
    let b: IndexSet = [3, 4, 7, 9]
    r.record("members", Array(a.symmetricDifference(b)))
}
