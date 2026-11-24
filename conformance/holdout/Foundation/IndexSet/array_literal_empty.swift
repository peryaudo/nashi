// SPDX-License-Identifier: Apache-2.0
// An empty array literal gives an empty set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_array_literal_empty(_ r: Recorder) {
    let s: IndexSet = []
    r.record("isEmpty", s.isEmpty)
    r.record("equalsInit", s == IndexSet())
}
