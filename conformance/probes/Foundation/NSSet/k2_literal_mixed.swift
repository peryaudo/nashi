// SPDX-License-Identifier: Apache-2.0
// K2: whether an NSSet array literal of members of different types builds; its count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_k2_literal_mixed(_ r: Recorder) {
    let s: NSSet = [1, "a", 2.5]
    r.record("count", s.count)
}
