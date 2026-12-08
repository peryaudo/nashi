// SPDX-License-Identifier: Apache-2.0
// K2: whether the empty NSSet array literal builds; its count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_k2_literal_empty(_ r: Recorder) {
    let s: NSSet = []
    r.record("count", s.count)
}
