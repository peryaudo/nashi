// SPDX-License-Identifier: Apache-2.0
// K2: whether an NSSet array literal of two strings builds; its count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_k2_literal_strings(_ r: Recorder) {
    let s: NSSet = ["a", "b"]
    r.record("count", s.count)
}
