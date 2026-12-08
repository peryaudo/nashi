// SPDX-License-Identifier: Apache-2.0
// V1: isEqual(to:) of two empty sets.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_v1_equal_two_empty(_ r: Recorder) {
    let x = NSOrderedSet(), y = NSOrderedSet()
    r.record("equal", x.isEqual(to: y))
}
