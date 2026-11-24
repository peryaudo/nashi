// SPDX-License-Identifier: Apache-2.0
// formSymmetricDifference toggles the members of the other set in place.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_form_symmetric_difference_basic(_ r: Recorder) {
    var a: IndexSet = [1, 2, 3, 7]
    a.formSymmetricDifference([3, 4, 7, 9])
    r.record("members", Array(a))
}
