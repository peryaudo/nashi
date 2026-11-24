// SPDX-License-Identifier: Apache-2.0
// Two sets built in different ways with the same members are equal.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_equatable_same_members(_ r: Recorder) {
    var a = IndexSet(integersIn: 1..<5)
    a.insert(9)
    var b = IndexSet()
    for i in [9, 4, 3, 2, 1] { b.insert(i) }
    r.record("equal", a == b)
}
