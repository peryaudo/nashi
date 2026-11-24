// SPDX-License-Identifier: Apache-2.0
// remove(_:) of the only member leaves an empty set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_remove_only_member(_ r: Recorder) {
    var s = IndexSet(integer: 3)
    s.remove(3)
    r.record("isEmpty", s.isEmpty)
    r.record("equalsInit", s == IndexSet())
}
