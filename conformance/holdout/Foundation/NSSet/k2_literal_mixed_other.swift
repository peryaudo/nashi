// SPDX-License-Identifier: Apache-2.0
// K2: an NSSet array literal of 3, "z", 0.5 and false: its count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_k2_literal_mixed_other(_ r: Recorder) {
    let s: NSSet = [3, "z", 0.5, false]
    r.record("count", s.count)
}
