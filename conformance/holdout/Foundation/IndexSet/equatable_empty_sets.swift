// SPDX-License-Identifier: Apache-2.0
// Empty sets are equal however they were emptied.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_equatable_empty_sets(_ r: Recorder) {
    var a: IndexSet = [4, 5]
    a.removeAll()
    r.record("equal", a == IndexSet())
}
