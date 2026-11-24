// SPDX-License-Identifier: Apache-2.0
// formUnion adds the members of the other set in place.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_form_union_basic(_ r: Recorder) {
    var a: IndexSet = [1, 2, 3, 7]
    a.formUnion([3, 4, 9])
    r.record("members", Array(a))
}
